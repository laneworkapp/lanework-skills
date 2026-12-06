#!/usr/bin/env python3
"""Proof harness for the compaction guard (hide_unread in lib.sh). Not part of the repo.

usage: python3 -B harness.py <run1|run2|run3|xcheck> --repo R --base BASE --branch BRANCH --out OUT [--seed N] [--count N]
  R       a git checkout (read only: rev-list, cat-file) whose Boards/, tests/ and skills/ index.md files are the population
  BASE    a directory holding scripts/lib.sh and scripts/heal-board.py as on the base commit
  BRANCH  the same as on the branch
Both compact_fm's are run in process from the variables lib.sh defines (COMMENT_RULE_PY, HIDDEN_KEYS_PY); xcheck compares that with the
real bash compact_fm on a sample. The guard's own answer (hide_unread) is the one that says which test hid a key.
"""
import argparse, collections, datetime, hashlib, importlib.util, json, os, random, re, subprocess, sys, tempfile

sys.dont_write_bytecode = True
import yaml

# ---------------------------------------------------------------- the two compact_fm, in process

def shvars(libdir):
    r = subprocess.run(["bash", "-c", '. "$1/scripts/lib.sh"; printf "%s" "$COMMENT_RULE_PY"; printf "\\0"; printf "%s" "${HIDDEN_KEYS_PY:-}"', "x", libdir],
                       capture_output=True, text=True, check=True)
    a, b = r.stdout.split("\0")
    return a, b


class Ctx:
    def __init__(self, base, branch):
        self.base_dir, self.branch_dir = base, branch
        hp = branch + "/scripts/heal-board.py"
        assert open(hp, "rb").read() == open(base + "/scripts/heal-board.py", "rb").read(), "heal-board.py differs between base and branch"
        spec = importlib.util.spec_from_file_location("heal_board", hp)
        self.hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(self.hb)
        cr0, hk0 = shvars(base); cr1, hk1 = shvars(branch)
        assert cr0 == cr1, "COMMENT_RULE_PY differs"
        assert hk0 == "" and hk1, "the base must have no HIDDEN_KEYS_PY and the branch one"
        self.nb = {"hb": self.hb}; exec(cr0, self.nb)
        self.nr = {"hb": self.hb}; exec(cr1, self.nr); exec(hk1, self.nr)
        self.heal = self.hb.Heal(".", {})

    def compact(self, path, branch):
        """-> (new text or None when nothing changed, {key: [tests]}); raises what compact_fm would raise."""
        doc = self.hb.Doc(path)
        ns = self.nr if branch else self.nb
        ns["hide_commented"](doc)
        hid = ns["hide_unread"](doc) if branch else {}
        changed = self.heal.heal_layout(doc)
        return (doc.text() if changed else None), hid


def run_one(ctx, path, branch):
    try:
        return ("ok",) + ctx.compact(path, branch)
    except Exception as e:   # what compact_fm would die of
        return ("crash", type(e).__name__, {})


# ---------------------------------------------------------------- measuring what each test had to judge (the harness's own counters)

def measure(ctx, path):
    """-> list of (key, status, judged, has_map, has_plain, has_flowlist, lines) over the file's keys; status 'read' | 'skipped' | 'raises'"""
    hb = ctx.hb; out = []
    doc = hb.Doc(path)
    for key, ls in doc.spans:
        if key is None:
            continue
        content = [l for l in ls if l.strip() and not l.lstrip().startswith("#")]
        if any(l.lstrip().startswith("#") for l in ls[1:]) or any(hb.UNREAD.search(hb.QUOTED.sub("", l)) for l in content):
            out.append((key, "skipped", False, False, False, False, ls)); continue
        plains, seqs = [], []
        o_sc, o_sq = hb.scalar, hb.Flow.sequence
        def sc(t, o=o_sc):
            v = o(t)
            if isinstance(v, hb.Plain): plains.append(v)
            return v
        def sq(self, o=o_sq):
            seqs.append(1); return o(self)
        hb.scalar, hb.Flow.sequence = sc, sq
        try:
            try:
                got, _ = hb.block(content, 0, 0)
            except hb.ParseError:
                out.append((key, "raises", False, False, False, False, ls)); continue
            except Exception:
                out.append((key, "raises", False, False, False, False, ls)); continue
        finally:
            hb.scalar, hb.Flow.sequence = o_sc, o_sq
        val = got.get(key) if isinstance(got, dict) else None
        judged = isinstance(val, (dict, list)) and bool(val)
        def has_dict(x):
            return isinstance(x, dict) or (isinstance(x, list) and any(has_dict(y) for y in x))
        def anydict(x):
            if isinstance(x, dict): return True
            return isinstance(x, list) and any(anydict(y) for y in x)
        out.append((key, "read", judged, judged and anydict(val), judged and bool(plains), judged and bool(seqs), ls))
    return out


# ---------------------------------------------------------------- libyaml (PyYAML's C loader) and Ruby's Psych

