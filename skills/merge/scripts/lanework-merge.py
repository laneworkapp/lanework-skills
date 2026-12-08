#!/usr/bin/env python3
"""lanework-merge: resolve git merges of Lanework boards. Rules: ../references/rules.md.

usage:
  lanework-merge.py driver [--quiet] <base> <ours> <theirs> <path>   git merge driver (%O %A %B %P)
  lanework-merge.py resolve <repo> [--model M]   placement pass over unmerged board paths, then report
  lanework-merge.py install <repo>               .gitattributes rule + this clone's drivers

python3, stdlib only. Frontmatter is read and written through lanework/scripts/frontmatter.py (the shared gate, the validator's
reader, the one quoting function): install copies this file and that module into the clone's git dir, side by side, and every
resolve refreshes both there. A copy with no frontmatter.py beside it (an install made before the module, or a partial copy) refuses
with one line, exit 1, and does nothing: git keeps the conflict, and merge-board.sh <repo> refreshes the install.
install registers two drivers: merge.lanework (driver) and merge.lanework.recursive = lanework-inner
(the driver with --quiet, for git's inner merge of merge bases).
A board document's ours or theirs outside the written form (frontmatter.py) is refused, never read: the driver keeps ours byte for
byte, exits 1 and names the side, line and rule on stderr; the pass leaves that path unmerged and untouched and names it the same way.
A base outside it (not UTF-8 included) merges as no base at all (owner ruling): ours kept, the other side's whole file in the merge
comment (a lane or board: under its merged-from heading), the line saying the old version could not be read, with its line and rule.
The driver never writes outside the file git hands it: when a merge would lose text it writes the
merged file with no markers and exits 1, and the pass keeps the losing side in a merge comment.
Merge comments are signed {name: claude, kind: agent, model: M, session: "merge"} when
LANEWORK_MERGE_MODEL (or --model) names the agent's model, else {name: merge, ...}.

Exit codes:
  driver   exit 0 merged, file written. exit 1 stopped for the pass: text to keep, trash against a
           later edit, a rename-paired card, a non-board path, a side outside the written form or an error
           (ours is kept, flagged). A board document's base and theirs are read through a leading UTF-8
           byte-order mark; one whose ours has the mark is an error (ours kept byte for byte, never
           rewritten), and the pass leaves it unmerged too.
           --quiet writes the merged file and exits 0 even when one side's text would be lost;
           it still exits 1 for a non-board path, a rename-paired card or an error.
  resolve  exit 0 every unmerged board path resolved. exit 1 something is left (a refused side's path included), a card placed
           out of a deleted lane could not be restamped (its index.md outside the written form), or a touched board fails validation: the
           validator fails, or prints more copies of a DEPRECATED line than the two sides' commits (HEAD, the operation's
           head) hold together; a line on neither is one such. A side that cannot be read counts none, named on stderr.
  install  exit 0 done.
  any      exit 2 usage (this text on stderr): unknown subcommand, too few arguments, `--model` with no value.
           exit 2 too when <repo> is not a git repo (resolve, install): `lanework-merge: not a git repo: <path>`.
           exit 1, one line, nothing done: no frontmatter.py beside this file (in a skills tree: lanework/scripts/ beside merge/).
"""
import collections, copy, datetime, importlib.util, io, os, re, shutil, subprocess, sys, tarfile, tempfile, uuid as uuidlib


def module_path():
    """frontmatter.py for this copy: beside it (an install in a clone's git dir), else, in a skills tree (this file in
    merge/scripts/), lanework/scripts/frontmatter.py. Never a path elsewhere: a work tree's own files are not code to load."""
    here = os.path.dirname(os.path.abspath(__file__))
    beside = os.path.join(here, 'frontmatter.py')
    if os.path.isfile(beside):
        return beside
    tree = os.path.join(os.path.dirname(os.path.dirname(here)), 'lanework', 'scripts', 'frontmatter.py')
    if os.path.basename(here) == 'scripts' and os.path.basename(os.path.dirname(here)) == 'merge' and os.path.isfile(tree):
        return tree
    return None


NEEDS = ('gate', 'parse_document', 'emit_key', 'splice', 'Refused', 'WRITTEN')   # what this driver calls in the module


def load_frontmatter():
    """The shared frontmatter module, or None when it is missing or older than this driver (a name it needs is absent)."""
    p = module_path()
    if not p:
        return None
    dont = sys.dont_write_bytecode
    sys.dont_write_bytecode = True   # no __pycache__ beside the module, in a skills tree or a git dir
    try:
        spec = importlib.util.spec_from_file_location('lanework_frontmatter', p)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
    except Exception:
        return None
    finally:
        sys.dont_write_bytecode = dont
    return mod if all(hasattr(mod, n) for n in NEEDS) else None


FM = load_frontmatter()

