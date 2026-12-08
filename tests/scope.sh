#!/bin/bash
# scope.sh: the smoke sections a branch's changes need, from the map at the end of this file.
# usage: tests/scope.sh <base> [<tip>]     one line on stdout: `full`, or the sections, comma-separated, for tests/smoke.sh --only as printed
#        tests/scope.sh --check [<file>]    the map (read from <file>, default this script) against tests/smoke.sh and the skill scripts
# <base>: the commits from the merge-base of <base> and <tip> (default HEAD; rename = both paths). Uncommitted changes are not counted:
# named on stderr (no <tip> given). The map and its check are the working tree's; the sections and their lines are <tip>'s.
# A changed file takes the sections of the first map row whose pattern matches it (fnmatch, `*` crosses `/`); a row `full` = every
# section, `-` = static alone. static is in every list. A file no row matches -> full. tests/smoke.sh itself: a hunk whose lines sit
# inside one sec_<name> function (old side and new side) -> that section; a line outside every section (helpers, fixtures, the runner,
# SECTIONS) -> full. The map is checked first: a gap -> full, the gaps on stderr. Never no run.
# --check, one stderr line per gap, exit 1: a script under skills/*/scripts/ no row matches; a row naming no section of SECTIONS, or
# matching no file; a section whose text (with the top-level helpers it calls, transitively) runs or reads a file whose row lacks it;
# a script's row lacking a section of a script that runs it (its file name in that script's code, comment lines and docstrings aside),
# or of a script whose code names it (templates/, references/, SKILL.md); a skill file a tests/ helper loads lacking the helper's
# sections. A script run by a full-row script (lib.sh) is full itself.
# Reading a section's text: `$SK/...`, `$ROOT/...` and variables assigned such a path (a variable the section or its helpers assign
# takes their values alone, any other every value in smoke.sh); a helper's text ends at its last code line;
# `cp -R "$SK" <dest>` makes <dest> a copy of skills/; a variable or `$(...)` inside a path is `*`; a directory is every file under it;
# all of skills/ (bare `$SK`, `$SK/$n`) is a sweep, not a read. The functions of smoke.sh: bash sources its definitions (the text
# before SECTIONS=) and lists them; a sec_ function ends at the last `}` in column 0 before the next top-level function.
# Limit: the check reads paths as text; a path built another way is not seen. Held by the full run on main and at release.
# exit: 0 printed / map clean, 1 gaps or a git error, 2 usage
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
usage() { echo "scope: $1" >&2; echo "usage: tests/scope.sh <base> [<tip>] | --check [<file>]" >&2; exit 2; }
[ $# -ge 1 ] || usage "a base ref or --check is needed"
case "$1" in
  --check) [ $# -le 2 ] || usage "--check takes one file at most"; MODE=check; ARG=${2:-$0}; [ -f "$ARG" ] || usage "no such file: $ARG" ;;
  -*) usage "unknown argument: $1" ;;
  *) [ $# -le 2 ] || usage "a base and a tip at most"; MODE=scope; ARG=$1; TIP=${2:-} ;;
esac
exec python3 -B - "$MODE" "$ROOT" "$ARG" "$0" "${TIP:-}" <<'PY'
import fnmatch, os, re, subprocess, sys, tempfile
mode, root, arg, me, tip = sys.argv[1:6]
def git(*a):
    r = subprocess.run(["git", "-C", root] + list(a), stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True)
    if r.returncode: sys.stderr.write("scope: git %s: %s" % (" ".join(a), r.stderr)); sys.exit(1)
    return r.stdout

class Unreadable(Exception): pass

def read_map(path):
    t = open(path).read()
    m = re.search(r"^: <<'MAP'\n(.*?)^MAP$", t, re.S | re.M)
    if not m: raise Unreadable("no map in %s" % path)
    rows = []
    for l in m.group(1).splitlines():
        l = l.split("#", 1)[0].split()
        if l: rows.append((l[0], [s for s in l[1:] if s != "-"]))
    return rows

def row_of(rows, f):
    for p, secs in rows:
        if fnmatch.fnmatchcase(f, p): return secs
    return None

def structure(text):
    """(SECTIONS list, {function: (first line, last line)}) of one smoke.sh text"""
    m = re.search(r"^SECTIONS='\n(.*?)^'", text, re.S | re.M)
    if not m: raise Unreadable("no SECTIONS")
    sections = m.group(1).split()
    lines = text.split("\n"); cut = text[:m.start()].count("\n") + 1
    with tempfile.NamedTemporaryFile("w", suffix=".sh", delete=False) as f: f.write("\n".join(lines[:cut - 1]) + "\n")
    try:
        r = subprocess.run(["bash", "-c", 'source "$1" >/dev/null 2>&1 </dev/null; declare -F', "_", f.name],
                           stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, universal_newlines=True, cwd=tempfile.gettempdir())
    finally: os.unlink(f.name)
    names = {l.split()[-1] for l in r.stdout.splitlines() if l.strip()}
    starts = []
    for i, l in enumerate(lines[:cut - 1], 1):
        h = re.match(r"([A-Za-z_][A-Za-z0-9_]*)\(\)", l)
        if h and h.group(1) in names: starts.append((i, h.group(1)))
    found = [n for _, n in starts]
    if len(set(found)) != len(found) or set(found) != names: raise Unreadable("top-level functions not one header line each")
    if any("sec_" + s not in names for s in sections): raise Unreadable("a section in SECTIONS has no sec_ function")
    spans = {}
    for k, (i, n) in enumerate(starts):
        nxt = starts[k + 1][0] if k + 1 < len(starts) else cut
        if n.startswith("sec_"):
            closers = [j for j in range(i + 1, nxt) if lines[j - 1].startswith("}")]
            if not closers: raise Unreadable("%s has no closing brace" % n)
            end = closers[-1]
        else:   # a helper: up to its last code line; the comment above the next function is not its text
            end = max(j for j in range(i, nxt) if lines[j - 1].strip() and not lines[j - 1].lstrip().startswith("#"))
        spans[n] = (i, end)
    return sections, spans, lines

def section_at(spans, ln):
    for n, (a, b) in spans.items():
        if n.startswith("sec_") and a < ln <= b: return n[4:]
    return None

TOK = re.compile(r'\$\{?([A-Za-z_]\w*)\}?"?((?:/[^\s"\'`;|&<>()]*)?)')
def path_vars(text):
    vals = {}
    for m in re.finditer(r'(?<![\w$])([A-Za-z_]\w*)=(?:"([^"\n]*)"|([^\s;)"\']+))', text):
        v = m.group(2) if m.group(2) is not None else m.group(3)
        if m.group(1) not in ("SK", "ROOT") and re.match(r'"?\$\{?\w+\}?"?/', v): vals.setdefault(m.group(1), set()).add(v)
    aliases = set(re.findall(r'cp -R "\$SK" "([^"]+)"', text))
    return vals, aliases

def expand(name, tail, vals, seen=()):
    if name == "SK": return ["skills" + tail]
    if name == "ROOT": return [tail[1:]]
    out = []
    if name in vals and name not in seen:
        for v in vals[name]:
            v = v.strip('"'); m = TOK.match(v)
            if m: out += expand(m.group(1), (m.group(2) or "") + v[m.end():] + tail, vals, seen + (name,))
    return out

def refs(text, vals, aliases):
    for a in aliases: text = text.replace('"%s"' % a, '"$SK"').replace(a + "/", "$SK/")
    pats = set()
    for m in TOK.finditer(text):
        for p in expand(m.group(1), m.group(2) or "", vals):
            p = re.sub(r'\$\{[^}]*\}?|\$\w+|\$$', "*", p).rstrip('\\"\',.:/')
            if p not in ("", "skills", "skills/*", "*"): pats.add(p)
    for m in re.finditer(r'(?<![\w.-])([a-z-]+/(?:(?:scripts|templates|references)/[A-Za-z0-9_.-]+|SKILL\.md))', text):
        if os.path.isfile(os.path.join(root, "skills", m.group(1))): pats.add("skills/" + m.group(1))   # a literal word, wherever it sits
    return pats

JOIN = re.compile(r'"\s*,\s*"')   # os.path.join("a", "b") reads as "a/b"
def named_files(code, skill):
    """the non-script files a script's code names: [<skill>/](templates|references)[/<file>] and SKILL.md. ../ or no prefix =
    its own skill, ./ = any skill (a script that cds into each), a named skill = that one; a directory with no file = all of it"""
    code, pats = JOIN.sub("/", code), set()
    for m in re.finditer(r'(\./|\.\./)?(?:([a-z-]+)/)?(templates|references)(?:/([A-Za-z0-9_.*-]+))?', code):
        k = m.group(2) if m.group(2) and os.path.isdir(os.path.join(root, "skills", m.group(2))) else ("*" if m.group(1) == "./" else skill)
        pats.add("skills/%s/%s/%s" % (k, m.group(3), m.group(4) or "*"))
    for m in re.finditer(r'(\./)?SKILL\.md', code): pats.add("skills/%s/SKILL.md" % ("*" if m.group(1) else skill))
    return pats
def loads(text):
    """the skills/ files a tests/ helper loads: $SK/... paths, and literal skills/... words (os.path.join, a for list, a cd);
    a for variable stands for its list's first word; here a sweep of skills/ counts (check-refs and check-sizes read them all)"""
    text = JOIN.sub("/", text)
    for m in re.finditer(r'for (\w+) in ([^;\n]+);', text):
        w = m.group(2).split()[0].strip('"')
        if "/" in w: text = re.sub(r'"?\$\{?%s\}?"?' % m.group(1), w, text)
    vals, aliases = path_vars(text)
    pats = set(p for p in refs(text, vals, aliases) if p.startswith("skills/"))
    for m in re.finditer(r'(?<![\w$./-])(skills(?:/[A-Za-z0-9_.*$-]+)*)|\.\./(skills(?:/[A-Za-z0-9_.*$-]+)*)', text):
        p = re.sub(r'\$\w+', "*", m.group(1) or m.group(2)).rstrip("/")
        pats.add("skills/*" if p == "skills" else p)
    return pats

def files_of(pat, files, dirs):
    if not any(c in pat for c in "*?[") and pat in dirs: pat += "/*"
    return [f for f in files if fnmatch.fnmatchcase(f, pat)]

def check(rows, text):
    gaps = []
    sections, spans, lines = structure(text)
    files = git("ls-files", "--cached", "--others", "--exclude-standard").splitlines()
    dirs = {os.path.dirname(f) for f in files}; d = set(dirs)
    for x in d:
        while x: dirs.add(x); x = os.path.dirname(x)
    scripts = [f for f in files if fnmatch.fnmatchcase(f, "skills/*/scripts/*")]
    for s in scripts:
        if row_of(rows, s) is None: gaps.append("%s: a script no row matches" % s)
    for p, secs in rows:
        for s in secs:
            if s != "full" and s not in sections: gaps.append("row %s: %s is no section in SECTIONS" % (p, s))
        if not any(fnmatch.fnmatchcase(f, p) for f in files): gaps.append("row %s: matches no file" % p)
    whole = "\n".join(lines)
    vals, aliases = path_vars(whole)
    body = lambda n: "\n".join(lines[spans[n][0] - 1:spans[n][1]])
    helpers = [n for n in spans if not n.startswith("sec_")]
    def calls(t, seen):
        for h in helpers:
            if h not in seen and re.search(r'(?<![\w-])%s(?![\w-])' % re.escape(h), t):
                seen.add(h); calls(body(h), seen)
        return seen
    for s in sections:
        if s == "static": continue
        t = body("sec_" + s); t = "\n".join([t] + [body(h) for h in sorted(calls(t, set()))])
        lv, la = path_vars(t)   # a variable the section or its helpers assign takes those values alone; others, the file's
        mine = set(re.findall(r'(?<![\w$])([A-Za-z_]\w*)=', t))
        v = dict((k, x) for k, x in vals.items() if k not in mine); v.update(lv)
        for p in sorted(refs(t, v, aliases | la)):
            for f in files_of(p, files, dirs):
                if f == "tests/smoke.sh": continue
                r = row_of(rows, f)
                if r is None: gaps.append("%s: no row; section %s runs or reads it" % (f, s))
                elif "full" not in r and s not in r: gaps.append("%s: row lacks %s, which runs or reads it" % (f, s))
    def carries(f, rx, why):   # f's row holds every section of rx: what runs or loads f inherits rx's sections
        rf = row_of(rows, f)
        if rf is None: gaps.append("%s: no row; %s" % (f, why)); return
        if "full" in rf: return
        if "full" in rx: gaps.append("%s: row not full; %s, whose row is full" % (f, why)); return
        for s in rx:
            if s not in rf: gaps.append("%s: row lacks %s, a section of %s" % (f, s, why))
    names = {}
    for s in scripts: names.setdefault(os.path.basename(s), []).append(s)
    for x in scripts:
        code = open(os.path.join(root, x)).read()
        if x.endswith(".py"): code = re.sub(r'"""[\s\S]*?"""|\'\'\'[\s\S]*?\'\'\'', '""', code)   # docstrings are prose
        code = "\n".join(l for l in code.splitlines() if not l.lstrip().startswith("#"))
        rx = row_of(rows, x) or []
        for n, ys in names.items():
            if n == os.path.basename(x) or not re.search(r'(?<![\w.-])%s(?![\w.-])' % re.escape(n), code): continue
            for y in ys: carries(y, rx, "%s, which runs it" % x)
        for p in named_files(code, x.split("/")[1]):
            for f in files_of(p, files, dirs):
                if f not in scripts: carries(f, rx, "%s, which names it" % x)
    for h in files:   # a tests/ helper a section runs: its sections pass to the skill files it loads, sweeps included
        if not re.match(r"tests/[^/]+\.(sh|py)$", h) or h in ("tests/smoke.sh", "tests/scope.sh"): continue
        rh = row_of(rows, h) or []
        for p in loads(open(os.path.join(root, h)).read()):
            for f in files_of(p, files, dirs): carries(f, rh, "%s, which loads it" % h)
    return list(dict.fromkeys(gaps))   # one line per gap, in the order found

try:
    smoke = open(os.path.join(root, "tests/smoke.sh")).read()
    if mode == "check":
        gaps = check(read_map(arg), smoke)
        for g in gaps: sys.stderr.write("scope: %s\n" % g)
        sys.exit(1 if gaps else 0)
    def full(why): sys.stderr.write("scope: full: %s\n" % why); print("full"); sys.exit(0)
    rows = read_map(me)
    base = git("merge-base", arg, tip or "HEAD").strip()
    if not tip:
        dirty = git("status", "--porcelain", "--untracked-files=no")
        if dirty: sys.stderr.write("scope: not counted, uncommitted:\n" + dirty)
    tip = tip or "HEAD"
    sections, spans, _ = structure(git("show", "%s:tests/smoke.sh" % tip))
    gaps = check(rows, smoke)
    if gaps:
        for g in gaps: sys.stderr.write("scope: map gap: %s\n" % g)
        print("full"); sys.exit(0)
    want = {"static"}
    for l in git("diff", "--name-status", "--no-renames", base, tip).splitlines():
        f = l.split("\t", 1)[1]
        if f == "tests/smoke.sh":
            if not l.startswith("M"): full("%s is new or gone" % f)
            old = structure(git("show", "%s:tests/smoke.sh" % base))[1]
            for h in re.finditer(r"^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", git("diff", "-U0", base, tip, "--", f), re.M):
                a, b, c, d = int(h.group(1)), int(h.group(2) or 1), int(h.group(3)), int(h.group(4) or 1)
                at = [section_at(old, n) for n in range(a, a + b)] + [section_at(spans, n) for n in range(c, c + d)]
                if None in at: full("%s: lines %s outside every section" % (f, h.group(0).strip("@ ")))
                want.update(at)
            continue
        r = row_of(rows, f)
        if r is None or "full" in r: full("%s: %s" % (f, "no row" if r is None else "a full row"))
        want.update(r)
    print(",".join(s for s in sections if s in want))
except Unreadable as e:
    sys.stderr.write("scope: cannot read the sections of tests/smoke.sh (%s)%s\n" % (e, "" if mode == "check" else ": full"))
    if mode == "check": sys.exit(1)
    print("full")
PY

# the map: <pattern> <section>... | full | -   (first match wins; static is implied in every row)
: <<'MAP'
tests/fixtures/app-writes/*                               merge shape
tests/fixtures/import/*                                   import
tests/fixtures/shape/*                                    merge shape
tests/scope.sh                                            -
Boards/Skills?Pipeline.lanework/.[sba]*/*                 full
Boards/Skills?Pipeline.lanework/CLAUDE.md                 release_gate
skills/lanework/scripts/lib.sh                            full
skills/lanework/scripts/frontmatter.py                    full
.claude-plugin/plugin.json                                plugin signature
CLAUDE.md                                                 heal_board release_gate versions
README.md                                                 label_kinds
scripts/release.sh                                        release_gate
skills/discovery/SKILL.md                                 founding label_kinds lane_actors merge signature usage_guard watch
skills/discovery/references/board.md                      founding label_kinds lane_actors merge signature usage_guard watch
skills/discovery/references/conduct.md                    founding label_kinds lane_actors merge signature usage_guard watch
skills/discovery/references/corners.md                    founding label_kinds lane_actors merge signature usage_guard watch
skills/discovery/references/records.md                    founding label_kinds lane_actors merge signature usage_guard watch
skills/discovery/references/rounds.md                     discovery founding label_kinds lane_actors merge signature usage_guard watch
skills/discovery/scripts/file-question.sh                 board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/scripts/file-record.sh                   braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/scripts/found-discovery-board.sh         board_writes braces cite_as compact_form discovery filing_defaults founding heal_descriptors label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/scripts/settle-question.sh               braces compact_form discovery founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/board.md                       board_writes braces cite_as compact_form discovery filing_defaults founding heal_descriptors label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/fact-card.md                   board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/glossary.md                    board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/lanes.md                       board_writes braces cite_as compact_form discovery filing_defaults founding guide_floor heal_descriptors label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/map-card.md                    board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/question-card.md               board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/record.md                      board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/ruling.md                      board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/discovery/templates/topic-card.md                  board_writes braces cite_as compact_form discovery filing_defaults founding label_kinds lane_actors lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature usage_guard watch
skills/heal/SKILL.md                                      founding label_kinds lane_actors merge signature usage_guard watch
skills/heal/references/descriptors.md                     braces founding guide_floor heal_descriptors label_kinds lane_actors lint_ask merge signature usage_guard watch
skills/heal/scripts/heal-descriptors.py                   braces guide_floor heal_descriptors label_kinds lane_actors lint_ask signature usage_guard
skills/import/SKILL.md                                    founding label_kinds lane_actors merge signature usage_guard watch
skills/import/references/mapping.md                       founding label_kinds lane_actors merge signature usage_guard watch
skills/import/scripts/obsidian-kanban-to-lanework-csv.py  import label_kinds signature usage_guard
skills/import/scripts/trello-to-lanework-csv.py           import label_kinds signature usage_guard
skills/lanework/SKILL.md                                  founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/authority.md                   founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/board-kinds.md                 arm_pass by_read founding label_kinds lane_actors merge signature start_card usage_guard watch
skills/lanework/references/finding.md                     founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/format.md                      founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/founding.md                    founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/healing.md                     founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/lease.md                       founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/reading.md                     founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/references/writes.md                      founding label_kinds lane_actors merge signature usage_guard watch
skills/lanework/scripts/found-board.sh                    arm_pass board_writes braces by_read cite_as compact_form discovery filing_defaults founding guide_floor headers heal_board heal_descriptors label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting merge migrate plan post_comment shape signature start_card usage_guard watch
skills/lanework/scripts/heal-board.py                     full
skills/lanework/scripts/lease.sh                          arm_pass board_writes braces by_read cite_as commit_board compact_form discovery filing_defaults founding headers label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature start_card usage_guard watch
skills/lanework/scripts/read-board.sh                     arm_pass cite_as founding guide_floor label_kinds lease signature usage_guard
skills/lanework/scripts/sign-board.py                     full
skills/lanework/templates/datapoint-lanes.md              braces founding guide_floor heal_descriptors label_kinds lane_actors lint_ask signature usage_guard
skills/lanework/templates/design-loop-lanes.md            braces founding guide_floor heal_descriptors label_kinds lane_actors lint_ask signature usage_guard
skills/lanework/templates/index.md                        founding label_kinds lane_actors shape signature
skills/lanework/templates/label-kinds.md                  full
skills/lanework/templates/pipeline-index.md               arm_pass board_writes braces by_read compact_form discovery filing_defaults founding guide_floor headers heal_board heal_descriptors label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_waiting merge migrate post_comment shape signature start_card usage_guard watch
skills/lanework/templates/pipeline-lanes.md               arm_pass board_writes braces by_read compact_form discovery filing_defaults founding guide_floor headers heal_board heal_descriptors label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_waiting merge migrate post_comment shape signature start_card usage_guard watch
skills/merge/SKILL.md                                     founding label_kinds lane_actors merge signature usage_guard watch
skills/merge/references/rules.md                          founding label_kinds lane_actors merge signature usage_guard watch
skills/merge/scripts/lanework-merge.py                    braces founding label_kinds merge signature usage_guard
skills/merge/scripts/merge-board.sh                       braces founding label_kinds merge signature usage_guard
skills/migrate/SKILL.md                                   founding label_kinds lane_actors merge signature usage_guard watch
skills/migrate/references/rules.md                        founding label_kinds lane_actors merge signature usage_guard watch
skills/migrate/scripts/migrate-asks.py                    guide_floor label_kinds migrate usage_guard
skills/plan/SKILL.md                                      founding label_kinds lane_actors merge signature usage_guard watch
skills/plan/references/board.md                           founding label_kinds lane_actors merge signature usage_guard watch
skills/plan/references/map.md                             founding label_kinds lane_actors merge signature usage_guard watch
skills/plan/references/sessions.md                        founding label_kinds lane_actors merge signature usage_guard watch
skills/plan/references/tickets.md                         founding label_kinds lane_actors merge signature usage_guard watch
skills/plan/scripts/claim-ticket.sh                       board_writes braces cite_as commit_board founding headers label_kinds lease lint_leases plan shape signature start_card usage_guard
skills/plan/scripts/deps.sh                               board_writes braces cite_as founding label_kinds lease plan shape signature usage_guard
skills/plan/scripts/file-ticket.sh                        board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/plan/scripts/found-plan-board.sh                   board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/plan/scripts/frontier.sh                           cite_as founding label_kinds plan signature usage_guard
skills/plan/scripts/resolve-ticket.sh                     board_writes braces cite_as founding label_kinds lease plan shape signature usage_guard
skills/plan/templates/board.md                            board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/plan/templates/lanes.md                            board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/plan/templates/map-card.md                         board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/plan/templates/resolution.md                       board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/plan/templates/ticket-card.md                      board_writes braces cite_as compact_form filing_defaults founding label_kinds lane_actors lease plan shape signature start_card usage_guard
skills/watch/SKILL.md                                     founding label_kinds lane_actors merge signature usage_guard watch
skills/watch/references/arming.md                         founding label_kinds lane_actors merge signature usage_guard watch
skills/watch/references/events.md                         founding label_kinds lane_actors merge signature usage_guard watch
skills/watch/references/responding.md                     founding label_kinds lane_actors merge signature usage_guard watch
skills/watch/scripts/arm-pass.sh                          arm_pass by_read founding label_kinds lane_actors signature start_card usage_guard watch
skills/watch/scripts/watch-boards.sh                      founding label_kinds lane_actors merge signature usage_guard watch
skills/work/SKILL.md                                      founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/companions.md                      founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/counsel.md                         founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/evidence.md                        founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/fixer.md                           founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/lead.md                            founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/researcher.md                      founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/reviewer.md                        founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/shaper.md                          founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/sweep.md                           founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/team.md                            founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/tiers.md                           founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/traps.md                           founding label_kinds lane_actors lease merge signature usage_guard watch
skills/work/references/writing.md                         board_writes braces commit_board founding headers label_kinds lane_actors lease lint_leases merge shape signature start_card usage_guard watch
skills/work/scripts/ask-key.py                            board_writes braces cite_as commit_board compact_form discovery filing_defaults founding guide_floor headers label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting migrate plan post_comment shape signature start_card usage_guard watch
skills/work/scripts/commit-board.sh                       board_writes commit_board founding label_kinds lease signature start_card usage_guard
skills/work/scripts/file-card.sh                          arm_pass board_writes braces commit_board filing_defaults founding guide_floor heal_board heal_descriptors label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_waiting post_comment shape signature start_card usage_guard
skills/work/scripts/label-card.sh                         board_writes braces founding label_kinds lease shape signature start_card usage_guard
skills/work/scripts/lint-ask.sh                           board_writes braces cite_as commit_board compact_form discovery filing_defaults founding headers label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature start_card usage_guard watch
skills/work/scripts/lint-leases.sh                        by_read founding label_kinds lease lint_leases lint_symlinks shape signature start_card usage_guard
skills/work/scripts/lint-stamps.sh                        board_writes founding label_kinds lease lint_stamps lint_symlinks post_comment shape signature start_card usage_guard
skills/work/scripts/lint-waiting-clears.sh                arm_pass braces compact_form discovery founding label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature start_card usage_guard watch
skills/work/scripts/move-card.sh                          board_writes braces commit_board founding headers label_kinds lease lint_leases shape signature start_card usage_guard
skills/work/scripts/post-ask.sh                           board_writes braces cite_as commit_board compact_form discovery filing_defaults founding headers label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature start_card usage_guard watch
skills/work/scripts/post-comment.sh                       board_writes braces cite_as commit_board compact_form discovery filing_defaults founding headers label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment shape signature start_card usage_guard watch
skills/work/scripts/start-card.sh                         board_writes braces commit_board founding headers label_kinds lease lint_leases shape signature start_card usage_guard
skills/work/templates/ask.md                              label_kinds lease signature watch
skills/work/templates/counsel-prompt.md                   label_kinds lease signature
skills/work/templates/counsel-record.md                   label_kinds lease signature
skills/work/templates/farmed-prompt.md                    label_kinds lease signature
skills/work/templates/fixer-phase1-report.md              label_kinds lease signature
skills/work/templates/fixer-phase2-report.md              label_kinds lease signature
skills/work/templates/research-record.md                  label_kinds lease signature
skills/work/templates/result-record.md                    label_kinds lease signature
skills/work/templates/review-verdict.md                   label_kinds lease signature
tests/check-refs.sh                                       label_kinds
tests/check-sizes.sh                                      label_kinds
tests/fixtures/founded-discovery-index.md                 label_kinds shape
tests/fixtures/founded-pipeline-index.md                  label_kinds shape
tests/fixtures/founded-plain-index.md                     label_kinds shape
tests/import-case.py                                      import
tests/merge-case.sh                                       merge
tests/fixtures/ask-vectors/*                              lint_ask
tests/fixtures/heal/*                                     heal_board
tests/fixtures/migrate/*                                  migrate
tests/scenarios/*                                         -
Boards/*                                                  -
skills/*/SKILL.md                                         -
skills/*/references/*                                     -
skills/*/templates/*                                      -
docs/*                                                    -
CHANGELOG.md                                              -
CONTEXT.md                                                -
LICENSE                                                   -
.github/*                                                 -
.gitignore                                                -
MAP