def py_libyaml(text):
    """-> ('ok', tree, dup) or ('err', message, None). dup: a mapping holds a key twice."""
    try:
        node = yaml.compose(text, Loader=yaml.CSafeLoader)
        tree = yaml.load(text, Loader=yaml.CSafeLoader)
    except Exception as e:
        return ("err", str(e).splitlines()[0][:100] if str(e) else type(e).__name__, None)
    def dups(n):
        if isinstance(n, yaml.MappingNode):
            ks = [k.value for k, _ in n.value if isinstance(k, yaml.ScalarNode)]
            if len(ks) != len(set(ks)): return True
            return any(dups(k) or dups(v) for k, v in n.value)
        if isinstance(n, yaml.SequenceNode):
            return any(dups(x) for x in n.value)
        return False
    return ("ok", tree, dups(node) if node is not None else False)


def canon_lib(x):
    if isinstance(x, datetime.datetime): return x.astimezone(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ") if x.tzinfo else x.strftime("%Y-%m-%dT%H:%M:%SZ")
    if isinstance(x, datetime.date): return x.isoformat()
    if isinstance(x, dict): return {str(k): canon_lib(v) for k, v in x.items()}
    if isinstance(x, list): return [canon_lib(v) for v in x]
    if isinstance(x, float) and x.is_integer(): return x
    return x


def canon_read(hb, x):
    if isinstance(x, dict): return {str(k): canon_read(hb, v) for k, v in x.items()}
    if isinstance(x, list): return [canon_read(hb, v) for v in x]
    if isinstance(x, hb.Plain): return str(x)
    return x


RUBY = r'''
require "yaml"; require "json"; require "date"; require "time"
def canon(x)
  case x
  when Hash then Hash[x.map { |k, v| [k.to_s, canon(v)] }]
  when Array then x.map { |v| canon(v) }
  when Time then x.getutc.strftime("%Y-%m-%dT%H:%M:%SZ")
  when Date then x.iso8601
  when Symbol then x.to_s
  else x
  end
end
def dups(n)
  return false unless n.respond_to?(:children) && n.children
  if n.is_a?(Psych::Nodes::Mapping)
    ks = []; n.children.each_slice(2) { |k, v| ks << k.value if k.is_a?(Psych::Nodes::Scalar) }
    return true if ks.uniq.size != ks.size
  end
  n.children.any? { |c| dups(c) }
end
STDIN.each_line do |line|
  d = JSON.parse(line)
  begin
    ast = Psych.parse(d["text"])
    tree = ast ? canon(YAML.load(d["text"])) : nil
    puts JSON.generate({"id" => d["id"], "ok" => true, "tree" => tree, "dup" => ast ? dups(ast) : false})
  rescue Exception => e
    puts JSON.generate({"id" => d["id"], "ok" => false, "err" => e.message.lines.first.to_s[0, 100]})
  end
end
'''


def ruby_eval(items):
    """items: list of (id, text) -> {id: (ok, tree, dup | err)}"""
    p = subprocess.run(["ruby", "-e", RUBY], input="".join(json.dumps({"id": i, "text": t}) + "\n" for i, t in items), capture_output=True, text=True)
    out = {}
    for line in p.stdout.splitlines():
        d = json.loads(line)
        out[d["id"]] = (d["ok"], d.get("tree"), d.get("dup")) if d["ok"] else (False, d.get("err"), None)
    return out


def fm_text(lines):
    return "\n".join(lines) + "\n"


def alike(ctx, key, ls, tests):
    """The reader and libyaml read this key alike, every line taken: libyaml reads it, no mapping holds a key twice, the reader's read took every
    line (no test 1 or 2) and its tree equals libyaml's."""
    st, tree, dup = py_libyaml(fm_text(ls))
    if st != "ok" or dup or 1 in tests or 2 in tests: return False
    content = [l for l in ls if l.strip() and not l.lstrip().startswith("#")]
    try:
        got, _ = ctx.hb.block(content, 0, 0)
    except Exception:
        return False
    return canon_read(ctx.hb, got) == canon_lib(tree)


# ---------------------------------------------------------------- the seeded controls: name, key, text (frontmatter lines), the tests expected alone

CARD_HEAD = 'schema: 1\nkind: card\ntitle: "t"\norder: 1024\n'
CARD_TAIL = 'created:  {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\nmodified: {at: 2026-01-01T00:00:00Z, by: {name: smoke, kind: agent, model: smoke}}\n'
CONTROLS = [
    # name, key, text, expected tests (exactly)
    ("short-item", "labels", "labels:\n  - {text: a}\n - {text: b}\n  - {text: c}\n", [1]),
    ("stray-line", "labels", "labels:\n  - {text: a}\n  junk here\n  - {text: b}\n", [1]),
    ("short-key-in-item", "labels", "labels:\n  - text: a\n    rank: 1\n   color: red\n  - text: b\n", [1]),
    ("col0-dash-after-indented", "labels", "labels:\n  - {text: a}\n- {text: b}\n", [2]),
    ("short-line-under-icon", "icon", "icon:\n  glyph: star\n tint: x\n", [1]),
    ("short-line-under-unknown", "extra", "extra:\n  a: 1\n b: 2\n", [1]),
    ("dup-block", "labels", "labels:\n  - text: a\n    rank: 1\n    text: b\n", [3]),
    ("dup-flow", "labels", "labels:\n  - {text: a, text: b}\n", [3]),
    ("dup-quoted-and-plain", "labels", 'labels:\n  - text: a\n    "text": b\n', [3]),
    ("dup-depth-two", "extra", "extra:\n  a:\n    k: 1\n    k: 2\n", [3]),
    ("dup-flow-in-block", "labels", "labels:\n  - text: a\n    icon: {glyph: x, glyph: y}\n", [3]),
    ("dup-top-flow", "extra", "extra: {a: 1, a: 2}\n", [3]),
    ("long-indent", "labels", "labels:\n  - text: a\n      rank: 3\n", [4]),
    ("pct", "labels", "labels:\n  - %x\n  - b\n", [4]),
    ("at", "labels", "labels:\n  - @x\n  - b\n", [4]),
    ("backtick", "labels", "labels:\n  - `x\n  - b\n", [4]),
    ("colon-space-block-map", "extra", "extra:\n  a: b: c\n", [4]),
    ("trailing-colon-in-flow-map", "extra", "extra: {a: x:}\n", [4]),
    ("trailing-colon-block-item", "extra", "extra:\n  - [x, y:]\n  - z\n", [5]),
    ("waiting-short", "waiting", "waiting:\n  for: anyone\n since: 2026-01-01T00:00:00Z\n", [1]),
    ("block-created-short-by", "created", "created:\n  at: 2026-01-01T00:00:00Z\n  by:\n    name: smoke\n   kind: agent\n", [1]),
    ("flow-list-pair-wrapped", "tags", "tags: [a: b,\n  c]\n", [5]),
    ("flow-list-pair-one-line", "tags", "tags: [a: b, c]\n", [5]),
    ("tab-line", "labels", "labels:\n  - {text: a}\n\t- {text: b}\n", [2]),
]


def control_doc(text, key=None):
    tail = CARD_TAIL if key != "created" else CARD_TAIL.split("\n", 1)[1]
    return "---\n" + CARD_HEAD + text + tail + "---\nBody.\n"


def write(d, name, s):
    p = os.path.join(d, name); os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8", newline="") as f: f.write(s)
    return p


# ---------------------------------------------------------------- population

def population(repo, workdir):
    """-> {sha1 of content: (label, bytes)}: every index.md under Boards/, tests/, skills/ in the working tree and in every blob of history."""
    pop = {}
    objs = subprocess.run(["git", "-C", repo, "rev-list", "--objects", "--all"], capture_output=True, text=True, check=True).stdout.splitlines()
    want = [(l.split(" ", 1)[0], l.split(" ", 1)[1]) for l in objs if " " in l and re.search(r"^(Boards|tests|skills)/.*index\.md$", l.split(" ", 1)[1])]
    p = subprocess.Popen(["git", "-C", repo, "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE)
    for sha, path in want:
        p.stdin.write((sha + "\n").encode()); p.stdin.flush()
        head = p.stdout.readline().split()
        n = int(head[2]); data = p.stdout.read(n); p.stdout.read(1)
        h = hashlib.sha1(data).hexdigest()
        pop.setdefault(h, ("history " + sha[:10] + " " + path, data))
    p.stdin.close(); p.wait()
    n_hist = len(pop)
    for top in ("Boards", "tests", "skills"):
        for root, dirs, files in os.walk(os.path.join(repo, top)):
            dirs[:] = [d for d in dirs if d != ".claude"]
            for fn in files:
                if fn == "index.md":
                    fp = os.path.join(root, fn)
                    try: data = open(fp, "rb").read()
                    except OSError: continue
                    h = hashlib.sha1(data).hexdigest()
                    pop.setdefault(h, ("tree " + os.path.relpath(fp, repo), data))
    return pop, n_hist


# ---------------------------------------------------------------- run 1: the population

def run1(ctx, a):
    out = []
    pop, n_hist = population(a.repo, a.out)
    work = tempfile.mkdtemp(prefix="hk-run1-")
    stats = collections.Counter(); per = {t: collections.Counter() for t in range(0, 6)}
    differ, hidden_list, unreadable = [], [], []
    keys_read = 0; compacted_base = compacted_branch = 0; files = 0
    for h, (label, data) in sorted(pop.items()):
        if not data.startswith(b"---") and not data.startswith(b"\xef\xbb\xbf---"):
            stats["not frontmatter"] += 1; continue
        p = write(work, "f/" + h + ".md", "") ; open(p, "wb").write(data)
        try:
            m = measure(ctx, p)
        except Exception as e:
            unreadable.append((label, type(e).__name__)); continue
        files += 1
        rb = run_one(ctx, p, False); rr = run_one(ctx, p, True)
        orig = data.decode("utf-8", "replace")
        tb = rb[1] if rb[0] == "ok" and rb[1] is not None else None
        tr = rr[1] if rr[0] == "ok" and rr[1] is not None else None
        compacted_base += tb is not None; compacted_branch += tr is not None
        if (rb[0], tb) != (rr[0], tr):
            differ.append((label, rb[0], rr[0]))
        for (key, status, judged, has_map, has_plain, has_flow, ls) in m:
            keys_read += 1; stats["keys " + status] += 1
            if judged: per[1]["judge"] += 1; per[2]["judge"] += 1
            if has_map: per[3]["judge"] += 1
            if has_plain: per[4]["judge"] += 1
            if has_flow: per[5]["judge"] += 1
        hid = rr[2] if rr[0] == "ok" else {}
        for key, tests in hid.items():
            for t in tests: per[t]["hidden"] += 1
            span = next(ls for k, ls in ctx.hb.Doc(p).spans if k == key)
            rl = ruby_eval([("k", fm_text(span))])["k"]
            st, tree, dup = py_libyaml(fm_text(span))
            hidden_list.append((label, key, tests, span, st, rl[0], alike(ctx, key, span, tests)))
    out.append("RUN 1: population. files read %d (history %d unique index.md blobs under Boards/ tests/ skills/, plus the working tree), not frontmatter %d, not readable %d" % (
        files, n_hist, stats["not frontmatter"], len(unreadable)))
    out.append("keys read %d: read without error %d (of them a non-empty list or mapping, the only keys heal_layout rewrites: %d), raise %d (hb.ParseError or other: left to heal_layout), skipped as heal_layout skips them (comment inside, block scalar/anchor/alias/tag) %d" % (
        keys_read, stats["keys read"], per[1]["judge"], stats["keys raises"], stats["keys skipped"]))
    out.append("compacted by the base: %d files; by the branch: %d files; files whose compact_fm result differs between base and branch: %d" % (compacted_base, compacted_branch, len(differ)))
    for d in differ[:20]: out.append("  DIFFERS: %s base=%s branch=%s" % d)
    out.append("per test: keys the test had something to judge / keys it hid")
    names = {1: "1 read stops before its last line", 2: "2 a second key", 3: "3 a mapping holds a key twice", 4: "4 unquoted value holds ': ', ends ':' or starts %@`", 5: "5 flow list item a: b"}
    for t in range(1, 6):
        out.append("  test %-52s judged %5d  hidden %d" % (names[t], per[t]["judge"], per[t]["hidden"]))
        if per[t]["judge"] == 0: out.append("    NOTE: 0 keys to judge: this test proves nothing over the population")
    out.append("hidden real keys: %d" % len(hidden_list))
    for (label, key, tests, span, st, rb, al) in hidden_list:
        out.append("  HIDDEN %s key %s tests %s libyaml(py) %s libyaml(ruby) %s alike=%s%s" % (label, key, tests, st, "ok" if rb else "err", al, "  <-- FALSE HIDE" if al else ""))
        for l in span: out.append("      | " + l)
    # controls, in the same run: the files go through the same two compact_fm's and the same listing
    out.append("CONTROLS (seeded, in this run): each must be hidden by exactly the expected test, base and branch must differ on it")
    bad = 0
    for name, key, text, want in CONTROLS:
        p = write(work, "c/" + name + ".md", control_doc(text, key))
        rr = run_one(ctx, p, True); rb = run_one(ctx, p, False)
        got = rr[2].get(key, []) if rr[0] == "ok" else rr
        unchanged = rr[0] == "ok" and (rr[1] is None or rr[1] == open(p, encoding="utf-8", newline="").read())
        base_changed = rb[0] == "ok" and rb[1] is not None and rb[1] != open(p, encoding="utf-8", newline="").read()
        good = got == want and unchanged
        bad += not good
        out.append("  %-28s want %s got %s branch-bytes-unchanged=%s base-rewrote=%s %s" % (name, want, got, unchanged, base_changed, "ok" if good else "<-- CONTROL FAILED"))
    out.append("controls failed: %d of %d" % (bad, len(CONTROLS)))
    return out


# ---------------------------------------------------------------- run 2: re-layout every collection the base reads

class IndentDumper(yaml.SafeDumper):   # the pure-python emitter (a port of libyaml's) so a list can sit under its key, indented
    def increase_indent(self, flow=False, indentless=False):
        return super().increase_indent(flow, False)


class QuotedDumper(IndentDumper): pass
QuotedDumper.add_representer(str, lambda dm, s: dm.represent_scalar("tag:yaml.org,2002:str", s, style='"'))


def flow_text(key, val, width):
    t = yaml.dump(val, Dumper=yaml.CSafeDumper, default_flow_style=True, width=width, allow_unicode=True, sort_keys=False).rstrip("\n")
    if t.endswith("\n..."): t = t[:-4]
    return key + ": " + t + "\n"


def layouts(key, val):
    """the pinned layouts, written by libyaml's emitter (the C one, or PyYAML's port where an indented list is wanted): name -> text"""
    o = {}
    d = {key: val}
    o["block-col0"] = yaml.dump(d, Dumper=yaml.CSafeDumper, default_flow_style=False, indent=2, width=10000, allow_unicode=True, sort_keys=False)
    for n in (2, 4):
        o["block-%d" % n] = yaml.dump(d, Dumper=IndentDumper, default_flow_style=False, indent=n, width=10000, allow_unicode=True, sort_keys=False)
    o["block-2-dquoted"] = yaml.dump(d, Dumper=QuotedDumper, default_flow_style=False, indent=2, width=10000, allow_unicode=True, sort_keys=False)
    o["flow-wrapped"] = flow_text(key, val, 24)
    o["flow-one-line"] = flow_text(key, val, 100000)
    return o


def inject_dup(text):
    """the first `k: v` line of a block layout, written again right after it at the same column (a key twice in one mapping), or None"""
    lines = text.splitlines()
    for i, l in enumerate(lines[1:], 1):
        m = re.match(r"^(\s*(?:- )?)\"?[A-Za-z_][\w-]*\"?: ", l)
        if m:
            dup = " " * len(m.group(1)) + l[len(m.group(1)):]
            return "\n".join(lines[:i + 1] + [dup] + lines[i + 1:]) + "\n"
    return None


def plain_py(hb, x):
    if isinstance(x, dict): return {str(k): plain_py(hb, v) for k, v in x.items()}
    if isinstance(x, list): return [plain_py(hb, v) for v in x]
    if isinstance(x, hb.Plain): return str(x)
    return x


def run2(ctx, a):
    out = []; pop, _ = population(a.repo, a.out)
    work = tempfile.mkdtemp(prefix="hk-run2-")
    seen = {}; hb = ctx.hb
    for h, (label, data) in sorted(pop.items()):
        p = write(work, "src.md", ""); open(p, "wb").write(data)
        try: doc = hb.Doc(p)
        except Exception: continue
        for key, ls in doc.spans:
            if key is None: continue
            try: v = doc.get(key)
            except Exception: continue
            if isinstance(v, (dict, list)) and v:
                pv = plain_py(hb, v)
                seen.setdefault((key, json.dumps(pv, sort_keys=False, default=str)), pv)
    out.append("RUN 2: re-layout. distinct (key, value) collections the base reads in the population: %d" % len(seen))
    n = 0; hid = collections.Counter(); differ = []; per_layout = collections.Counter(); judged = collections.Counter()
    fault_ctl = collections.Counter(); fault_total = collections.Counter()
    for (key, _), pv in seen.items():
        try: lay = layouts(key, pv)
        except Exception as e:
            out.append("  layout error for %s: %s" % (key, e)); continue
        for name, text in lay.items():
            if not text.strip(): continue
            p = write(work, "re.md", "---\n" + CARD_HEAD + text + CARD_TAIL + "---\nBody.\n")
            try: ctx.hb.Doc(p)
            except Exception: continue
            n += 1; per_layout[name] += 1
            m = measure(ctx, p)
            for (k2, status, jd, hm, hp, hf, _) in m:
                if jd: judged[1] += 1; judged[2] += 1
                if hm: judged[3] += 1
                if hp: judged[4] += 1
                if hf: judged[5] += 1
            rb = run_one(ctx, p, False); rr = run_one(ctx, p, True)
            if (rb[0], rb[1]) != (rr[0], rr[1]): differ.append((key, name, text))
            if rr[0] == "ok":
                for k2, tests in rr[2].items():
                    for t in tests: hid[t] += 1
                    hid["keys"] += 1
                    if len(differ) < 50 and not (rb[0] == rr[0] and rb[1] == rr[1]): pass
                    out.append("  HIDDEN in re-layout %s %s tests %s" % (name, k2, tests)); out.extend("      | " + l for l in text.splitlines()[:12])
            # controls: a fault written into the layout, which the guard must hide: a key twice in one mapping (every block layout whose value holds a
            # mapping), a short stray line (the indented block layouts)
            faults = {}
            if name.startswith("block"):
                d2 = inject_dup(text)
                if d2: faults["dup"] = d2
            if name in ("block-2", "block-4", "block-2-dquoted"): faults["stray"] = text + " stray line here\n"
            for fname, ft in faults.items():
                fault_total[name + "/" + fname] += 1
                pc = write(work, "ctl.md", "---\n" + CARD_HEAD + ft + CARD_TAIL + "---\nBody.\n")
                rc = run_one(ctx, pc, True)
                if rc[0] == "ok" and rc[2].get(key): fault_ctl[name + "/" + fname] += 1
    out.append("re-layouts written and run: %d (%s)" % (n, ", ".join("%s %d" % kv for kv in sorted(per_layout.items()))))
    out.append("per test: keys the test had something to judge in the re-layouts / keys it hid")
    for t in range(1, 6):
        out.append("  test %d: judged %6d  hidden %d%s" % (t, judged[t], hid[t], "   NOTE: 0 to judge, proves nothing" if judged[t] == 0 else ""))
    out.append("keys hidden in re-layouts: %d; re-layouts where base and branch results differ: %d" % (hid["keys"], len(differ)))
    for k, name, text in differ[:20]: out.append("  DIFFERS %s %s" % (k, name))
    out.append("CONTROLS (a key written twice injected into each block re-layout whose value holds a mapping, a stray line of indent 1 into each indented one; the guard must hide the key)")
    for k in sorted(fault_total): out.append("  %-28s hidden %d of %d%s" % (k, fault_ctl[k], fault_total[k], "" if fault_ctl[k] == fault_total[k] else "   <-- CONTROL FAILED"))
    # a control per test inside a layout: each test's seed written in block 2 / flow style, hidden by the expected test
    out.append("CONTROLS per test, written in the pinned layouts:")
    seeds = [("dup in block-2 list item", "labels", "labels:\n  - text: a\n    text: b\n", [3]), ("dup in flow-wrapped", "labels", "labels: [{text: a,\n  text: b}]\n", [3]),
             ("short item in block-4", "labels", "labels:\n    - {text: a}\n   - {text: b}\n", [1]), ("pair item in wrapped flow", "tags", "tags: [x,\n  a: b]\n", [5]),
             ("long-indent in block-4", "labels", "labels:\n    - text: a\n          rank: 3\n", [4]), ("% in col0 list", "labels", "labels:\n- %x\n- b\n", [4]),
             ("second key in col0 list", "labels", "labels:\n  - {text: a}\n- c: d\n", [2])]
    for name, key, text, want in seeds:
        p = write(work, "seed.md", control_doc(text, key)); rr = run_one(ctx, p, True)
        got = rr[2].get(key, []) if rr[0] == "ok" else rr
        out.append("  %-30s want %s got %s %s" % (name, want, got, "ok" if got == want else "<-- CONTROL FAILED"))
    return out


# ---------------------------------------------------------------- run 3: fuzz against ruby's libyaml

NASTY = ["a:b", "x: y", "x:", "%x", "@x", "`x", "a #c", "http://u/v", "- z", "?x", "&anc v", "*anc", "!!str v", "a, b", "k: v: w", "{", "[", "]", "}"]
PLAIN = ["a", "b", "foo", "bar baz", "x-y", "12", "3.5", "true", "~", "2026-01-01T00:00:00Z", "lanework://x/y", "a.b/c"]
QUOTED = ['"a: b"', '"x: y"', '"%x"', "'@y'", '"q"', "'it''s'", '"a #b"', '"- z"', '"k: v"', '""', "''"]
KEYS = ["text", "rank", "glyph", "k", "a", "b", "kind", "tint", "for", "by"]


def tok(r, p_nasty):
    x = r.random()
    if x < p_nasty: return r.choice(NASTY)
    if x < p_nasty + 0.25: return r.choice(QUOTED)
    return r.choice(PLAIN)


def gen_value(r, d, p_nasty):
    x = r.random()
    if d >= 3 or x < 0.3: return ("s", tok(r, p_nasty))
    if x < 0.65: return ("l", [gen_value(r, d + 1, p_nasty) for _ in range(r.randint(1, 4))])
    return ("m", [(r.choice(KEYS), gen_value(r, d + 1, p_nasty)) for _ in range(r.randint(1, 4))])


def flow_of(v):
    if v[0] == "s": return v[1]
    if v[0] == "l": return "[" + ", ".join(flow_of(x) for x in v[1]) + "]"
    return "{" + ", ".join(k + ": " + flow_of(x) for k, x in v[1]) + "}"


def block_lines(r, k, v, ind, step, same_col, out, key_prefix=""):
    """append the lines of `k: v` (k may be None for a list item's body) at indent ind"""
    pad = " " * ind
    if v[0] == "s":
        t = v[1]
        if r.random() < 0.08 and not t.startswith(("|", ">")):
            out.append(pad + (k + ": " if k else "") + r.choice(["|", ">-", "|+", ">2", "|#c"])); out.append(pad + " " * step + r.choice(["text: a", "x: y", "- z", "# c", "plain line"])); return
        out.append(pad + (k + ": " if k else "") + t); return
    if r.random() < 0.18:   # flow, maybe wrapped
        f = flow_of(v); commas = [i for i, c in enumerate(f) if c == ","]
        if commas and r.random() < 0.4:
            i = r.choice(commas); out.append(pad + (k + ": " if k else "") + f[:i + 1]); out.append(" " * r.choice([0, ind + 1, ind + 2, ind + step]) + f[i + 1:].lstrip())
        else: out.append(pad + (k + ": " if k else "") + f)
        return
    if k: out.append(pad + k + ":")
    cind = ind if (same_col and v[0] == "l" and k) else ind + step
    if v[0] == "l":
        for x in v[1]:
            if x[0] == "s": out.append(" " * cind + "- " + x[1])
            elif x[0] == "m" and r.random() < 0.7:
                first = True
                for kk, vv in x[1]:
                    tmp = []; block_lines(r, kk, vv, cind + 2, step, same_col, tmp)
                    if first: tmp[0] = " " * cind + "- " + tmp[0][cind + 2:]; first = False
                    out.extend(tmp)
            else:
                out.append(" " * cind + "- " + flow_of(x))
    else:
        for kk, vv in v[1]: block_lines(r, kk, vv, cind, step, same_col, out)


def mutate(r, lines, rate):
    out = list(lines)
    for _ in range(r.choice([0, 0, 1, 1, 2, 3])):
        if len(out) < 2: break
        i = r.randrange(1, len(out)); kind = r.randrange(9)
        if kind == 0: out[i] = out[i][1:] if out[i].startswith(" ") else out[i]            # one short
        elif kind == 1: out[i] = " " + out[i]                                            # one long
        elif kind == 2: out.insert(i, "  junk here")                                     # a stray line
        elif kind == 3: out[i] = "\t" + out[i].lstrip(" ")                                # a tab
        elif kind == 4: out.insert(i, out[i])                                            # a line twice (a key twice)
        elif kind == 5: out.insert(i, "  # note")
        elif kind == 6: out.insert(i, "")
        elif kind == 7: out[i] = out[i].lstrip(" ")                                       # column 0
        else: out[i] = out[i] + " # c"
    return out


def gen_doc(r):
    p_nasty = r.choice([0.0, 0.0, 0.05, 0.15])
    v = gen_value(r, 0, p_nasty)
    if v[0] == "s": v = ("l", [v])
    step = r.choice([1, 2, 2, 2, 3, 4]); same = r.random() < 0.2
    key = r.choice(["labels", "icon", "extra", "tags", "waiting"])
    lines = []; block_lines(r, key, v, 0, step, same, lines)
    lines = mutate(r, lines, 0.5)
    return key, lines


def run3(ctx, a):
    r = random.Random(a.seed); out = ["RUN 3: fuzz against libyaml, seed %d, %d generated documents (+ %d seeded controls), block scalars on (a value may be | > |+ >2 |#c)" % (a.seed, a.count, len(CONTROLS))]
    work = tempfile.mkdtemp(prefix="hk-run3-")
    docs = []
    for i in range(a.count):
        key, lines = gen_doc(r); docs.append((i, key, lines))
    # seeded controls inside the fuzz set
    base_n = len(docs)
    for j, (name, key, text, want) in enumerate(CONTROLS):
        docs.append((base_n + j, key, text.rstrip("\n").split("\n")))
    rows = []; ev_in = []
    for (i, key, lines) in docs:
        txt = "---\n" + "\n".join(lines) + "\n---\nBody.\n"
        p = write(work, "f.md", txt)
        try: ctx.hb.Doc(p)
        except Exception: rows.append(None); continue
        rb = run_one(ctx, p, False); rr = run_one(ctx, p, True)
        nk = sum(1 for k, _ in ctx.hb.Doc(p).spans if k is not None)
        rows.append((i, key, lines, txt, rb, rr, nk))
    ev = []
    for row in rows:
        if row is None: continue
        i, key, lines, txt, rb, rr, nk = row
        ev.append(("o%d" % i, fm_text(lines)))
        if rb[0] == "ok" and rb[1] is not None:
            nl = rb[1].split("\n---\n")[0].split("\n")[1:]; ev.append(("b%d" % i, fm_text(nl)))
    res_rb = ruby_eval(ev)
    res_py = {}
    for i_, t_ in ev:
        st, tree, dup = py_libyaml(t_)
        res_py[i_] = (True, canon_lib(tree), dup) if st == "ok" else (False, tree, None)
    for label, res in (("libyaml 0.2.5, PyYAML's C loader (the version the app's Yams bundles)", res_py), ("libyaml 0.2.1, the system ruby's Psych (rejects a `:` inside a flow plain scalar, which 0.2.5 reads)", res_rb)):
        out.append("=" * 20 + " oracle: " + label)
        out.extend(analyze3(ctx, a, rows, res, base_n))
    return out


def analyze3(ctx, a, rows, res, base_n):
    out = []
    cnt = collections.Counter(); fired = collections.Counter(); alone = collections.Counter()
    false_hide, lossy, rewrote_bad, differ_hidden, unreadable_after = [], [], [], [], []
    ctl_bad = []
    for row in rows:
        if row is None: cnt["not readable"] += 1; continue
        i, key, lines, txt, rb, rr, nk = row; cnt["docs"] += 1
        if nk > 1: cnt["documents the mutation split into several keys (another key may be the faulty one): not counted below as a loss"] += 1
        if rr[0] == "crash" or rb[0] == "crash": cnt["crash base=%s branch=%s" % (rb[0], rr[0])] += 1
        hid = rr[2] if rr[0] == "ok" else {}
        tests = hid.get(key, [])
        lo = res.get("o%d" % i)
        for t in tests: fired[t] += 1
        if len(tests) == 1: alone[tests[0]] += 1
        if i >= base_n:
            name, k2, text, want = CONTROLS[i - base_n]
            if tests != want: ctl_bad.append((name, want, tests))
            continue
        if tests:
            cnt["hidden"] += 1
            if lo and lo[0] and lo[2] is False and 1 not in tests and 2 not in tests:
                try: got, _ = ctx.hb.block([l for l in lines if l.strip() and not l.lstrip().startswith("#")], 0, 0)
                except Exception: got = None
                if got is not None and canon_read(ctx.hb, got) == lo[1]:
                    false_hide.append((lines, tests))
            elif lo and lo[0]: cnt["hidden, libyaml reads it differently or a key twice or the reader dropped lines"] += 1
            else: cnt["hidden, libyaml cannot read it"] += 1
            if rr[1] is not None: differ_hidden.append(lines)   # the branch changed bytes with the key hidden: only other keys exist here, so never
        elif nk > 1:
            pass   # counted above: with several keys the loss may be another key's, and the base's rewrite of this one is not at issue
        else:
            if rb[0] == "ok" and rb[1] is not None:
                cnt["rewritten by both (not hidden)"] += 1
                bo = res.get("b%d" % i)
                if lo and lo[0]:
                    if bo and not bo[0]: unreadable_after.append((lines, rb[1].split("\n---\n")[0].split("\n")[1:], bo[1]))
                    elif not bo or bo[1] != lo[1]: lossy.append((lines, rb[1].split("\n---\n")[0].split("\n")[1:]))
                else: rewrote_bad.append((lines, rb[1].split("\n---\n")[0].split("\n")[1:], lo[1] if lo else None))
            else: cnt["left by both"] += 1
    for k, v in sorted(cnt.items()): out.append("  %-80s %d" % (k, v))
    out.append("tests fired (a key may fire several): " + ", ".join("%d: %d" % (t, fired[t]) for t in range(0, 6)) + "; hidden by that test alone: " + ", ".join("%d: %d" % (t, alone[t]) for t in range(0, 6)))
    out.append("FALSE HIDES (hidden, libyaml reads it, no key twice, every line taken, same tree): %d" % len(false_hide))
    for lines, tests in false_hide[:30]:
        out.append("  tests %s" % tests); out.extend("      | " + l.replace("\t", "<TAB>") for l in lines)
    out.append("controls failed: %d of %d" % (len(ctl_bad), len(CONTROLS)))
    for c in ctl_bad: out.append("  CONTROL FAILED %s want %s got %s" % c)
    def shape(lines):
        t = "\n".join(lines)
        if re.search(r"^\s*- - ", t, re.M): return "a nested block sequence on a dash line (- - z), read as the text `- z`"
        if re.search(r"[\[,{]\s*\?[^ ]", t): return "a flow item that starts with `?` (libyaml: a one-pair mapping with an explicit key), read as text"
        if any(not l.strip() for l in lines[1:-1]): return "a blank line inside a wrapped plain value (libyaml folds it to a newline; the reader joins with a space)"
        return "other"
    out.append("LIMITS: a rewrite libyaml reads differently from the original, left unhidden by the guard: %d, by shape:" % len(lossy))
    groups = collections.defaultdict(list)
    for lines, new in lossy: groups[shape(lines)].append((lines, new))
    for g, items in sorted(groups.items(), key=lambda kv: -len(kv[1])):
        out.append("  %4d  %s" % (len(items), g))
        for lines, new in items[:2]:
            out.append("      --- before"); out.extend("      | " + l.replace("\t", "<TAB>") for l in lines); out.append("      --- after"); out.extend("      | " + l for l in new)
    out.append("a rewrite this oracle's libyaml cannot read, of a key it could: %d" % len(unreadable_after))
    for lines, new, err in unreadable_after[:2]:
        out.append("  --- before"); out.extend("      | " + l.replace("\t", "<TAB>") for l in lines); out.append("  --- after (%s)" % err); out.extend("      | " + l for l in new)
    out.append("a file this oracle's libyaml cannot read that the base rewrites and the guard leaves rewritten (the validator fails it before; the rewrite may make it pass): %d, by libyaml's message:" % len(rewrote_bad))
    by_err = collections.defaultdict(list)
    for lines, new, err in rewrote_bad: by_err[str(err)[:60]].append((lines, new))
    for e, items in sorted(by_err.items(), key=lambda kv: -len(kv[1])):
        out.append("  %4d  %s" % (len(items), e))
        for lines, new in items[:1]:
            out.append("      --- before"); out.extend("      | " + l.replace("\t", "<TAB>") for l in lines); out.append("      --- after"); out.extend("      | " + l for l in new)
    return out




# ---------------------------------------------------------------- xcheck: the real bash compact_fm against the in-process ones

def xcheck(ctx, a):
    out = []; r = random.Random(a.seed); work = tempfile.mkdtemp(prefix="hk-x-")
    cases = [(n, control_doc(t, k)) for n, k, t, _ in CONTROLS]
    for i in range(a.count):
        key, lines = gen_doc(r); cases.append(("fuzz%d" % i, "---\n" + "\n".join(lines) + "\n---\nBody.\n"))
    pop, _ = population(a.repo, a.out); keys = sorted(pop)
    r.shuffle(keys)
    for h in keys[:a.count]:
        cases.append(("pop " + h[:8], pop[h][1].decode("utf-8", "replace")))
    bad = 0
    for name, txt in cases:
        res = {}
        for which, libdir in (("base", ctx.base_dir), ("branch", ctx.branch_dir)):
            p = write(work, which + ".md", txt)
            rc = subprocess.run(["bash", "-c", '. "$1/scripts/lib.sh"; compact_fm "$2"', "x", libdir, p], capture_output=True, text=True).returncode
            res[which] = (rc, open(p, encoding="utf-8", newline="").read())
        p = write(work, "ip.md", txt)
        for which, br in (("base", False), ("branch", True)):
            rr = run_one(ctx, p, br)
            want = (0, rr[1] if rr[0] == "ok" and rr[1] is not None else txt) if rr[0] == "ok" else None
            if want is None:
                if res[which][0] == 0: bad += 1; out.append("  MISMATCH %s %s: in-process crashed (%s), bash exit 0" % (name, which, rr[1]))
            elif res[which] != want:
                try: txt.encode("utf-8")
                except UnicodeEncodeError: continue
                bad += 1; out.append("  MISMATCH %s %s: bash and in-process results differ (exit %s)" % (name, which, res[which][0]))
    out.insert(0, "XCHECK: real bash compact_fm (base and branch) against the in-process runs on %d documents (controls, fuzz, population sample): %d mismatches" % (len(cases), bad))
    return out


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("run"); ap.add_argument("--repo"); ap.add_argument("--base", required=True); ap.add_argument("--branch", required=True)
    ap.add_argument("--out", default="."); ap.add_argument("--seed", type=int, default=1); ap.add_argument("--count", type=int, default=3000)
    a = ap.parse_args()
    ctx = Ctx(a.base, a.branch)
    lines = {"run1": run1, "run2": run2, "run3": run3, "xcheck": xcheck}[a.run](ctx, a)
    print("\n".join(lines))