UUID = re.compile(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
HEADER = '**Merged two edits to this card.**'
ATTR = '**/*.lanework/** merge=lanework'
SINGLE_KINDS = {'priority'}                       # the guide's suggested definition is single
OURS_KEYS = {'schema', 'kind', 'id', 'created', 'remote', 'remote-state'}
VERSIONED = {'CLAUDE.md', 'AGENTS.md', '.gitignore'}
APP_DIRS = {'.schema', '.bin', '.agentguide'}     # the app's folders: each file versioned as one, the higher version wins


def is_uuid(s):
    return bool(UUID.match(s or ''))


def now_utc():
    return datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


# ---------------------------------------------------------------- git

def git(repo, *args, input=None, check=True):
    r = subprocess.run(['git', '-C', repo] + list(args), input=input, capture_output=True)
    if check and r.returncode != 0:
        raise RuntimeError('git %s: %s' % (' '.join(args), r.stderr.decode(errors='replace').strip()))
    return r.stdout


def git_ok(repo, *args):
    return subprocess.run(['git', '-C', repo] + list(args), capture_output=True).returncode == 0


def state_dir(repo):
    d = git(repo, 'rev-parse', '--git-common-dir').decode().strip()
    d = os.path.join(repo, d) if not os.path.isabs(d) else d
    d = os.path.join(d, 'lanework-merge')
    os.makedirs(d, exist_ok=True)
    return d


def rev(repo, name):
    r = subprocess.run(['git', '-C', repo, 'rev-parse', '-q', '--verify', name + '^{commit}'], capture_output=True)
    return r.stdout.decode().strip() if r.returncode == 0 else None


# ---------------------------------------------------------------- paths

def classify(path):
    """Repo-relative path -> dict(board, rel, cls, card, loc, within) or None if not on a board."""
    segs = path.split('/')
    for i, s in enumerate(segs[:-1]):
        if s.endswith('.lanework'):
            board, rel = '/'.join(segs[:i + 1]), segs[i + 1:]
            break
    else:
        return None
    c = {'board': board, 'rel': rel, 'cls': 'other', 'card': None, 'loc': None, 'within': None}
    if rel[0] == '.log':
        c['cls'] = 'log'
    elif rel[0] in VERSIONED or rel[0] in APP_DIRS:
        c['cls'] = 'versioned'
    elif rel == ['index.md']:
        c['cls'] = 'board'
    elif is_uuid(rel[0]) and rel[1:] == ['index.md']:
        c['cls'] = 'lane'
    elif len(rel) >= 3 and is_uuid(rel[0]) and is_uuid(rel[1]):
        c.update(cls='card', card=rel[1], loc=tuple(rel[:2]), within=rel[2:])
    elif rel[0] == '.trash' and len(rel) >= 4 and is_uuid(rel[1]) and is_uuid(rel[2]):
        c.update(cls='card', card=rel[2], loc=tuple(rel[:3]), within=rel[3:])
    elif rel[0] == '.trash' and len(rel) >= 3 and is_uuid(rel[1]):
        c.update(cls='card', card=rel[1], loc=tuple(rel[:2]), within=rel[2:])  # a trashed card, or lane
    return c


def doc_kind(within):
    w = within or []
    if w == ['index.md']:
        return 'card'
    if len(w) == 3 and w[0] == 'comments' and w[2] == 'index.md':
        return 'comment'
    # a relation, live or in relations/.trash: merged as a comment is
    if w[:1] == ['relations'] and w[-1:] == ['index.md'] and (len(w) == 3 or (len(w) == 4 and w[1] == '.trash')):
        return 'relation'
    if len(w) in (3, 5) and w[-3] == 'attachments' and w[-1] == 'index.md':
        return 'attachment'
    return None


def is_trash(loc):
    return bool(loc) and loc[0] == '.trash'


# ---------------------------------------------------------------- documents (read and written through frontmatter.py)

def no_empty(v):
    """v without the empty (null) items of its lists, nested ones included: a merge never writes one (the validator fails it)."""
    if isinstance(v, list):
        return [no_empty(x) for x in v if x is not None]
    if isinstance(v, dict):
        return {k: no_empty(x) for k, x in v.items()}
    return v


BOM, BOM_BYTES = '﻿', b'\xef\xbb\xbf'


class MarkedOurs(Exception):
    """Our side of a board document starts with a UTF-8 byte-order mark: never merged over, left as a conflict."""


class RefusedSide(Exception):
    """A board document outside the written form (frontmatter.py): never read or written, its path left as it is.
    side: which copy (base, ours, theirs, or a file the pass would restamp); rule and line: the gate's refusal."""

    def __init__(self, side, rule, line):
        Exception.__init__(self, side, rule, line)
        self.side, self.rule, self.line, self.path = side, rule, line, None

    def __str__(self):
        return '%s, line %d: %s: %s' % (self.side, self.line, self.rule, FM.WRITTEN[self.rule])


class Unwritable(Exception):
    """A merge whose result the gate would refuse: never written. The driver keeps ours; the pass leaves the path and names it."""


def drop_bom(text):
    """A board document's text with a leading UTF-8 byte-order mark dropped: base and theirs are read through the mark."""
    return text[len(BOM):] if text.startswith(BOM) else text


_GATED, _VALUES = {}, {}   # one gate and one read per distinct file in a run: the driver meets each side several times


def gate(data):
    """frontmatter.py's gate on bytes, remembered for the run (its result never changes for the same bytes)."""
    if data not in _GATED:
        _GATED[data] = FM.gate(data)
    return _GATED[data]


def values_of(text):
    """The validator's reading of an accepted document's frontmatter, remembered for the run. A copy: callers may not share it."""
    if text not in _VALUES:
        _VALUES[text] = FM.parse_document(text)
    return copy.deepcopy(_VALUES[text])


class Doc:
    """A board document the gate accepts: each top-level key's lines as written (line ends off), their values as the validator
    reads them, the frontmatter's line end (LF or CRLF, one for all of it), and after the closing `---` its line end ('' at the
    end of the file) and the body, byte for byte. Raises RefusedSide for text outside the written form."""

    def __init__(self, text, side='ours'):
        refusal, spans = gate(text.encode('utf-8', 'surrogateescape'))
        if refusal:
            raise RefusedSide(side, *refusal)
        lines = text.split('\n')
        self.nl = '\r\n' if lines[0].endswith('\r') else '\n'
        cut = len(self.nl) - 1
        self.entries = [(k, [l[:len(l) - cut] for l in lines[a - 1:b]]) for k, a, b in spans]
        close = spans[-1][2] if spans else 1   # the closing `---`, 0-based
        rest = '\n'.join(lines[close:])[3:]    # after the closing `---`: its line end, then the body
        self.end = rest[:len(self.nl)] if rest.startswith(self.nl) else rest[:1] if rest[:1] == '\n' else ''
        self.body = rest[len(self.end):]
        self.values = values_of(text)

    def lines(self, key):
        return next((ls for k, ls in self.entries if k == key), None)

    def get(self, key, default=None):
        return self.values.get(key, default) if self.lines(key) is not None else default


def read_text(data, side='ours'):
    """A board document's bytes as text, a leading byte-order mark read through, once the gate accepts it. Raises RefusedSide."""
    if data.startswith(BOM_BYTES):
        data = data[len(BOM_BYTES):]
    refusal, _ = gate(data)
    if refusal:
        raise RefusedSide(side, *refusal)
    return data.decode('utf-8')


def read_doc(data, side='ours'):
    """bytes or text -> Doc, a leading byte-order mark read through. Raises RefusedSide (not UTF-8 included)."""
    return Doc(read_text(data, side) if isinstance(data, bytes) else drop_bom(data), side)


def doc_or_none(data):
    """A Doc, or None for a file outside the written form (a report's name, a check that only matches): never read past the gate."""
    try:
        return read_doc(data) if data else None
    except RefusedSide:
        return None


def render(entries, end, body, nl):
    """A document from key lines, the closing `---`'s line end and the body: every frontmatter line takes nl."""
    return ''.join(l + nl for l in ['---'] + [l for _, ls in entries for l in ls]) + '---' + (end or (nl if body else '')) + body


# A `timestamp` value as the schema has it (YAML 1.1): a day, or a day with a time and an optional zone. No zone reads as UTC.
STAMP = re.compile(r'^([0-9]{4})-([0-9]{1,2})-([0-9]{1,2})(?:(?:[Tt]|[ \t]+)([0-9]{1,2}):([0-9]{2}):([0-9]{2})'
                   r'(?:\.([0-9]*))?(?:[ \t]*(Z|([-+])([0-9]{1,2})(?::([0-9]{2}))?))?)?$')


def stamp_at(doc, key='modified'):
    """The instant of `<key>.at`, always zone-aware (UTC when the stamp has no zone), or None."""
    v = doc.get(key) if doc else None
    m = STAMP.match(str(v.get('at')).strip()) if isinstance(v, dict) and v.get('at') is not None else None
    if not m:
        return None
    y, mo, d, h, mi, s, frac, z, sign, zh, zm = m.groups()
    try:
        tz = datetime.timezone.utc
        if sign:
            off = datetime.timedelta(hours=int(zh), minutes=int(zm or 0))
            tz = datetime.timezone(off if sign == '+' else -off)
        return datetime.datetime(int(y), int(mo), int(d), int(h or 0), int(mi or 0), int(s or 0),
                                 int(((frac or '') + '000000')[:6]), tzinfo=tz)
    except ValueError:
        return None


def stamp_desc(doc):
    v = doc.get('modified') if doc.lines('modified') is not None else doc.get('created')
    if doc.lines('modified') is None and doc.lines('created') is None:
        return 'unstamped'
    v = v if isinstance(v, dict) else {}
    by = v.get('by')
    name = by.get('name') if isinstance(by, dict) else None
    return '%s, %s' % (v['at'] if v.get('at') is not None else 'no time', name if name is not None else 'the owner')


def later(eo, et):
    """'theirs' only when theirs carries the strictly later modified stamp; ties go to ours."""
    ao, at = stamp_at(eo) or stamp_at(eo, 'created'), stamp_at(et) or stamp_at(et, 'created')
    if at is not None and (ao is None or at > ao):
        return 'theirs'
    return 'ours'


def label_key(e):
    if not isinstance(e, dict):
        return ('?', str(e).lower())
    k = e.get('kind')
    t = (k.get('type') if isinstance(k, dict) else k) or ''
    return (str(t).lower(), str(e.get('text', '')).lower())


def same(a, b):
    """Equal values of one type all the way down: true, 1 and 1.0 differ (Python's == takes them as one), as do a list and a tuple."""
    if type(a) is not type(b):
        return False
    if isinstance(a, dict):
        return a.keys() == b.keys() and all(same(a[k], b[k]) for k in a)
    if isinstance(a, (list, tuple)):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    return a == b


def three_way_list(b, o, t, keyf, win, merge_item=None):
    """3-way set merge: additions from both sides kept, a removal on one side honored."""
    bm, om, tm = ({keyf(x): x for x in l} for l in (b, o, t))
    out, seen = [], set()
    for k in [keyf(x) for x in o] + [keyf(x) for x in t]:
        if k in seen:
            continue
        seen.add(k)
        ib, io, it = k in bm, k in om, k in tm
        if io and it:
            vo, vt, vb = om[k], tm[k], bm.get(k)
            if same(vo, vt) or same(vt, vb):
                out.append(vo)
            elif same(vo, vb):
                out.append(vt)
            else:
                out.append(merge_item(vb, vo, vt) if merge_item else (vt if win == 'theirs' else vo))
        elif io:
            if not ib or not same(om[k], bm[k]):
                out.append(om[k])
        elif it:
            if not ib or not same(tm[k], bm[k]):
                out.append(tm[k])
    return out


def merge_labels(b, o, t, win, singles):
    b, o, t = (x if isinstance(x, list) else [] for x in (b, o, t))
    kind = lambda e: label_key(e)[0]
    plain = three_way_list([e for e in b if kind(e) not in singles], [e for e in o if kind(e) not in singles],
                           [e for e in t if kind(e) not in singles], label_key, win)
    out = list(plain)
    for s in sorted({kind(e) for e in b + o + t} & singles):
        gb, go, gt = ([e for e in l if kind(e) == s] for l in (b, o, t))
        g = go if (same(go, gt) or same(gt, gb)) else gt if same(go, gb) else (gt if win == 'theirs' else go)
        out += g
    order = {}
    for i, e in enumerate(o + t):
        order.setdefault(label_key(e), i)
    out.sort(key=lambda e: order.get(label_key(e), 1 << 30))
    return out


def reaction_key(e):
    """(emoji, who): `by` absent = the owner, a bare name = that name. An entry with no emoji keys on itself ('#'); merge_reactions
    adds its occurrence number, so it is kept as written, duplicates included."""
    if not isinstance(e, dict) or not isinstance(e.get('emoji'), str) or not e['emoji'].strip():
        return ('#', repr(e))
    by = e.get('by')
    who = by.get('name') if isinstance(by, dict) else by
    return ('e', e['emoji'], None if who is None else str(who))


def merge_reactions(b, o, t, win):
    """A comment's `reactions`, 3-way: union by (emoji, by), a removal on one side held. None when a side is not a list
    (the guide: only a list reads), so the caller falls back to the later side. One entry changed on both sides: `win`'s.
    An entry with no non-empty emoji (kept untouched, the guide) keys on itself plus its occurrence number in its list, so
    identical copies stay apart: none collapses into another."""
    if not all(isinstance(x, list) for x in (b, o, t)):
        return None
    def tagged(l):
        seen, out = {}, []
        for e in l:
            k = reaction_key(e)
            if k[0] == '#':
                seen[k] = seen.get(k, 0) + 1
                k = k + (seen[k],)
            out.append((k, e))
        return out
    return [e for _, e in three_way_list(tagged(b), tagged(o), tagged(t), lambda p: p[0], win)]


def merge_config(b, o, t, win):
    b, o, t = (x if isinstance(x, dict) else {} for x in (b, o, t))
    out = {}
    for k in list(o) + [k for k in t if k not in o]:
        vb, vo, vt = b.get(k), o.get(k), t.get(k)
        if same(vo, vt) or same(vt, vb):
            v = vo
        elif same(vo, vb):
            v = vt
        elif k == 'labels':
            def merge_kind(kb, ko, kt):
                kb, ko, kt = kb or {}, ko or {}, kt or {}
                m = dict(kt if win == 'theirs' else ko)
                if 'values' in ko or 'values' in kt:
                    m['values'] = three_way_list(kb.get('values') or [], ko.get('values') or [], kt.get('values') or [],
                                                 lambda x: str(x.get('text', '')).lower() if isinstance(x, dict) else str(x).lower(), win)
                return m
            v = three_way_list(vb or [], vo or [], vt or [],
                               lambda x: str(x.get('type', '')).lower() if isinstance(x, dict) else str(x).lower(), win, merge_kind)
        else:
            v = vt if win == 'theirs' else vo
        if k in o or k in t:
            if not (v is None and (k not in o or k not in t)):
                out[k] = v
    return out


def fence(text):
    n = max([3] + [len(m) + 1 for m in re.findall(r'`{3,}', text)])
    return '`' * n + 'markdown\n' + text.rstrip('\n') + '\n' + '`' * n


def merge_doc(base, ours, theirs, kind, singles, base_refusal=None):
    """-> (text, losses, win). losses: [{'line', 'label'?, 'text'?}]. Ours and theirs are read through frontmatter.py: one outside
    the written form raises RefusedSide (named ours or theirs), and nothing of it is read. A base outside it (base_refusal, or found
    here) merges as no base at all: ours kept, the other side's whole file kept as a loss, the refusal named in its line.
    Key lines are kept as written; a key
    the merge composes (labels, reactions, config) is written by frontmatter.py's emit_key. Every frontmatter line takes ours' line
    end (LF or CRLF); the body is kept or merged as written."""
    if ours == theirs:
        return ours, [], 'ours'
    do, dt = Doc(ours, 'ours'), Doc(theirs, 'theirs')
    nl = do.nl
    db = None
    if base and base_refusal is None:
        try:
            db = Doc(base, 'base')
        except RefusedSide as r:   # owner ruling: an old version outside the written form is merged as if there were none
            base_refusal = r
    if not base or base_refusal is not None:
        # no old version to merge against: ours kept whole, the other side's whole file (keys and body) kept beside it, said why
        what = {'card': 'This card', 'comment': 'A comment', 'attachment': 'An attachment', 'relation': 'A relation'}.get(kind, 'This file')
        why = lambda where: ('The old version could not be read (%s), so the two edits merged as if there were none: ours kept, '
                             'the other side\'s whole file %s.' % (base_refusal, where) if base_refusal is not None else
                             '%s was added on both sides under one id: ours kept, the other side\'s whole file %s.' % (what, where))
        if kind in ('lane', 'board'):   # no thread: the other side's file inline, under this merge's own heading
            body = do.body.rstrip('\r\n') + (nl + nl + '## Merged from the earlier edit (%s)' + nl + nl) % stamp_desc(dt) + \
                why('is below') + nl + nl + fence(theirs) + nl
            return render(do.entries, nl, body, nl), [{'line': why('is under its merged-from heading')}], 'ours'
        return ours, [{'line': why('is below'), 'label': 'The other side\'s whole file', 'text': theirs}], 'ours'
    win = later(do, dt)
    losses, out, inline = [], [], []   # inline: what a lane or board (no thread) keeps under its merged-from heading
    keys = [k for k, _ in do.entries] + [k for k, _ in dt.entries if do.lines(k) is None]
    for k in keys:
        lb, lo, lt = db.lines(k), do.lines(k), dt.lines(k)
        vb, vo, vt = db.get(k), do.get(k), dt.get(k)
        rb, ro, rt = ('\n'.join(x) if x else None for x in (lb, lo, lt))
        v = Ellipsis   # a value the merge composes, written below
        if ro == rt or rt == rb:
            pick = lo
        elif ro == rb:
            pick = lt
        elif k in OURS_KEYS:
            pick = lo
        elif k == 'labels' and lo and lt:
            v = no_empty(merge_labels(vb if lb else [], vo, vt, win, singles))
        elif k == 'reactions' and kind == 'comment':
            # a reaction never restamps `modified`, so no side is later: a 3-way union, a removal on one side held
            v = merge_reactions(*[y if x else [] for y, x in ((vb, lb), (vo, lo), (vt, lt))], win)
            if v is None:
                v, pick = Ellipsis, lt if win == 'theirs' else lo
            else:
                v = no_empty(v)
        elif k == 'config' and kind == 'board' and lo and lt:
            v = no_empty(merge_config(vb if lb else {}, vo, vt, win))
        else:
            pick = lt if win == 'theirs' else lo
            if k == 'title' and lo and lt:
                lost, kept = (vo, vt) if win == 'theirs' else (vt, vo)
                if kind in ('lane', 'board'):  # no thread: inline, with the earlier body (ruling A)
                    inline.append('Earlier title: "%s"' % lost)
                else:
                    losses.append({'line': 'Title: kept "%s"; the other side\'s was "%s".' % (kept, lost)})
            elif k == 'ask' and kind == 'comment':
                # a question is one unit: the later key stays whole, the earlier one goes in the merge comment
                lost = lo if win == 'theirs' else lt
                if lost and '\n'.join(lost) != '\n'.join(pick or []):
                    kept_e, lost_e = (dt, do) if win == 'theirs' else (do, dt)
                    # no winning key: the earlier side changed the question and the later one removed it, so nothing was "kept"
                    line = 'The comment: kept the later ask (%s); the earlier (%s) is below.' if pick else \
                           'The comment: the later edit (%s) removed the ask; the earlier ask (%s) is below.'
                    losses.append({'line': line % (stamp_desc(kept_e), stamp_desc(lost_e)),
                                   'label': 'The earlier ask', 'text': '\n'.join(lost)})
            elif k in ('rel', 'to') and kind == 'relation' and lo and lt:
                # what a relation states: the earlier value goes in the merge comment, as a title does
                lost, kept = (vo, vt) if win == 'theirs' else (vt, vo)
                losses.append({'line': '%s: kept "%s"; the other side\'s was "%s".' % (k, kept, lost)})
        if v is not Ellipsis:
            pick = composed(k, v, ((lo, vo), (lt, vt)))
            if pick is False:   # the union cannot be written in the written form: the later side's lines, the earlier side's kept
                pick, lost = (lt, lo) if win == 'theirs' else (lo, lt)
                kept_e, lost_e = (dt, do) if win == 'theirs' else (do, dt)
                if not lost:
                    pass   # the earlier side had no such key: nothing of it to keep
                elif kind in ('lane', 'board'):
                    inline.append('Earlier `%s` (it could not be merged into the later one):%s%s' % (k, nl + nl, fence('\n'.join(lost))))
                else:
                    losses.append({'line': '`%s`: both sides changed it and the two cannot be written together; kept the later (%s), '
                                           'the earlier (%s) is below.' % (k, stamp_desc(kept_e), stamp_desc(lost_e)),
                                   'label': 'The earlier `%s`' % k, 'text': '\n'.join(lost)})
        if pick:
            out.append((k, pick))
    bb, bo, bt = db.body, do.body, dt.body
    end = do.end
    heading = nl + nl + '## Merged from the earlier edit (%s)' + nl + nl
    if kind in ('lane', 'board') and not (bo == bt or bt == bb or bo == bb):
        # No thread to hold a loser: git's clean 3-way merge, else both inline, the earlier under a heading.
        body, conflicts = merge_text(bb, bo, bt)
        lost_e, lost_b = (do, bo) if win == 'theirs' else (dt, bt)
        if conflicts or inline:
            if conflicts:
                body = bt if win == 'theirs' else bo
            extra = list(inline)
            if conflicts:
                extra.append(lost_b.strip('\r\n'))
            body = body.rstrip('\r\n') + heading % stamp_desc(lost_e) + (nl + nl).join(extra) + nl
            inline = []   # written in this call's own section
    elif bo == bt or bt == bb:
        body = bo
    elif bo == bb:
        body, end = bt, dt.end
    else:
        body = bt if win == 'theirs' else bo
        end = dt.end if win == 'theirs' else end
        lost_e, lost_b = (do, bo) if win == 'theirs' else (dt, bt)
        kept_e = dt if win == 'theirs' else do
        noun = kind if kind in ('comment', 'relation') else 'body'
        losses.append({'line': 'The %s: kept the later edit (%s); the earlier (%s) is below.' % (
            noun, stamp_desc(kept_e), stamp_desc(lost_e)),
            'label': 'The earlier %s' % noun, 'text': lost_b})
    if inline:   # not yet written by this call: a section of its own, whatever headings earlier merges left in the body
        lost_e = do if win == 'theirs' else dt
        body = body.rstrip('\r\n') + heading % stamp_desc(lost_e) + (nl + nl).join(inline) + nl
    text = render(out, nl if end else '', body, nl)
    refusal, _ = FM.gate(text.encode('utf-8', 'surrogateescape'))
    if refusal:   # never written: the driver keeps ours, the pass leaves the path and names it
        raise Unwritable('the merged file would be outside the written form, line %d: %s' % (refusal[1], refusal[0]))
    return text, losses, win


def composed(key, v, sides):
    """The lines of a key the merge composes: None for an empty value; one side's lines when that side already says v (its bytes
    kept as written); else frontmatter.py's emit_key. False when those lines would be outside the written form (a mapping key
    emit_key must quote, which the gate refuses): the caller keeps one side's lines and the other's as a loss."""
    if not v:
        return None
    held = [ls for ls, y in sides if ls and same(y, v)]
    if held:
        return held[0]
    lines = FM.emit_key(key, v)
    return False if gate(('---\n' + '\n'.join(lines) + '\n---\n').encode('utf-8', 'surrogateescape'))[0] else lines


def merge_text(b, o, t):
    """git merge-file semantics on three texts -> (merged, conflict count)."""
    d = tempfile.mkdtemp()
    try:
        paths = []
        for n, x in (('o', o), ('b', b), ('t', t)):
            paths.append(os.path.join(d, n))
            with open(paths[-1], 'w', encoding='utf-8') as f:
                f.write(x)
        r = subprocess.run(['git', 'merge-file', '-p', '-q'] + paths, capture_output=True)
        return r.stdout.decode('utf-8', 'replace'), (r.returncode if r.returncode >= 0 else 1)
    finally:
        shutil.rmtree(d, ignore_errors=True)


def board_singles(repo, board):
    """The board's single-valued label kinds: priority, plus each `config.labels` kind marked `single: true`. A board file that
    cannot be read or is outside the written form gives priority alone (its custom single kinds then merge as label sets)."""
    s = set(SINGLE_KINDS)
    try:
        with open(os.path.join(repo, board, 'index.md'), 'rb') as f:
            d = doc_or_none(f.read())
    except OSError:
        d = None
    cfg = d.get('config') if d else None
    kinds = cfg.get('labels') if isinstance(cfg, dict) else None
    for k in kinds if isinstance(kinds, list) else []:
        if isinstance(k, dict) and k.get('single') is True and k.get('type'):
            s.add(str(k['type']).lower())
    return s


def version_of(data):
    head = (data or b'')[:400].decode('utf-8', 'replace').split('\n')[:3]
    for l in head:
        m = re.search(r'(?:lanework-[a-z-]+|Part of the Lanework agent guide) v(\d+)', l)   # the second: .agentguide/ headers
        if m:
            return int(m.group(1))
    return -1


def merge_bytes(repo, c, b, o, t):
    """-> (bytes, losses, extras {repo path: bytes}, win). b/o/t are bytes or None."""
    if o == t:
        return o, [], {}, 'ours'
    if o == b:
        return t, [], {}, 'theirs'
    if t == b:
        return o, [], {}, 'ours'
    if c['cls'] == 'versioned':
        return (t, [], {}, 'theirs') if version_of(t) > version_of(o) else (o, [], {}, 'ours')
    if c['cls'] == 'log':
        lines = []
        for x in (o or b'', t or b''):
            for l in x.decode('utf-8', 'replace').split('\n'):
                if l and l not in lines:
                    lines.append(l)
        head = [l for l in lines if l.startswith('#')]
        rest = sorted([l for l in lines if not l.startswith('#')], key=lambda l: l.split(' ', 1)[0])
        return ('\n'.join(head + rest) + '\n').encode(), [], {}, 'ours'
    kind = {'board': 'board', 'lane': 'lane'}.get(c['cls']) or doc_kind(c['within'])
    if kind and o is not None and t is not None:
        if o.startswith(BOM_BYTES):   # a merge would rewrite our marked file: refused, so git keeps the conflict (ours byte for byte)
            raise MarkedOurs('our side starts with a UTF-8 byte-order mark, which the validator fails: left as a conflict, '
                             'ours kept as it is; save our copy as UTF-8 without the mark and commit it, then merge again')
        # each side through the gate (frontmatter.py): one outside the written form raises RefusedSide, and nothing of it is read
        so, st = read_text(o, 'ours'), read_text(t, 'theirs')
        try:
            sb, base_refusal = (read_text(b, 'base') if b else ''), None
        except RefusedSide as r:   # owner ruling: an old version outside the written form (not UTF-8 included) is merged as none
            sb, base_refusal = '', r
        text, losses, win = merge_doc(sb, so, st, kind, board_singles(repo, c['board']), base_refusal)
        if kind == 'attachment':
            for l in losses:
                l['line'] = 'Attachment %s: %s' % (c['within'][-2][:8], l['line'])
        if kind in ('comment', 'relation'):
            noun, short = kind, c['within'][-2][:8]
            for l in losses:
                l['line'] = '%s %s: %s' % (noun.capitalize(), short, l['line'].replace('The %s: ' % noun, ''))
                if 'label' in l:
                    l['label'] = '%s, %s %s' % (l['label'], noun, short)
        return text.encode('utf-8'), losses, {}, win
    w = c['within'] or []
    if w and w[-1].startswith('blob') and 'attachments' in w and o is not None and t is not None:
        name = w[-1]
        ext = name[4:]  # '.png' or ''
        extra = '/'.join(w[:-1] + ['blob.theirs' + ext])
        full = '/'.join([c['board']] + c['rel'][:-1] + ['blob.theirs' + ext])
        return o, [{'line': 'Attachment %s: kept ours; the other side\'s file is `%s`.' % (w[-2][:8], extra)}], {full: t}, 'ours'
    if w and w[-1].startswith('thumb.'):
        return o, [], {}, 'ours'
    if o is None or t is None:
        return (o if o is not None else t), [], {}, 'ours'
    name = c['rel'][-1]
    stem, dot, ext = name.rpartition('.') if '.' in name.lstrip('.') else (name, '', '')
    beside = '/'.join([c['board']] + c['rel'][:-1] + [stem + '.theirs' + dot + ext])
    return o, [{'line': 'File `%s`: changed on both sides; ours kept, the other side\'s beside it as `%s`.' % (
        '/'.join(c['rel']), beside.split('/')[-1])}], {beside: t}, 'ours'


# ---------------------------------------------------------------- merge comments

_YAML_NUM = re.compile(r'[-+]?(0[xob][0-9a-f_]+|[0-9._]+(e[-+]?[0-9]+)?|\.?(inf|nan))', re.I)


def _bare_ok(v):
    """Bare only when it reads back as the same string: [A-Za-z0-9._-]+ with a letter, not null/bool words, not number-shaped
    (the same rule as lanework/scripts/lib.sh yaml_scalar)."""
    return bool(re.fullmatch(r'[A-Za-z0-9._-]+', v) and re.search(r'[A-Za-z]', v)
                and v.lower() not in ('null', 'true', 'false', 'yes', 'no', 'on', 'off') and not _YAML_NUM.fullmatch(v))


def signer(model):
    """The merge comment's `by`. `model` is quoted by the rule of lib.sh yaml_scalar and heal-descriptors.py scalar().
    A control character cannot be carried by any quoting: the model is dropped with a note (the driver never aborts a merge)."""
    model = model or os.environ.get('LANEWORK_MERGE_MODEL')
    if model and re.search(r'[\x00-\x1f\x7f-\x9f]', model):
        sys.stderr.write('lanework-merge: control character in the model; signing without one\n')
        model = None
    if model:
        q = model if _bare_ok(model) else '"' + model.replace('\\', '\\\\').replace('"', '\\"') + '"'
        return '{name: claude, kind: agent, model: %s, session: "merge"}' % q
    return '{name: merge, kind: agent, session: "merge"}'


def merge_comment(text):
    """The Doc of a merge comment this pass wrote (signed with session "merge", its body opening with HEADER), else None."""
    d = doc_or_none(text)
    by = (d.get('created') or {}).get('by') if d and isinstance(d.get('created'), dict) else None
    return d if isinstance(by, dict) and by.get('session') == 'merge' and d.body.startswith(HEADER) else None


def is_merge_comment(text):
    return merge_comment(text) is not None


def render_losses(losses):
    lines = ['- ' + l['line'] for l in losses]
    blocks = []
    for l in losses:
        if 'text' in l:
            blocks += ['', '%s:' % l['label'], '', fence(l['text'])]
    return lines, blocks


def in_head(repo, path):
    return git_ok(repo, 'cat-file', '-e', 'HEAD:' + path)


def write_atomic(repo, path, data):
    full = os.path.join(repo, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=state_dir(repo))
    with os.fdopen(fd, 'wb') as f:
        f.write(data)
    os.replace(tmp, full)


def post_losses(repo, card_path, losses, model):
    """Add losses to this operation's merge comment on the card (one per card). -> its path."""
    cdir = os.path.join(repo, card_path, 'comments')
    if os.path.isdir(cdir):
        for cid in sorted(os.listdir(cdir)):
            p = '%s/comments/%s/index.md' % (card_path, cid)
            fp = os.path.join(repo, p)
            if is_uuid(cid) and os.path.isfile(fp) and not in_head(repo, p) and not in_way(repo, p):  # never through a symlink
                text = open(fp, encoding='utf-8', errors='replace').read()
                d = merge_comment(text)
                if d:
                    head, body = text[:len(text) - len(d.body)], d.body.rstrip('\n').split('\n')
                    k = 2
                    while k < len(body) and body[k].startswith('- '):
                        k += 1
                    new, blocks = render_losses(losses)
                    body = body[:k] + new + body[k:] + blocks
                    write_atomic(repo, p, (head + '\n'.join(body) + '\n').encode())
                    return p
    cid = str(uuidlib.uuid4())
    at, by = now_utc(), signer(model)
    lines, blocks = render_losses(losses)
    text = '\n'.join(['---', 'schema: 1', 'kind: comment', 'created:  {at: %s, by: %s}' % (at, by),
                      'modified: {at: %s, by: %s}' % (at, by), '---', HEADER, ''] + lines + blocks) + '\n'
    stage = tempfile.mkdtemp(dir=state_dir(repo))
    with open(os.path.join(stage, 'index.md'), 'w', encoding='utf-8') as f:
        f.write(text)
    os.makedirs(cdir, exist_ok=True)
    os.rename(stage, os.path.join(cdir, cid))
    return '%s/comments/%s/index.md' % (card_path, cid)


# ---------------------------------------------------------------- driver

def created_of(data):
    """A document's `created` as the validator reads it, or None: no such key, or a file outside the written form."""
    d = doc_or_none(data)
    return d.get('created') if d else None


def foreign(b, o, t):
    """True when the three sides are not one document: `created` is written once and never changes."""
    cb = created_of(b)
    return cb is not None and any(created_of(x) not in (None, cb) for x in (o, t))


def cmd_driver(argv):
    quiet = '--quiet' in argv
    argv = [a for a in argv if a != '--quiet']
    if len(argv) < 4:
        sys.stderr.write(__doc__)
        return 2
    fb, fo, ft, path = argv[:4]
    repo = os.getcwd()
    rd = lambda f: open(f, 'rb').read()
    b, o, t = rd(fb), rd(fo), rd(ft)
    c = classify(path)
    try:
        if c is None:
            return 1
        if b and foreign(b, o, t):
            # git paired two different cards by similarity (a delete and an add): never merge those.
            sys.stderr.write('lanework-merge: %s: paired with another card by rename detection; left for the pass\n' % path)
            return 1
        data, losses, extras, win = merge_bytes(repo, c, b or None, o, t)
        with open(fo, 'wb') as f:
            f.write(data)
        if quiet:
            return 0
        card_path = '/'.join([c['board']] + list(c['loc'])) if c['loc'] else None
        here = card_path and os.path.isfile(os.path.join(repo, card_path, 'index.md'))
        if c['cls'] == 'card' and is_trash(c['loc']) and c['within'] == ['index.md'] and \
                ((here and win == 'theirs') or (not here and win == 'ours')):
            sys.stderr.write('lanework-merge: %s: trash against a later edit; stopped for merge-board.sh\n' % path)
            return 1
        if losses or extras:
            # Stop on loss: the file is merged with no markers, and the pass keeps the losing side.
            # Nothing is written in place: git may move the card or finish without it.
            sys.stderr.write('lanework-merge: %s: merged, but one side\'s text needs keeping; '
                             'stopped for merge-board.sh\n' % path)
            return 1
        return 0
    except RefusedSide as e:  # outside the written form: not read, ours kept byte for byte, the conflict stays and is named
        sys.stderr.write('lanework-merge: %s: %s; left as a conflict, ours kept\n' % (path, e))
        with open(fo, 'wb') as f:
            f.write(o)
        return 1
    except Exception as e:  # never leave a half merge: ours, flagged as a conflict for the pass
        sys.stderr.write('lanework-merge: %s: %s\n' % (path, e))
        with open(fo, 'wb') as f:
            f.write(o)
        return 1


# ---------------------------------------------------------------- the pass

class Trees:
    def __init__(self, repo):
        self.repo, self.cache = repo, {}

    def files(self, r, board):
        if r is None:
            return {}
        k = (r, board)
        if k not in self.cache:
            out = git(self.repo, 'ls-tree', '-r', '-z', '--full-tree', r, '--', board)
            d = {}
            for rec in out.split(b'\0'):
                if rec:
                    meta, p = rec.split(b'\t', 1)
                    mode, _, objsha = meta.decode().split()
                    d[p.decode()] = (mode, objsha)
            self.cache[k] = d
        return self.cache[k]

    def card(self, r, board, card):
        """-> (loc tuple or None, {within: (mode, sha)})"""
        locs = {}
        for p, v in self.files(r, board).items():
            c = classify(p)
            if c and c['cls'] == 'card' and c['card'] == card:
                locs.setdefault(c['loc'], {})['/'.join(c['within'])] = v
        if not locs:
            return None, {}
        loc = sorted(locs, key=lambda l: ('index.md' not in locs[l], len(l)))[0]
        return loc, locs[loc]

    def blob(self, objsha):
        return git(self.repo, 'cat-file', 'blob', objsha) if objsha else None


def op_state(repo):
    gd = git(repo, 'rev-parse', '--git-dir').decode().strip()
    gd = gd if os.path.isabs(gd) else os.path.join(repo, gd)
    for name, how in (('MERGE_HEAD', 'merge'), ('REBASE_HEAD', 'rebase'), ('CHERRY_PICK_HEAD', 'cherry-pick')):
        if os.path.exists(os.path.join(gd, name)):
            theirs = rev(repo, name)
            if how == 'merge':
                r = subprocess.run(['git', '-C', repo, 'merge-base', 'HEAD', theirs], capture_output=True)
                base = r.stdout.decode().strip() or None
            else:
                base = rev(repo, theirs + '^')
            return how, base, theirs
    return None, None, None


def unmerged(repo):
    out = {}
    for rec in git(repo, 'ls-files', '-u', '-z').split(b'\0'):
        if rec:
            meta, p = rec.split(b'\t', 1)
            mode, objsha, stage = meta.decode().split()
            out.setdefault(p.decode(), {})[int(stage)] = (mode, objsha)
    return out


def title_of(text):
    """A document's title for a report, or 'untitled': none, or a file outside the written form (never read past the gate)."""
    d = doc_or_none(text)
    return str(d.get('title')) if d and d.lines('title') is not None else 'untitled'


def kind_of(data):
    """A document's `kind`, or None: none, or a file outside the written form."""
    d = doc_or_none(data)
    return d.get('kind') if d else None


def lane_title(repo, board, lane):
    if lane == '.trash':
        return 'the trash'
    try:
        return title_of(open(os.path.join(repo, board, lane, 'index.md'), encoding='utf-8').read())
    except OSError:
        return lane[:8]


def remove_paths(repo, paths):
    for p in paths:
        git(repo, 'rm', '-q', '--cached', '-f', '--ignore-unmatch', '--', p)
        fp = os.path.join(repo, p)
        if os.path.isfile(fp):
            os.remove(fp)


def prune(repo, d):
    """Remove empty dirs bottom-up under repo/d (a card folder left behind)."""
    full = os.path.join(repo, d)
    if not os.path.isdir(full):
        return
    for root, dirs, files in os.walk(full, topdown=False):
        if not os.listdir(root):
            os.rmdir(root)


def lane_gone(repo, board, loc):
    """A card location in a lane with no index.md (the lane deleted or trashed on the winning side)."""
    return bool(loc) and len(loc) == 2 and not is_trash(loc) and not os.path.isfile(os.path.join(repo, board, loc[0], 'index.md'))


def trashed_lane(repo, board, loc):
    """The card's place in its lane's trashed copy, or None."""
    return ('.trash', loc[0], loc[1]) if os.path.isfile(os.path.join(repo, board, '.trash', loc[0], 'index.md')) else None


LANE_GONE = 'Its lane was deleted on the other side, so the card is in the trash.'
LANE_GONE_SOLO = 'Its lane was deleted, so the card is in the trash.'  # placed with no operation in progress: no other side


def gone_home(repo, board, card, loc, others=()):
    """Where a card whose lane is gone goes: the lane's trashed copy, else the first other location whose lane is live
    or that is in the trash, else .trash/<card>. Never a lane folder with no index.md: the app skips it."""
    return trashed_lane(repo, board, loc) or next((l for l in others if l and l != loc and not lane_gone(repo, board, l)),
                                                  ('.trash', card))


def restamp(data, model):
    """index.md with `modified` set to now, signed by the pass: a trash arrival the pass made (the guide's stamp rule). Through
    frontmatter.py's splice: the `modified` lines replaced (or the line added above `created`), every other byte kept, the file's
    line end on the new line. A file outside the written form (a byte-order mark, not UTF-8 included) raises RefusedSide."""
    line = ['modified: {at: %s, by: %s}' % (now_utc(), signer(model))]
    try:
        return FM.splice(data, {'modified': line})
    except FM.Refused as r:
        raise RefusedSide('index.md', r.rule, r.line)


def tracked(repo, p):
    """git's index paths at or under repo path p (literal: a board name may hold glob characters)."""
    return set(git(repo, 'ls-files', '-z', '--', ':(literal)' + p).decode().split('\0')) - {''}


def history(repo):
    """Where the pass looks back: the operation's other side, then HEAD."""
    return [r for r in (op_state(repo)[2], 'HEAD') if r]


def lane_deleted(repo, board, lane, hist):
    """The commit that deleted <board>/<lane>/index.md, when that file is neither on disk nor in git's index and the latest
    commit that adds or deletes it is a delete; else None. A folder that never had an index.md, a lane re-created after a
    delete, or a lane being deleted by hand and not committed, has none."""
    p = '%s/%s/index.md' % (board, lane)
    if os.path.isfile(os.path.join(repo, p)) or tracked(repo, p):
        return None
    out = git(repo, 'log', '-1', '--format=%H', '--name-status', '--no-renames', '--diff-filter=AD', *hist, '--', ':(literal)' + p,
              check=False).decode().split()
    return out[0] if len(out) >= 2 and out[1] == 'D' else None


def earlier_place(repo, board, card, loc, hist):
    """The card's location in the parent of the commit that added its index.md at loc, searched from each of hist in turn.
    None for a card new there."""
    p = ':(literal)%s/index.md' % '/'.join([board] + list(loc))
    for r in hist:
        c = git(repo, 'log', '-1', '--format=%H', '--no-renames', '--diff-filter=A', r, '--', p, check=False).decode().strip()
        if c:
            parent = rev(repo, c + '^')
            return Trees(repo).card(parent, board, card)[0] if parent else None
    return None


def keep_beside(repo, p, data, title, notes):
    """Before the pass writes `data` at p in a trash arrival: a file already there that git does not track and that is not this
    document (its `created` differs, or it has none) is renamed beside it, <name>.local.<ext>, and named in the report. The same
    bytes, or the same `created` (an interrupted run's leftover), are overwritten as before."""
    fp = os.path.join(repo, p)
    if not os.path.isfile(fp) or tracked(repo, p):
        return
    cur = open(fp, 'rb').read()
    if cur == data or (created_of(cur) is not None and created_of(cur) == created_of(data)):
        return
    d, name = os.path.split(p)
    stem, dot, ext = name.rpartition('.') if '.' in name.lstrip('.') else (name, '', '')
    n, q = 1, stem + '.local' + dot + ext
    while os.path.exists(os.path.join(repo, d, q)):
        n += 1
        q = '%s.local%d%s%s' % (stem, n, dot, ext)
    os.rename(fp, os.path.join(repo, d, q))
    notes['kept'].append('"%s" `%s` as `%s`' % (title, '/'.join(classify(p)['within'] or [name]), q))


def blocked(notes, title, within, why=None, key='blocked'):
    """A card file not written: 'blocked', left in a deleted lane's folder, a different file already at its new place; or under
    `key`, the report sentence of that case. within None: the whole card."""
    b = '"%s"%s%s' % (title, ' `%s`' % within if within else '', ' (%s)' % why if why else '')
    if b not in notes[key]:
        notes[key].append(b)


def in_way(repo, p):
    """The first path of repo path p below its board folder that is in the way, repo-relative, else None: a folder that is no
    real folder (a plain file, or a symlink live or dead: never written through), or p itself a symlink. The board folder and
    above: never looked at (a symlinked parent works). A plain file at p itself: the guards on p (keep_beside, lexists)."""
    segs = p.split('/')
    b = next((i for i, s in enumerate(segs[:-1]) if s.endswith('.lanework')), -1)
    for i in range(b + 2, len(segs) + 1):
        d = '/'.join(segs[:i])
        f = os.path.join(repo, d)
        if os.path.islink(f) or (i < len(segs) and os.path.lexists(f) and not os.path.isdir(f)):
            return d
        if not os.path.lexists(f):
            return None
    return None


def why_way(repo, card_dir, f, what='a folder', p=None):
    """The report's reason for a write to p under card_dir that f (in_way's) blocks, f named board-relative."""
    c = classify(f + '/-')
    kind = 'a symlink' if os.path.islink(os.path.join(repo, f)) else 'a plain file'
    where = 'a card file' if f == p else what if f.startswith(card_dir + '/') else 'its card folder'
    return '%s `%s` stands where %s goes' % (kind, '/'.join(c['rel'][:-1]) if c else f, where)


def place_gone(repo, board, card, loc, others, model, notes, fresh=True, fill=None, lines=(), note=True, gone_line=LANE_GONE,
               title=None, index_data=None):
    """Move a card folder out of a lane git deleted, to gone_home: tracked files by `git mv`, untracked ones carried along, never
    over a file already there (keep_beside first, in a trash arrival): the same bytes there → the source dropped, the copy staged;
    different, or a plain file where a folder goes → both kept, named. Then fill(new folder, arrival) writes what the caller adds.
    A trash arrival (`fresh`, into .trash/): index.md restamped by the merge signer, gone_line after `lines` in the merge comment.
    A plain file at the new folder, or where that merge comment goes → nothing moved, named. So too an arrival whose index.md
    (its own, else index_data, what fill writes) is outside the written form: never restamped. The emptied lane folder is pruned.
    note: the "Placed out of a deleted lane" line. -> (new location or None, title)"""
    to = gone_home(repo, board, card, loc, others)
    src, dst = '/'.join([board] + list(loc)), '/'.join([board] + list(to))
    arrival = fresh and is_trash(to)
    if title is None:
        title = 'untitled'
        if os.path.isfile(os.path.join(repo, src, 'index.md')):
            title = title_of(open(os.path.join(repo, src, 'index.md'), encoding='utf-8', errors='replace').read())
    heads = [dst + '/index.md'] + ([dst + '/comments/-/index.md'] if lines or arrival else [])
    for q in heads + [dst + os.path.join(r, f)[len(os.path.join(repo, src)):] for r, _, fs in os.walk(os.path.join(repo, src)) for f in fs]:
        way = in_way(repo, q)
        if way and (q in heads or way == q):  # the card stays whole where it is; a symlink at one of its files too
            blocked(notes, title, None, 'the whole card: ' + why_way(repo, dst, way, 'its merge comment', q))
            return None, title
    if arrival:   # the index.md the arrival restamps, outside the written form: the card stays whole where it is, named
        own = os.path.join(repo, src, 'index.md')
        data = open(own, 'rb').read() if os.path.isfile(own) and not os.path.islink(own) else index_data
        refusal = FM.gate(data)[0] if data is not None else None
        if refusal:
            notes['refused'].append('"%s" `%s/index.md` (%s)' % (title, '/'.join(loc), RefusedSide('to restamp', *refusal)))
            return None, title
    held = tracked(repo, src)
    for root, _, fs in os.walk(os.path.join(repo, src)):
        for f in sorted(fs):
            p = os.path.relpath(os.path.join(root, f), repo)
            q = dst + p[len(src):]
            if arrival:
                keep_beside(repo, q, open(os.path.join(repo, p), 'rb').read(), title, notes)
            if os.path.lexists(os.path.join(repo, q)):
                if os.path.isfile(os.path.join(repo, q)) and open(os.path.join(repo, q), 'rb').read() == open(os.path.join(repo, p), 'rb').read():
                    if p in held:  # the copy there stands in for it: staged, so git keeps the file at its new place
                        git(repo, 'rm', '-q', '--cached', '--', p)
                        git(repo, 'add', '-f', '--', q)
                    os.remove(os.path.join(repo, p))
                else:  # a different file, or no regular file at all (a folder of that name): both kept
                    blocked(notes, title, p[len(src) + 1:])
                continue
            if in_way(repo, q):
                blocked(notes, title, p[len(src) + 1:], why_way(repo, dst, in_way(repo, q), p=q))
                continue
            os.makedirs(os.path.dirname(os.path.join(repo, q)), exist_ok=True)
            if p in held:
                git(repo, 'mv', '-k', '--', p, q)
            else:
                os.rename(os.path.join(repo, p), os.path.join(repo, q))
    added = fill(dst, arrival) if fill else []
    prune(repo, src)
    prune(repo, '/'.join([board, loc[0]]))
    idx = dst + '/index.md'
    if os.path.isfile(os.path.join(repo, idx)):
        if arrival:
            try:
                write_atomic(repo, idx, restamp(open(os.path.join(repo, idx), 'rb').read(), model))
                added.append(idx)
            except RefusedSide as r:   # checked before the move; a file fill left in place: placed, not restamped, named
                notes['refused'].append('"%s" `%s/index.md` (%s, not restamped)' % (title, '/'.join(to), r))
        title = title_of(open(os.path.join(repo, idx), encoding='utf-8', errors='replace').read())
    losses = [{'line': l} for l in lines] + ([{'line': gone_line}] if arrival else [])
    if losses:
        added.append(post_losses(repo, dst, losses, model))
    if added:
        git(repo, 'add', '-f', '--', *added)
    if note:
        notes['lanegone'].append('"%s" to %s: its lane was deleted' % (title, 'the trash' if is_trash(to) else lane_title(repo, board, to[0])))
        if losses:
            notes['comments'].append('"%s" (%s)' % (title, '; '.join(l['line'] for l in losses)))
    return to, title


def merge_named(w, *args):
    """merge_bytes for the card file w; a refused side carries w as its path, for the report."""
    try:
        return merge_bytes(*args)
    except (RefusedSide, Unwritable) as r:
        r.path = w
        raise


def process_card(repo, trees, revs, board, card, model, notes, um):
    base, ours, theirs = revs
    (lb, fb), (lo, fo), (lt, ft) = (trees.card(r, board, card) for r in revs)
    get = lambda f, w: trees.blob(f[w][1]) if w in f else None
    io, it = get(fo, 'index.md'), get(ft, 'index.md')
    text = lambda x: x.decode('utf-8', 'replace')
    win = 'ours'
    if io and it and io != it:   # the later stamp places the card: decided from both index.md files, so both pass the gate
        try:
            win = later(read_doc(io, 'ours'), read_doc(it, 'theirs'))
        except RefusedSide as r:
            r.path = 'index.md'
            raise
    locs = {'ours': lo, 'theirs': lt}
    losses = []
    title = title_of(text(io or it or b''))
    # placement
    if lo is None and lt is None:
        L = None
    elif lo is None or lt is None:
        side = 'ours' if lo else 'theirs'
        present = fo if lo else ft
        if lb is None or present != fb or locs[side] != lb:  # a bare move counts as a change
            L = locs[side]
            if lb is not None:
                losses.append({'line': 'The other side deleted this card for good; the %s card is kept.'
                               % ('edited' if present != fb else 'moved')})
        else:
            L = None
    elif lo == lt:
        L = lo
    elif lo == lb or lt == lb:
        mover = 'theirs' if lo == lb else 'ours'
        other = 'ours' if mover == 'theirs' else 'theirs'
        L = locs[mover]
        other_changed = (fo if other == 'ours' else ft) != fb
        if is_trash(L) and not is_trash(lb) and other_changed:
            L = locs[win]
    else:
        L = locs[win]
    gone = lane_gone(repo, board, L)
    if gone:
        L = gone_home(repo, board, card, L, (lo, lt))
    trash_arrival = gone and is_trash(L) and not any(is_trash(l) for l in (lb, lo, lt))
    old = [l for l in {lb, lo, lt} if l]
    old_dirs = ['/'.join([board] + list(l)) for l in old]
    final_dir = '/'.join([board] + list(L)) if L else None
    # content. A card kept against a whole-card delete: the deleting side reads as "left every file as it was",
    # so the survivor's whole tree comes back, its own removals and additions included. Only a whole-card
    # delete: a file removed inside a card both sides kept follows the 3-way rule.
    co, ct = fo, ft
    if L and lb is not None and (lo is None) != (lt is None):
        co, ct = (fb, ft) if lo is None else (fo, fb)
    files, extras = {}, {}
    if L:
        for w in sorted(set(fb) | set(co) | set(ct)):
            vb, vo, vt = fb.get(w), co.get(w), ct.get(w)
            if vo == vt or vt == vb:
                pick = ('o', vo)
            elif vo == vb:
                pick = ('t', vt)
            else:
                pick = None
            if pick:
                if pick[1]:
                    files[w] = (pick[1][0], trees.blob(pick[1][1]))
                continue
            b, o, t = (trees.blob(v[1]) if v else None for v in (vb, vo, vt))
            if o is None or t is None:  # deleted on one side, changed on the other: keep the change
                files[w] = (vo or vt)[0], (o if o is not None else t)
                continue
            c = classify('/'.join([board] + list(L) + w.split('/')))
            data, ls, ex, _ = merge_named(w, repo, c, b, o, t)
            files[w] = ((vo or vt)[0], data)
            extras.update(ex)
            losses += ls
    # Uncommitted local edits: a tracked path whose work-tree bytes match none of base, ours, theirs, the
    # merge, or git's conflict-marker output. Carried as ours (3-way against theirs), staged, and reported:
    # refusing can't work once git has pulled the file into the conflict, since an abort then reverts it.
    carried = []
    for d in old_dirs:
        for p in sorted(set(git(repo, 'ls-files', '-z', '--', d).decode().split('\0')) - {''}):
            w = p[len(d) + 1:]
            fp = os.path.join(repo, p)
            if not os.path.isfile(fp) or not L:
                continue
            wt = open(fp, 'rb').read()
            vals = [trees.blob(f[w][1]) if w in f else None for f in (fb, fo, ft)]
            ok = {x for x in vals if x is not None} | ({files[w][1]} if w in files else set())
            if p in um:
                ok |= {trees.blob(v[1]) for v in um[p].values()}
                if is_git_conflict_output(wt):
                    continue
            if wt in ok:
                continue
            b, t = vals[0], vals[2]
            c = classify('/'.join([board] + list(L) + w.split('/')))
            data, ls, ex, _ = (wt, [], {}, 'ours') if t is None or t == b else merge_named(w, repo, c, b, wt, t)
            files[w] = ((fo.get(w) or ft.get(w) or fb.get(w) or ('100644',))[0], data)
            extras.update(ex)
            losses += ls
            carried.append(p)
    if trash_arrival and 'index.md' in files:   # before any write: refused, the card's paths stay unmerged, untouched
        try:
            files['index.md'] = (files['index.md'][0], restamp(files['index.md'][1], model))
        except RefusedSide as r:
            r.path, r.side = 'index.md', 'to restamp'
            raise
        losses.append({'line': LANE_GONE})
    # move untracked strays (a draft, an earlier run's merge comment) to the final folder
    tracked = set(git(repo, 'ls-files', '-z', '--', *old_dirs).decode().split('\0')) if old_dirs else set()
    strays = []
    for d in old_dirs:
        full = os.path.join(repo, d)
        for root, _, fs in os.walk(full):
            for f in fs:
                p = os.path.relpath(os.path.join(root, f), repo)
                if p not in tracked:
                    strays.append((d, p))
    if final_dir:  # a plain file where a folder goes: the card left unmerged and untouched, the pass carries on
        for q in [final_dir + '/' + w for w in files] + list(extras) + [final_dir + p[len(d):] for d, p in strays] + \
                ([final_dir + '/comments/-/index.md'] if losses else []):
            if in_way(repo, q):
                blocked(notes, title, None, why_way(repo, final_dir, in_way(repo, q), p=q), 'unmerged')
                return None
    if carried:
        notes['carried'].append('"%s" (%s)' % (title, ', '.join(carried)))
    # write every final file first (in place), then remove what was not rewritten: an interruption leaves at
    # worst a second copy and the unmerged entries, never a lost edit, and a rerun resolves it
    added, written = [], set()
    if final_dir:
        for w in ['index.md'] + sorted(k for k in files if k != 'index.md'):
            if w in files:
                mode, data = files[w]
                p = final_dir + '/' + w
                if trash_arrival:
                    keep_beside(repo, p, data, title, notes)
                write_atomic(repo, p, data)
                if mode == '100755':
                    os.chmod(os.path.join(repo, p), 0o755)
                added.append(p)
        for p, data in extras.items():
            write_atomic(repo, p, data)
            added.append(p)
        written = set(added)
    remove_paths(repo, sorted(tracked - {''} - written))
    if final_dir:
        for d, p in strays:
            dst = final_dir + p[len(d):]
            if p in written:
                continue
            if dst != p and dst in written:
                os.remove(os.path.join(repo, p))  # superseded by the file just written there
                continue
            if dst != p and not os.path.exists(os.path.join(repo, dst)):
                os.makedirs(os.path.dirname(os.path.join(repo, dst)), exist_ok=True)
                os.rename(os.path.join(repo, p), os.path.join(repo, dst))
            if is_merge_artifact(repo, dst):
                added.append(dst)
        if losses:
            added.append(post_losses(repo, final_dir, losses, model))
        git(repo, 'add', '-f', '--', *sorted(set(added)))
    for d in old_dirs:
        if d != final_dir:
            prune(repo, d)
    for l in old:  # a removed lane's folder, empty once its cards are placed
        if lane_gone(repo, board, l):
            prune(repo, '/'.join([board, l[0]]))
    if 'index.md' in files:
        title = title_of(text(files['index.md'][1]))
    where = 'gone' if not L else lane_title(repo, board, L[0]) if not is_trash(L) else 'the trash'
    if gone:
        notes['lanegone'].append('"%s" to %s: its lane was deleted' % (title, where))
    elif lo and lt and lo != lt:
        notes['placed'].append('"%s" to %s' % (title, where))
    if losses:
        notes['comments'].append('"%s" (%s)' % (title, '; '.join(l['line'] for l in losses)))
    return final_dir


def is_merge_artifact(repo, p):
    fp = os.path.join(repo, p)
    if re.search(r'/blob\.theirs(\.[^/]*)?$', p):
        return True
    if re.search(r'/comments/[0-9a-f-]{36}/index\.md$', p) and os.path.isfile(fp):
        try:
            return is_merge_comment(open(fp, encoding='utf-8').read())
        except (OSError, UnicodeDecodeError):
            return False
    return False


CONFLICT = re.compile(rb'(?m)^<<<<<<< [^\n]*\n(?:[^\n]*\n)*?=======\r?\n(?:[^\n]*\n)*?>>>>>>> ')


def is_git_conflict_output(data):
    """git's own conflict output: `<<<<<<< `, `=======` and `>>>>>>> ` marker lines, in that order.
    Anything else (a setext heading's `=======` included) is somebody's edit, and is carried."""
    return bool(CONFLICT.search(data))


def rehome(repo, notes, model):
    """A comment or attachment added on one side of a card the other side moved stays at the old path:
    git sees no conflict. Move every tracked file in a card folder with no index.md into its card.
    Added against a delete, the card has no index.md anywhere: restore the survivor's whole card there."""
    out = git(repo, 'ls-files', '-z').decode().split('\0')
    held = {(c['board'], c['card']) for c in map(classify, unmerged(repo)) if c and c['cls'] == 'card'}
    hist, items, solo = history(repo), {}, op_state(repo)[0] is None
    for p in out:
        c = classify(p) if p else None
        if c and c['cls'] == 'card':
            items.setdefault((c['board'], c['card']), {}).setdefault(c['loc'], []).append(p)
    for (board, card), locs in items.items():
        try:
            rehome_card(repo, board, card, locs, held, notes, model, hist, solo)
        except Exception as e:  # one card's trouble never stops the rest
            notes['skipped'].append('%s (%s)' % (card[:8], str(e).replace(repo + os.sep, '')))  # never an absolute path


def disk_homes(repo, board, card):
    """Card folders for this uuid that hold an index.md on disk (lane/<card>, .trash/<card>, .trash/<lane>/<card>); a symlink
    there, live or dead, counts (rehome_card names it)."""
    root, out = os.path.join(repo, board), set()
    real = lambda f: os.path.isfile(f) or os.path.islink(f)
    for l in os.listdir(root):
        if is_uuid(l) and real(os.path.join(root, l, card, 'index.md')):
            out.add((l, card))
    t = os.path.join(root, '.trash')
    if os.path.isdir(t):
        if real(os.path.join(t, card, 'index.md')):
            out.add(('.trash', card))
        for l in os.listdir(t):
            if is_uuid(l) and real(os.path.join(t, l, card, 'index.md')):
                out.add(('.trash', l, card))
    return out


def card_locs(repo, board, card):
    """{location: [tracked paths]} of one card."""
    locs = {}
    for p in tracked(repo, board):
        c = classify(p)
        if c and c['cls'] == 'card' and c['card'] == card:
            locs.setdefault(c['loc'], []).append(p)
    return locs


def rehome_card(repo, board, card, locs, held, notes, model, hist, solo=False, again=True):
    if (board, card) in held:
        return
    index_homes = {l for l, ps in locs.items() if '/'.join([board] + list(l) + ['index.md']) in ps}
    homes = disk_homes(repo, board, card)
    link = next((p for p in ('/'.join([board] + list(l) + ['index.md']) for l in sorted(homes)) if os.path.islink(os.path.join(repo, p))), None)
    if link:  # a home behind a symlinked index.md: nothing placed, restored or moved, the link named
        real = [p for p in ('/'.join([board] + list(l) + ['index.md']) for l in sorted(index_homes)) if os.path.isfile(os.path.join(repo, p)) and not os.path.islink(os.path.join(repo, p))]
        title = title_of(open(os.path.join(repo, real[0]), encoding='utf-8', errors='replace').read()) if real else card[:8]
        blocked(notes, title, None, why_way(repo, '', link, p=link), 'skipped' if index_homes else 'unrestored')
        return
    live = os.path.isfile(os.path.join(repo, board, 'index.md'))  # a board deleted whole: nothing is placed in it
    gone = [l for l in index_homes if live and len(l) == 2 and not is_trash(l) and lane_deleted(repo, board, l[0], hist)]
    if gone and len(index_homes) == 1:
        # git finished with the card in a lane it deleted (added there, or moved in): placed as a conflicted card would be
        if homes != index_homes:
            title = title_of(open(os.path.join(repo, board, *gone[0], 'index.md'), encoding='utf-8', errors='replace').read())
            notes['skipped'].append('"%s" (still hidden in a deleted lane: it has an index.md in both %s, so it was left where it is)'
                                    % (title, ' and '.join('`%s`' % '/'.join(l) for l in sorted(homes | index_homes))))
            return
        earlier = earlier_place(repo, board, card, gone[0], hist)
        to, _ = place_gone(repo, board, card, gone[0], [earlier], model, notes, fresh=not is_trash(earlier),
                           gone_line=LANE_GONE_SOLO if solo else LANE_GONE)
        if again and to:  # its orphans, if any, follow it to the new home
            rehome_card(repo, board, card, card_locs(repo, board, card), held, notes, model, hist, solo, False)
        return
    orphans = [l for l in locs if l not in index_homes]
    if not orphans:
        return
    if not homes and not index_homes:
        if len(orphans) == 1:
            restore_deleted(repo, board, card, orphans[0], locs[orphans[0]], notes, model)
        else:
            notes['unrestored'].append('%s (no index.md anywhere, and its files sit in %d folders)' % (card[:8], len(orphans)))
        return
    if homes != index_homes or len(homes) != 1:
        notes['skipped'].append('%s (git and the disk disagree on where the card is: commit the move first)' % card[:8])
        return
    home = '/'.join([board] + list(next(iter(homes))))
    moved, title = [], title_of(open(os.path.join(repo, home, 'index.md'), encoding='utf-8', errors='replace').read())
    for l in orphans:
        src = '/'.join([board] + list(l))
        for p in locs[l]:
            dst = home + p[len(src):]
            if os.path.lexists(os.path.join(repo, dst)) and os.path.exists(os.path.join(repo, p)) and lane_gone(repo, board, l) and not (
                    os.path.isfile(os.path.join(repo, dst)) and open(os.path.join(repo, dst), 'rb').read() == open(os.path.join(repo, p), 'rb').read()):
                blocked(notes, title, p[len(src) + 1:])  # a rerun after a collision names it again
            if os.path.lexists(os.path.join(repo, dst)) or not os.path.exists(os.path.join(repo, p)):
                continue
            if in_way(repo, dst):  # left where it is, named on every run
                blocked(notes, title, p[len(src) + 1:], why_way(repo, home, in_way(repo, dst), p=dst), 'blocked' if lane_gone(repo, board, l) else 'skipped')
                continue
            os.makedirs(os.path.dirname(os.path.join(repo, dst)), exist_ok=True)
            git(repo, 'mv', '-k', '--', p, dst)
            moved.append(dst)
        prune(repo, src)
        if lane_gone(repo, board, l):  # a deleted lane's folder, empty once its last file is re-homed
            prune(repo, '/'.join([board, l[0]]))
    if moved:
        notes['rehomed'].append('%d file%s of "%s"' % (len(moved), '' if len(moved) == 1 else 's', title))


def survivor(repo, board, card):
    """The first tree holding the card's index.md: the other side of an operation in progress, then HEAD;
    else a parent of a merge HEAD; else the parent of the last commit that deleted it. -> (Trees, its location there, files)."""
    trees = Trees(repo)
    how, _, theirs = op_state(repo)
    ps = git(repo, 'rev-list', '--parents', '-n', '1', 'HEAD', check=False).decode().split()[1:]
    cands = [theirs, 'HEAD'] if how else ps if len(ps) > 1 else []
    d = git(repo, 'log', '-1', '--format=%H', '--diff-filter=D', 'HEAD', '--',
            ':(glob)%s/**/%s/index.md' % (re.sub(r'([][*?\\])', r'\\\1', board), card), check=False).decode().strip()
    if d:
        cands.append(d + '^')
    for r in cands:
        sl, f = trees.card(r, board, card)
        if 'index.md' in f:
            return trees, sl, f
    return trees, None, {}


def restore_deleted(repo, board, card, loc, paths, notes, model):
    """Restore the survivor's whole card into the one folder holding its added files. Never overwrites a file.
    Its lane gone: gone_home, as process_card places it (no other location here), restamped as a trash arrival."""
    trees, sl, f = survivor(repo, board, card)
    if not f:
        notes['unrestored'].append('%s (no index.md for this card in any tree to restore it from)' % card[:8])
        return
    line = 'One side deleted this card for good; the other added a comment, attachment or relation to it, so the whole card is kept.'
    written, ctitle = [], title_of(trees.blob(f['index.md'][1]).decode('utf-8', 'replace'))
    src = '/'.join([board] + list(loc))
    home = '/'.join([board] + list(gone_home(repo, board, card, loc, ()) if lane_gone(repo, board, loc) else loc))
    for q in [home + '/' + w for w in f] + [home + p[len(src):] for p in paths] + [home + '/comments/-/index.md']:
        if in_way(repo, q):  # restored whole or not at all: the added files stay where they are
            blocked(notes, ctitle, None, why_way(repo, home, in_way(repo, q), p=q), 'unrestored')
            return

    def fill(home, arrival):
        for w, (mode, objsha) in sorted(f.items()):
            p = home + '/' + w
            data = trees.blob(objsha)
            if arrival:
                keep_beside(repo, p, data, ctitle, notes)
            if os.path.exists(os.path.join(repo, p)):
                continue
            write_atomic(repo, p, data)
            if mode == '100755':
                os.chmod(os.path.join(repo, p), 0o755)
            written.append(p)
        return list(written)
    if lane_gone(repo, board, loc):
        refused = len(notes['refused'])
        to, title = place_gone(repo, board, card, loc, (), model, notes, fresh=not is_trash(sl), fill=fill, lines=[line], note=False,
                               gone_line=LANE_GONE_SOLO if op_state(repo)[0] is None else LANE_GONE, title=ctitle,
                               index_data=trees.blob(f['index.md'][1]))
        if to is None and len(notes['refused']) > refused:   # outside the written form: nothing restored, named there
            return
        where = ', to the trash: its lane was deleted'
    else:
        home, where = '/'.join([board] + list(loc)), ''
        added = fill(home, False) + [post_losses(repo, home, [{'line': line}], model)]
        git(repo, 'add', '-f', '--', *added)
        title = title_of(open(os.path.join(repo, home, 'index.md'), encoding='utf-8', errors='replace').read())
    n = len(written)
    notes['restored'].append('"%s" (%d file%s%s)' % (title, n, '' if n == 1 else 's', where))


def left_on_disk(repo):
    """Lane-depth uuid folders with no index.md that hold files git does not track, on every board git tracks:
    [(name, files)]. Named by the lane's title in the parent of the commit that deleted it, else by the folder's name."""
    out, hist = [], history(repo)
    for board in sorted({c['board'] for c in map(classify, tracked(repo, '.')) if c}):
        root = os.path.join(repo, board)
        for l in sorted(os.listdir(root)) if os.path.isfile(os.path.join(root, 'index.md')) else []:
            if not is_uuid(l) or not os.path.isdir(os.path.join(root, l)) or os.path.isfile(os.path.join(root, l, 'index.md')):
                continue
            d = '%s/%s' % (board, l)
            files = sorted(p[len(d) + 1:] for p in git(repo, 'ls-files', '-z', '--others', '--', ':(literal)' + d).decode().split('\0') if p)
            if not files:
                continue
            c = lane_deleted(repo, board, l, hist)
            if c:
                name = 'the deleted lane "%s"' % title_of(git(repo, 'cat-file', 'blob', '%s^:%s/index.md' % (c, d), check=False).decode('utf-8', 'replace'))
            else:
                name = 'the lane folder `%s`' % l
            out.append((name, ', '.join(files[:5]) + (' and %d more' % (len(files) - 5) if len(files) > 5 else '')))
    return out


def deprecated_lines(out):
    return [l for l in out.splitlines() if l.startswith('DEPRECATED ')]


def deprecated_key(line):
    """A DEPRECATED line -> (document inside the board, a card's lane and trash segments dropped; its text from
    `deprecated at` on, pointer numbers as N). lib.sh deprecated_new's key, widened to a board."""
    path, _, text = line[len('DEPRECATED '):].partition(': deprecated at ')
    c = classify(path)
    doc = path if not c else ('card', c['card'], '/'.join(c['within'])) if c['cls'] == 'card' else '/'.join(c['rel'])
    return doc, re.sub(r'/[0-9]+', '/N', 'deprecated at ' + text)


def side_deprecated(repo, board, rev, validator):
    """The DEPRECATED lines of <board> as committed at <rev>, through <validator>: [] when <rev> has no such board, and []
    with one stderr line when it has one that cannot be read. Regular files only: the validator skips symlinks."""
    def unread():
        sys.stderr.write('lanework-merge: %s: could not read it as committed at %s; its retired keys there count as none\n'
                         % (board, rev if rev == 'HEAD' else rev[:8]))
        return []
    r = subprocess.run(['git', '-C', repo, 'archive', '--format=tar', rev, '--', board], capture_output=True)
    if r.returncode != 0:
        has = subprocess.run(['git', '-C', repo, 'ls-tree', '--full-tree', rev, '--', board], capture_output=True)
        return unread() if has.returncode != 0 or has.stdout else []
    tmp = tempfile.mkdtemp(prefix='lanework-merge-')
    try:
        with tarfile.open(fileobj=io.BytesIO(r.stdout)) as t:
            for m in t.getmembers():
                if not m.isfile() or m.name.startswith('/') or '..' in m.name.split('/'):
                    continue
                dst = os.path.join(tmp, m.name)
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                with open(dst, 'wb') as f:
                    f.write(t.extractfile(m).read())
        v = subprocess.run([sys.executable, validator, os.path.join(tmp, board)], capture_output=True, text=True)
        return deprecated_lines(v.stdout + v.stderr)
    except (tarfile.TarError, OSError):
        return unread()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def install_files(repo):
    """This file and the frontmatter.py it loads, copied into the clone's git dir side by side, each staged there and renamed into
    place (a driver git starts meanwhile reads the old file or the new one, never half of one). The module goes first: a driver
    copied after it never meets an older module. A copy already the same is left alone. Not from the install itself."""
    d = state_dir(repo)
    for src, name in ((FM.__file__, 'frontmatter.py'), (os.path.abspath(__file__), 'lanework-merge.py')):
        dst = os.path.join(d, name)
        data = open(src, 'rb').read()
        if os.path.abspath(src) == os.path.abspath(dst) or (os.path.isfile(dst) and open(dst, 'rb').read() == data):
            continue
        fd, tmp = tempfile.mkstemp(dir=d, prefix='.' + name + '.')
        with os.fdopen(fd, 'wb') as f:
            f.write(data)
        os.chmod(tmp, 0o644)
        os.replace(tmp, dst)


def refresh_install(repo):
    """A clone whose driver is installed gets this copy's driver and module (an install made before the module had the driver alone)."""
    if git(repo, 'config', '--get', 'merge.lanework.driver', check=False).decode() \
            and os.path.isfile(os.path.join(state_dir(repo), 'lanework-merge.py')):
        install_files(repo)


def rebase_onto(repo):
    """The commit a rebase in progress replays onto, short, or '<upstream>'."""
    gd = git(repo, 'rev-parse', '--git-dir').decode().strip()
    gd = gd if os.path.isabs(gd) else os.path.join(repo, gd)
    for d in ('rebase-merge', 'rebase-apply'):
        try:
            return open(os.path.join(gd, d, 'onto')).read().strip()[:12]
        except OSError:
            pass
    return '<upstream>'


def remedy(repo, how, theirs, side, paths):
    """What to do about a side the gate refused, for the operation in progress: each git step a command the owner can run as written,
    from the repo's top. Never a command that rewrites history (no fixup, autosquash, amend or rebase of existing commits): a rebase's
    own refused commit is fixed in a new commit and the upstream merged instead; a picked commit that is refused is reported."""
    t = (theirs or '')[:12]
    files = ', '.join('`%s`' % p for p in sorted(set(paths)))
    if side == 'to restamp':
        tail = {'merge': '',
                'rebase': ' If it came in with your commit being replayed, fix it in a new commit on your branch and run `git merge %s` '
                          'instead of rebasing.' % rebase_onto(repo),
                'cherry-pick': ' If it came in with the picked commit %s, that commit cannot be picked as it is: report it.' % t}[how]
        return ('To restamp (a card placed into the trash): `git %s --abort`, fix the named line in a new commit on the branch that '
                'holds it, then run the %s again.%s' % (how, how, tail))
    if side == 'ours':
        where = {'merge': 'your branch', 'rebase': 'the upstream you rebase onto', 'cherry-pick': 'your branch'}[how]
        again = {'merge': 'merge again', 'rebase': 'rebase again', 'cherry-pick': 'run `git cherry-pick %s` again' % t}[how]
        return 'Ours (%s): `git %s --abort`, fix the named line in a new commit on %s, then %s.' % (where, how, where, again)
    if side == 'theirs' and how == 'merge':
        return 'Theirs (the branch you merge): `git merge --abort`, fix the named line in a new commit on that branch, then merge it again.'
    if side == 'theirs' and how == 'rebase':
        return ('Theirs (your own commit %s, being replayed): `git rebase --abort`; fix the named line in a new commit on your '
                'branch; then `git merge %s` instead of rebasing (a rebase would replay that commit as it is again).'
                % (t, rebase_onto(repo)))
    if side == 'theirs':
        return ('Theirs (the picked commit %s): `git cherry-pick --abort`. That commit cannot be picked as it is (%s, at the named '
                'line): report it.' % (t, files))
    return ''   # a base is never refused: it merges as no base (owner ruling)


def cmd_resolve(argv):
    if '--model' in argv and argv.index('--model') + 1 >= len(argv):
        sys.stderr.write(__doc__)
        return 2
    repo = os.path.abspath(argv[0])
    model = argv[argv.index('--model') + 1] if '--model' in argv else None
    repo = git(repo, 'rev-parse', '--show-toplevel').decode().strip()
    refresh_install(repo)
    how, base, theirs = op_state(repo)
    revs = (base, 'HEAD', theirs)
    trees = Trees(repo)
    notes = {'placed': [], 'lanegone': [], 'comments': [], 'leftover': [], 'beside': [], 'carried': [], 'rehomed': [], 'skipped': [], 'restored': [], 'unrestored': [], 'kept': [], 'blocked': [], 'unmerged': [], 'marked': [], 'refused': [], 'unwritable': [], 'sides': {}, 'paths': 0}
    um = {p: s for p, s in unmerged(repo).items() if classify(p)} if how else {}
    boards = {classify(p)['board'] for p in um}
    cards, others = {}, []
    if how and base:
        by_sha = {}
        for p in um:
            if 1 in um[p] and classify(p)['cls'] == 'card':
                by_sha[um[p][1][1]] = classify(p)['card']
        if by_sha:  # a card git paired with another by similarity: its base side is a card of its own
            for board in {classify(p)['board'] for p in um}:
                for p, v in trees.files(base, board).items():
                    c = classify(p)
                    if v[1] in by_sha and c and c['cls'] == 'card' and c['card'] != by_sha[v[1]]:
                        cards.setdefault((board, c['card']), []).append(p)
    for p in sorted(um):
        c = classify(p)
        if c['cls'] == 'card' and how:
            kinds = [x for x in (trees.card(r, c['board'], c['card'])[1].get('index.md') for r in revs if r) if x]
            if any(kind_of(trees.blob(k[1])) == 'lane' for k in kinds):   # a trashed lane: merged as a lane is
                others.append(p)
            else:
                cards.setdefault((c['board'], c['card']), []).append(p)
        else:
            others.append(p)
    notes['paths'] = len(um)
    for p in others:  # lanes, board files, guide, schema, log: content merge, else ours
        s, c = um[p], classify(p)
        if 2 in s and 3 in s:
            b = trees.blob(s[1][1]) if 1 in s else None
            try:
                data, ls, ex, _ = merge_bytes(repo, c, b, trees.blob(s[2][1]), trees.blob(s[3][1]))
            except MarkedOurs:
                notes['marked'].append(p); continue
            except (RefusedSide, Unwritable) as r:
                notes['refused' if isinstance(r, RefusedSide) else 'unwritable'].append('`%s` (%s)' % (p, r))
                notes['sides'].setdefault(getattr(r, 'side', None), []).append(p); continue
            write_atomic(repo, p, data)
            for q, d in ex.items():
                write_atomic(repo, q, d)
            git(repo, 'add', '-f', '--', p, *ex)
            notes['beside'] += [l['line'] for l in ls]
        elif 2 in s:
            write_atomic(repo, p, trees.blob(s[2][1]))
            git(repo, 'add', '-f', '--', p)
            notes['leftover'].append(p)
        else:
            remove_paths(repo, [p])
            notes['leftover'].append(p)
    for (board, card) in cards:
        try:
            process_card(repo, trees, revs, board, card, model, notes, um)
        except MarkedOurs:   # raised by merge_bytes, before process_card writes anything: the card's paths stay unmerged
            notes['marked'].append('%s/%s' % (board, card))
        except (RefusedSide, Unwritable) as r:   # raised before process_card writes anything, too: the card's paths stay unmerged, untouched
            r.path = getattr(r, 'path', None)
            hit = next((p for p in sorted(cards[(board, card)]) if r.path and p.endswith('/' + r.path)), None)
            hit = hit or '%s/%s/%s' % (board, card, r.path or 'index.md')
            notes['refused' if isinstance(r, RefusedSide) else 'unwritable'].append('`%s` (%s)' % (hit, r))
            notes['sides'].setdefault(getattr(r, 'side', None), []).append(hit)
    # stage this operation's merge artifacts left untracked by an earlier run of the pass
    for board in sorted(boards):
        out = git(repo, 'status', '--porcelain=v1', '-z', '-uall', '--', board).decode()
        arts = [r[3:] for r in out.split('\0') if r.startswith('?? ') and is_merge_artifact(repo, r[3:])]
        if arts:
            git(repo, 'add', '-f', '--', *arts)
    staged_before = set(git(repo, 'diff', '--cached', '--name-only', '-z').decode().split('\0')) - {''} if not how else set()
    rehome(repo, notes, model)
    left_disk = left_on_disk(repo)
    boards |= {classify(p)['board'] for p in git(repo, 'diff', '--cached', '--name-only', '-z').decode().split('\0')
               if p and classify(p)}
    # validate
    vals, bad = [], False
    for board in sorted(boards):
        v = os.path.join(repo, board, '.bin', 'lanework-validate.py')
        if not os.path.lexists(v):                   # where older apps put it; the first present decides
            v = os.path.join(repo, board, '.schema', 'bin', 'lanework-validate.py')
        if not os.path.isfile(v):
            vals.append('%s has no validator' % os.path.basename(board))
            continue
        r = subprocess.run([sys.executable, v, os.path.join(repo, board)], capture_output=True, text=True)
        out = r.stdout + r.stderr
        after, new = deprecated_lines(out), False
        if after:  # fail only on more copies than the two sides' commits hold together: the most a union of both can keep
            have = collections.Counter(map(deprecated_key, after))
            sides = [collections.Counter(map(deprecated_key, side_deprecated(repo, board, x, v))) for x in ('HEAD', theirs) if x]
            new = any(have[k] > sum(s[k] for s in sides) for k in have)
        ok = r.returncode == 0 and not new
        bad |= not ok
        n = re.search(r'documents\s+(\d+)', out)
        vals.append('%s %s (%s documents)%s' % (os.path.basename(board), 'validates' if ok else 'FAILS validation',
                                               n.group(1) if n else '?',
                                               '; %d retired key%s already on it, left as written (heal-board.py folds them)'
                                               % (len(after), ' was' if len(after) == 1 else 's were') if ok and after else ''))
        if not ok:
            sys.stderr.write(out)
    left = [p for p in unmerged(repo) if classify(p)]
    other = [p for p in unmerged(repo) if not classify(p)]
    # report: one paragraph
    s = []
    restored = 'Restored whole against a delete: %s.' % ', '.join(notes['restored'])
    if not how and not notes['rehomed'] and not notes['restored'] and not notes['lanegone']:
        s.append('No merge, rebase or cherry-pick in progress%s.' % ('' if notes['skipped'] or notes['unrestored'] or notes['blocked'] or notes['refused'] else ', and no file left behind by a move: nothing to resolve'))
    elif not how:
        if notes['lanegone']:
            s.append('Placed out of a deleted lane: %s. Staged, not committed: commit it.' % '; '.join(notes['lanegone']))
        if notes['rehomed']:
            s.append('Re-homed into their moved cards: %s. Staged, not committed: commit it.' % ', '.join(notes['rehomed']))
        if notes['restored']:
            s.append(restored + ' Staged, not committed: commit it.')
        if staged_before:
            what = ' and '.join(x for x, y in (('placement', notes['lanegone']), ('re-home', notes['rehomed']), ('restore', notes['restored'])) if y)
            s.append('Other changes were already staged (%d path%s); the %s is staged alongside them, so commit the %s paths alone if they are not yours to commit.' % (len(staged_before), '' if len(staged_before) == 1 else 's', what, what))
    else:
        s.append('Board merge%s: %s%d unmerged board path%s resolved.' % (' (%s)' % how if how else '', '%d of ' % (notes['paths'] - len(left)) if left else '',
                                                                       notes['paths'], '' if notes['paths'] == 1 else 's'))
        if notes['placed']:
            s.append('Placed by the later stamp: %s.' % ', '.join(notes['placed']))
        if notes['lanegone']:
            s.append('Placed out of a deleted lane: %s.' % '; '.join(notes['lanegone']))
        if notes['comments']:
            s.append('Merge comments on %d card%s: %s.' % (len(notes['comments']), '' if len(notes['comments']) == 1 else 's', '; '.join(notes['comments'])))
        elif not notes['restored'] and not ((notes['unmerged'] or notes['marked'] or notes['refused']) and len(left) == notes['paths']):  # every card left is blocked: nothing resolved
            s.append('Nothing was lost, so no merge comment.')
        if notes['leftover']:
            s.append('Kept ours for %s.' % ', '.join(notes['leftover']))
        if notes['beside']:
            s.append(' '.join(notes['beside']))
        if notes['rehomed']:
            s.append('Re-homed into their moved cards: %s.' % ', '.join(notes['rehomed']))
        if notes['restored']:
            s.append(restored)
        if notes['carried']:
            s.append('Uncommitted edits carried into the merge as ours, and staged: %s.' % '; '.join(notes['carried']))
    if notes['skipped']:
        s.append('Not re-homed: %s.' % '; '.join(notes['skipped']))
    if notes['unmerged']:
        s.append('Left unmerged, untouched: %s; remove that file, then run merge-board.sh again.' % '; '.join(notes['unmerged']))
    if notes['marked']:
        s.append('Left unmerged, untouched: %s; our side starts with a UTF-8 byte-order mark, which the validator fails: '
                 'save our copy as UTF-8 without the mark and commit it, then merge again.' % '; '.join(notes['marked']))
    if notes['refused']:
        order = ['ours', 'theirs', 'to restamp']
        fix = ' '.join(remedy(repo, how, theirs, side, notes['sides'][side])
                       for side in sorted((x for x in notes['sides'] if x is not None),   # None: an unwritable merge, its own line
                                          key=lambda x: order.index(x) if x in order else len(order))) if how \
            else 'Edit the named line in that file, then run merge-board.sh again.'
        s.append('Outside the written form, so not read and left as it is: %s. %s' % ('; '.join(notes['refused']), fix))
    if notes['unwritable']:
        s.append('Left unmerged, untouched, because its merge would be outside the written form: %s. Nothing was written there and '
                 'no side is picked for you: this %s cannot finish as it is, so abort it (`git %s --abort`) and report that path.'
                 % ('; '.join(notes['unwritable']), how or 'merge', how or 'merge'))
    if notes['unrestored']:
        s.append('Not restored against a delete: %s.' % '; '.join(notes['unrestored']))
    if notes['kept']:
        s.append('Already on disk where the pass wrote, so kept beside under a new name: %s.' % '; '.join(notes['kept']))
    if notes['blocked']:
        s.append('Left in a deleted lane, a different file already at its new place: %s; both are kept, so that lane folder stays '
                 'until you remove one.' % '; '.join(notes['blocked']))
    for name, files in left_disk:
        s.append('Left on disk: %s still holds files git does not track (%s); the app skips that folder, so move them into a card '
                 'or delete it.' % (name, files))
    if vals:
        s.append(' '.join(v + '.' for v in vals))
    if other:
        s.append('Conflicts outside any board are left for you: %s.' % ', '.join(other))
    if how and left:
        s.append('Nothing is committed, and %d board path%s still unmerged: do not commit yet.' % (len(left), ' is' if len(left) == 1 else 's are'))
    elif how:
        s.append('Nothing is committed: %s.' % ('commit the merge' if how == 'merge' else 'run git %s --continue' % how))
    if how == 'rebase':
        s.append('After the rebase finishes, run merge-board.sh once more and commit the re-home.')
    print(' '.join(s))
    return 1 if (left or bad or notes['refused']) else 0


# ---------------------------------------------------------------- install

def cmd_install(argv):
    repo = git(os.path.abspath(argv[0]), 'rev-parse', '--show-toplevel').decode().strip()
    install_files(repo)
    # python3 from PATH and a git-dir-relative script: an interpreter upgrade or a moved repo can't break it
    cmd = 'python3 "$(git rev-parse --git-common-dir)/lanework-merge/lanework-merge.py" driver %s%%O %%A %%B %%P'
    git(repo, 'config', 'merge.lanework.name', 'Lanework board merge')
    git(repo, 'config', 'merge.lanework.driver', cmd % '')
    git(repo, 'config', 'merge.lanework.recursive', 'lanework-inner')
    git(repo, 'config', 'merge.lanework-inner.name', 'Lanework board merge, inner merge base')
    git(repo, 'config', 'merge.lanework-inner.driver', cmd % '--quiet ')
    ga = os.path.join(repo, '.gitattributes')
    cur = open(ga, encoding='utf-8').read() if os.path.isfile(ga) else ''
    if ATTR in cur.split('\n'):
        print('driver installed in this clone; .gitattributes already carries the rule')
    else:
        with open(ga, 'a', encoding='utf-8') as f:
            f.write(('' if not cur or cur.endswith('\n') else '\n') + ATTR + '\n')
        print('driver installed in this clone; added the rule to .gitattributes: commit it so it travels')
    return 0


def main(argv):
    if not argv or argv[0] not in ('driver', 'resolve', 'install') or len(argv) < 2:
        sys.stderr.write(__doc__)
        return 2
    if FM is None:   # nothing done: a driver leaves git's conflict as it is (ours in the file), merge-board.sh refreshes the install
        sys.stderr.write('lanework-merge: no usable frontmatter.py beside %s: run merge-board.sh <repo> (or lanework-merge.py install '
                         '<repo> from the skills) to refresh this install\n' % os.path.dirname(os.path.abspath(__file__)))
        return 1
    if argv[0] in ('resolve', 'install'):
        try:
            git(os.path.abspath(argv[1]), 'rev-parse', '--show-toplevel')
        except RuntimeError:
            sys.stderr.write('lanework-merge: not a git repo: %s\n' % argv[1])
            return 2
    return {'driver': cmd_driver, 'resolve': cmd_resolve, 'install': cmd_install}[argv[0]](argv[1:])


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
