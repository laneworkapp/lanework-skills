#!/usr/bin/env python3
"""lanework-merge: resolve git merges of Lanework boards. Rules: ../references/rules.md.

usage:
  lanework-merge.py driver [--quiet] <base> <ours> <theirs> <path>   git merge driver (%O %A %B %P)
  lanework-merge.py resolve <repo> [--model M]   placement pass over unmerged board paths, then report
  lanework-merge.py install <repo>               .gitattributes rule + this clone's drivers

python3, stdlib only. Self-contained: install copies this file into the clone's git dir.
install registers two drivers: merge.lanework (driver) and merge.lanework.recursive = lanework-inner
(the driver with --quiet, for git's inner merge of merge bases).
The driver never writes outside the file git hands it: when a merge would lose text it writes the
merged file with no markers and exits 1, and the pass keeps the losing side in a merge comment.
Merge comments are signed {name: claude, kind: agent, model: M, session: "merge"} when
LANEWORK_MERGE_MODEL (or --model) names the agent's model, else {name: merge, ...}.

Exit codes:
  driver   exit 0 merged, file written. exit 1 stopped for the pass: text to keep, trash against a
           later edit, a rename-paired card, a non-board path or an error (ours is kept, flagged). A board
           document is read through a leading UTF-8 byte-order mark; one whose ours has the mark is an
           error (ours kept byte for byte, never rewritten), and the pass leaves it unmerged too.
           --quiet writes the merged file and exits 0 even when one side's text would be lost;
           it still exits 1 for a non-board path, a rename-paired card or an error.
  resolve  exit 0 every unmerged board path resolved. exit 1 something is left or a touched board fails validation: the
           validator fails, or prints more copies of a DEPRECATED line than the two sides' commits (HEAD, the operation's
           head) hold together; a line on neither is one such. A side that cannot be read counts none, named on stderr.
  install  exit 0 done.
  any      exit 2 usage (this text on stderr): unknown subcommand, too few arguments, `--model` with no value.
           exit 2 too when <repo> is not a git repo (resolve, install): `lanework-merge: not a git repo: <path>`.
"""
import collections, datetime, io, json, os, re, shutil, subprocess, sys, tarfile, tempfile, uuid as uuidlib

UUID = re.compile(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
HEADER = '**Merged two edits to this card.**'
ATTR = '**/*.lanework/** merge=lanework'
SINGLE_KINDS = {'priority'}                       # the guide's suggested definition is single
OURS_KEYS = {'schema', 'kind', 'id', 'created', 'remote', 'remote-state'}
VERSIONED = {'CLAUDE.md', 'AGENTS.md', '.gitignore'}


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
    elif rel[0] in VERSIONED or rel[0] == '.schema':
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


# ---------------------------------------------------------------- mini YAML (the frontmatter subset boards use)

def uncomment(lines):
    """The lines of one key without their comments. A second copy of the rule in lib.sh uncomment (this script is installed alone
    and can load nothing beside it): a `#` outside quotes opens a comment at the start of a line or after a blank; plus, inside
    {...} or [...], straight after `{`, `[` or `,`; plus, anywhere, straight after a quote or a counted closer that has just closed
    (as libyaml reads it; `a"#b` is one plain value, as no quote opened). Quotes and brackets carry from line to line, so it runs
    before lines are joined."""
    code, q, depth, start = [], None, 0, True
    for line in lines:
        i, cut, closed = 0, None, False   # closed: the character just read closed a quote or a counted closer
        if not q and not depth:
            start = True   # a quote opens only where a scalar starts
        while i < len(line):
            c, after = line[i], line[i + 1:i + 2]
            if q:
                if q == '"' and c == '\\':
                    i += 1
                elif c == q and q == "'" and after == "'":
                    i += 1
                elif c == q:
                    q, closed = None, True
                    i += 1
                    continue
            elif c == '#' and (closed or i == 0 or line[i - 1] in ' \t' or (depth and line[i - 1] in '{[,')):
                cut = i
                break
            elif c in '"\'' and start:
                q, start = c, False
            elif c in '[{' and (start or depth):
                depth, start = depth + 1, True
            elif c in ']}' and depth:
                depth, start, closed = depth - 1, False, True
                i += 1
                continue
            elif (c == ',' and depth) or (c == ':' and (depth or after in ('', ' ', '\t'))):
                start = True
            elif c not in ' \t' and not (c == '-' and start and after in ('', ' ')):
                start = False
            closed = False
            i += 1
        code.append(line if cut is None else line[:cut].rstrip(' \t'))
    return code


class Flow:
    def __init__(self, t):
        self.t, self.i = t, 0

    def ws(self):
        while self.i < len(self.t) and self.t[self.i] in ' \t\r\n':
            self.i += 1

    def peek(self):
        self.ws()
        return self.t[self.i] if self.i < len(self.t) else ''

    def value(self, key=False):
        c = self.peek()
        if c == '{':
            return self.mapping()
        if c == '[':
            return self.seq()
        if c in '"\'':
            return self.quoted()
        start = self.i
        while self.i < len(self.t):
            ch = self.t[self.i]
            if ch in ',]}' or (key and ch == ':'):
                break
            self.i += 1
        return scalar(self.t[start:self.i].strip()) if not key else self.t[start:self.i].strip()

    def quoted(self):
        q, j = self.t[self.i], self.i + 1
        while j < len(self.t):
            if q == '"' and self.t[j] == '\\':
                j += 2
                continue
            if self.t[j] == q:
                if q == "'" and self.t[j + 1:j + 2] == "'":
                    j += 2
                    continue
                break
            j += 1
        raw = self.t[self.i:j + 1]
        self.i = j + 1
        return unquote(raw)

    def mapping(self):
        self.i += 1
        d = {}
        while True:
            c = self.peek()
            if c == '}':
                self.i += 1
                return d
            if c == '':
                raise ValueError('unclosed {')
            k = self.value(key=True)
            if self.peek() != ':':
                raise ValueError('expected :')
            self.i += 1
            c, start = self.peek(), self.i
            d[k] = None if c in ',}' else self.value()
            if c not in '{["\'' and re.search(r':[ \t]', self.t[start:self.i]):   # not YAML: refused, never read as one value
                raise ValueError('": " in a plain value')
            if self.peek() == ',':
                self.i += 1

    def seq(self):
        self.i += 1
        out = []
        while True:
            c = self.peek()
            if c == ']':
                self.i += 1
                return out
            if c == '':
                raise ValueError('unclosed [')
            out.append(self.value())
            if self.peek() == ',':
                self.i += 1


def unquote(raw):
    if raw[:1] == '"':
        try:
            return json.loads(raw)
        except ValueError:
            return raw[1:-1]
    return raw[1:-1].replace("''", "'")


def scalar(s):
    if s[:1] in '[{':
        return Flow(s).value()
    if s[:1] in '"\'':
        return unquote(s)
    s = re.sub(r'\s+#.*$', '', s)
    if s in ('true', 'false'):
        return s == 'true'
    if s in ('null', '~', ''):
        return None
    if re.match(r'^-?\d+$', s):
        return int(s)
    if re.match(r'^-?\d+\.\d*$', s):
        return float(s)
    return s


def block(items, i, ind):
    """items: [(indent, text)]. Returns (value, next index)."""
    if items[i][1] == '-' or items[i][1].startswith('- '):
        out = []
        while i < len(items) and items[i][0] == ind and (items[i][1] == '-' or items[i][1].startswith('- ')):
            rest = items[i][1][1:].lstrip()
            col = ind + len(items[i][1]) - len(rest)
            if not rest:   # no deeper line: an empty item
                if i + 1 < len(items) and items[i + 1][0] > ind:
                    v, i = block(items, i + 1, items[i + 1][0])
                else:
                    v, i = None, i + 1
            elif re.match(r'^[^\s"\'\[{][^:]*:(\s|$)', rest) or re.match(r'^"[^"]*":(\s|$)', rest):
                sub = [(col, rest)] + [it for it in items[i + 1:]]
                v, j = block(sub, 0, col)
                i = i + j
            else:
                v, i = scalar(rest), i + 1
            out.append(v)
        return out, i
    d = {}
    while i < len(items) and items[i][0] == ind and not items[i][1].startswith('- '):
        m = re.match(r'^("[^"]*"|[^:]+):(?:\s+(.*))?$', items[i][1])
        if not m or items[i][1][:1] in '[{':   # no plain key opens a flow value: one on the line below its key is not read
            raise ValueError('bad line: ' + items[i][1])
        k, rest = unquote(m.group(1)) if m.group(1)[:1] == '"' else m.group(1).strip(), (m.group(2) or '').strip()
        i += 1
        if rest:
            if rest[:1] in '[{':  # a flow value may run over indented lines
                while i < len(items) and items[i][0] > ind:
                    rest += ' ' + items[i][1]
                    i += 1
            d[k] = scalar(rest)
        elif i < len(items) and (items[i][0] > ind or (items[i][0] == ind and (items[i][1] == '-' or items[i][1].startswith('- ')))):
            d[k], i = block(items, i, items[i][0])
        else:
            d[k] = None
    return d, i


def parse_value(lines):
    """lines of one top-level key (first line 'key: ...'). Returns the value."""
    lines = uncomment(lines)
    first = lines[0].split(':', 1)[1].strip()
    rest = [l for l in lines[1:] if l.strip()]
    if first:
        return scalar(' '.join([first] + [l.strip() for l in rest]))
    if not rest:
        return None
    items = [(len(l) - len(l.lstrip(' ')), l.strip()) for l in rest]
    v, n = block(items, 0, items[0][0])
    if n < len(items):   # a line the block did not read: a list that lost the entries after it, or a value that is not read
        raise ValueError('unread line: ' + items[n][1])
    return v


def dump(v):
    if isinstance(v, dict):
        return '{' + ', '.join('%s: %s' % (dkey(k), dump(x)) for k, x in v.items()) + '}'
    if isinstance(v, list):
        return '[' + ', '.join(dump(x) for x in v) + ']'
    if v is True or v is False:
        return 'true' if v else 'false'
    if v is None:
        return 'null'
    if isinstance(v, float) and v.is_integer():
        return str(int(v))             # as the heal and the app's emitter write it: 2.0 -> 2
    if isinstance(v, (int, float)):
        return repr(v)
    return json.dumps(v, ensure_ascii=False)


def no_empty(v):
    """v without the empty (null) items of its lists, nested ones included: a merge never writes one (the validator fails it)."""
    if isinstance(v, list):
        return [no_empty(x) for x in v if x is not None]
    if isinstance(v, dict):
        return {k: no_empty(x) for k, x in v.items()}
    return v


def dkey(k):
    return k if re.match(r'^[A-Za-z_][A-Za-z0-9_-]*$', str(k)) else json.dumps(str(k), ensure_ascii=False)


def key_lines(key, v, ind=0):
    """`key: value` in the writer's compact form (guide § Frontmatter): one flow line while it fits 120
    characters, else `key:` over a block whose entries each stay on one line where theirs fits, the same
    rule again one level down. Anything else, the board's heal rewrites (H17)."""
    pad = ' ' * ind
    one = '%s%s: %s' % (pad, dkey(key), dump(v))
    if not isinstance(v, (dict, list)) or not v or len(one) <= 120:
        return [one]
    out = ['%s%s:' % (pad, dkey(key))]
    if isinstance(v, dict):
        for k, x in v.items():
            out += key_lines(k, x, ind + 2)
    else:
        for x in v:
            out += item_lines(x, ind + 2)
    return out


def item_lines(x, ind):
    pad = ' ' * ind
    one = pad + '- ' + dump(x)
    if isinstance(x, dict) and x and len(one) > 120:
        lines = []
        for n, (k, y) in enumerate(x.items()):
            sub = key_lines(k, y, ind + 2)
            if n == 0:
                sub[0] = pad + '- ' + sub[0][ind + 2:]
            lines += sub
        return lines
    if isinstance(x, list) and x and len(one) > 120:
        return [pad + '-'] + [l for y in x for l in item_lines(y, ind + 2)]
    return [one]


# ---------------------------------------------------------------- documents

BOM, BOM_BYTES = '\ufeff', b'\xef\xbb\xbf'


class MarkedOurs(Exception):
    """Our side of a board document starts with a UTF-8 byte-order mark: never merged over, left as a conflict."""


def drop_bom(text):
    """A board document's text with a leading UTF-8 byte-order mark dropped: every read goes through the mark."""
    return text[len(BOM):] if text.startswith(BOM) else text


def fm_key(line):
    """A frontmatter line's key by the rule of lanework/scripts/lib.sh fm_key: the text before the first colon, blanks before the
    colon dropped, one pair of quotes dropped; '' with no colon. Accepted limit: a quoted key holding an escape or a colon is not decoded."""
    if ':' not in line:
        return ''
    k = line.split(':', 1)[0].rstrip(' \t')
    if len(k) >= 2 and k[0] == k[-1] and k[0] in '"\'' and k[0] not in k[1:-1]:
        k = k[1:-1]
    return k


LEAD = None   # the name of the lines before the first key: no key is named None, so a quoted "#": key never meets them


def split_doc(text):
    """-> (list of (key, [lines]) or None, body). Frontmatter keys keep their raw lines (named by fm_key); a leading byte-order mark is read through."""
    text = drop_bom(text)
    if not text.startswith('---\n'):
        return None, text
    lines = text.split('\n')
    for j in range(1, len(lines)):
        if lines[j] == '---':
            break
    else:
        return None, text
    entries = []
    for l in lines[1:j]:
        if l and l[0] not in ' \t-#' and ':' in l:
            entries.append((fm_key(l), [l]))
        elif entries:
            entries[-1][1].append(l)
        else:
            entries.append((LEAD, [l]))
    return entries, '\n'.join(lines[j + 1:])


def join_doc(entries, body):
    return '\n'.join(['---'] + [l for _, ls in entries for l in ls] + ['---']) + '\n' + body


def fm_get(entries, key):
    """The lines of the last entry named `key` (a repeated key reads from its last, as the validator and the readers do)."""
    found = None
    for k, ls in entries or []:
        if k == key:
            found = ls
    return found


# The schema's `timestamp` pattern (YAML 1.1): a day, or a day with a time and an optional zone. No zone reads as UTC.
STAMP = re.compile(r'\bat:\s*["\']?([0-9]{4})-([0-9]{1,2})-([0-9]{1,2})(?:(?:[Tt]|[ \t]+)([0-9]{1,2}):([0-9]{2}):([0-9]{2})'
                   r'(?:\.([0-9]*))?(?:[ \t]*(Z|([-+])([0-9]{1,2})(?::([0-9]{2}))?))?)?(?![0-9:])')


def stamp_at(entries, key='modified'):
    """The instant of `<key>.at`, always zone-aware (UTC when the stamp has no zone), or None."""
    ls = fm_get(entries, key)
    m = STAMP.search(' '.join(ls)) if ls else None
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


def stamp_desc(entries):
    ls = fm_get(entries, 'modified') or fm_get(entries, 'created')
    if not ls:
        return 'unstamped'
    t = ' '.join(ls)
    at = re.search(r'\bat:\s*"?([^,}"]+)', t)
    name = re.search(r'\bname:\s*(?:"((?:[^"\\]|\\.)*)"|([^,}"]+)|("[^,}]*))', t)
    who = (re.sub(r'\\(["\\])', r'\1', name.group(1)) if name.group(1) is not None else (name.group(2) or name.group(3)).strip()) if name else 'the owner'
    return '%s, %s' % (at.group(1).strip() if at else 'no time', who)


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
            if vo == vt or vt == vb:
                out.append(vo)
            elif vo == vb:
                out.append(vt)
            else:
                out.append(merge_item(vb, vo, vt) if merge_item else (vt if win == 'theirs' else vo))
        elif io:
            if not ib or om[k] != bm[k]:
                out.append(om[k])
        elif it:
            if not ib or tm[k] != bm[k]:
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
        g = go if (go == gt or gt == gb) else gt if go == gb else (gt if win == 'theirs' else go)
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
        return ('#', dump(e))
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
        if vo == vt or vt == vb:
            v = vo
        elif vo == vb:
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


def merge_doc(base, ours, theirs, kind, singles):
    """-> (text, losses, win). losses: [{'line', 'label'?, 'text'?}]"""
    if ours == theirs:
        return ours, [], 'ours'
    eo, bo = split_doc(ours)
    et, bt = split_doc(theirs)
    if not base:
        what = {'card': 'This card', 'comment': 'A comment', 'attachment': 'An attachment', 'relation': 'A relation'}.get(kind, 'This file')
        return ours, [{'line': '%s was added on both sides under one id: ours kept, the other side\'s copy is below.' % what,
                       'label': 'The other side\'s copy', 'text': bt if et is not None else theirs}], 'ours'
    eb, bb = split_doc(base)
    if eo is None or et is None or eb is None:
        if base == ours:
            return theirs, [], 'theirs'
        if base == theirs:
            return ours, [], 'ours'
        return ours, [{'line': 'An unreadable file was changed on both sides: ours kept, the other side\'s is below.',
                       'label': 'The other side\'s file', 'text': theirs}], 'ours'
    win = later(eo, et)
    losses, out, lost_title = [], [], None
    keys = [k for k, _ in eo] + [k for k, _ in et if fm_get(eo, k) is None]
    for k in keys:
        lb, lo, lt = fm_get(eb, k), fm_get(eo, k), fm_get(et, k)
        rb, ro, rt = ('\n'.join(x) if x else None for x in (lb, lo, lt))
        if ro == rt or rt == rb:
            pick = lo
        elif ro == rb:
            pick = lt
        elif k in OURS_KEYS or k is LEAD:
            pick = lo
        elif k == 'labels' and lo and lt:
            try:
                v = no_empty(merge_labels(parse_value(lb) if lb else [], parse_value(lo), parse_value(lt), win, singles))
                pick = key_lines('labels', v) if v else None
            except (ValueError, IndexError):
                pick = lt if win == 'theirs' else lo
        elif k == 'reactions' and kind == 'comment':
            # a reaction never restamps `modified`, so no side is later: a 3-way union, a removal on one side held
            try:
                v = no_empty(merge_reactions(*[parse_value(x) if x else [] for x in (lb, lo, lt)], win))
            except (ValueError, IndexError):
                v = None
            if v is None:
                pick = lt if win == 'theirs' else lo
            else:
                same = [x for x in (lo, lt) if x and parse_value(x) == v]   # one side's bytes when they already say it
                pick = same[0] if same else key_lines('reactions', v) if v else None
        elif k == 'config' and kind == 'board' and lo and lt:
            try:
                v = no_empty(merge_config(parse_value(lb) if lb else {}, parse_value(lo), parse_value(lt), win))
                pick = key_lines('config', v) if v else None
            except (ValueError, IndexError):
                pick = lt if win == 'theirs' else lo
        else:
            pick = lt if win == 'theirs' else lo
            if k == 'title' and lo and lt:
                lost = parse_value(lo if win == 'theirs' else lt)
                kept = parse_value(pick)
                if kind in ('lane', 'board'):  # no thread: inline, with the earlier body (ruling A)
                    lost_title = lost
                else:
                    losses.append({'line': 'Title: kept "%s"; the other side\'s was "%s".' % (kept, lost)})
            elif k == 'ask' and kind == 'comment':
                # a question is one unit: the later key stays whole, the earlier one goes in the merge comment
                lost = lo if win == 'theirs' else lt
                if lost and '\n'.join(lost) != '\n'.join(pick or []):
                    kept_e, lost_e = (et, eo) if win == 'theirs' else (eo, et)
                    # no winning key: the earlier side changed the question and the later one removed it, so nothing was "kept"
                    line = 'The comment: kept the later ask (%s); the earlier (%s) is below.' if pick else \
                           'The comment: the later edit (%s) removed the ask; the earlier ask (%s) is below.'
                    losses.append({'line': line % (stamp_desc(kept_e), stamp_desc(lost_e)),
                                   'label': 'The earlier ask', 'text': '\n'.join(lost)})
            elif k in ('rel', 'to') and kind == 'relation' and lo and lt:
                # what a relation states: the earlier value goes in the merge comment, as a title does
                lost = parse_value(lo if win == 'theirs' else lt)
                losses.append({'line': '%s: kept "%s"; the other side\'s was "%s".' % (k, parse_value(pick), lost)})
        if pick:
            out.append((k, pick))
    if kind in ('lane', 'board') and not (bo == bt or bt == bb or bo == bb):
        # No thread to hold a loser: git's clean 3-way merge, else both inline, the earlier under a heading.
        body, conflicts = merge_text(bb, bo, bt)
        lost_e, lost_b = (eo, bo) if win == 'theirs' else (et, bt)
        if conflicts or lost_title is not None:
            if conflicts:
                body = bt if win == 'theirs' else bo
            extra = ['Earlier title: "%s"' % lost_title] if lost_title is not None else []
            if conflicts:
                extra.append(lost_b.strip('\n'))
            body = body.rstrip('\n') + '\n\n## Merged from the earlier edit (%s)\n\n' % stamp_desc(lost_e) + '\n\n'.join(extra) + '\n'
    elif bo == bt or bt == bb:
        body = bo
    elif bo == bb:
        body = bt
    else:
        body = bt if win == 'theirs' else bo
        lost_e, lost_b = (eo, bo) if win == 'theirs' else (et, bt)
        kept_e = et if win == 'theirs' else eo
        noun = kind if kind in ('comment', 'relation') else 'body'
        losses.append({'line': 'The %s: kept the later edit (%s); the earlier (%s) is below.' % (
            noun, stamp_desc(kept_e), stamp_desc(lost_e)),
            'label': 'The earlier %s' % noun, 'text': lost_b})
    if lost_title is not None and '## Merged from the earlier edit' not in body:
        lost_e = eo if win == 'theirs' else et
        body = body.rstrip('\n') + '\n\n## Merged from the earlier edit (%s)\n\nEarlier title: "%s"\n' % (stamp_desc(lost_e), lost_title)
    return join_doc(out, body), losses, win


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
    s = set(SINGLE_KINDS)
    try:
        e, _ = split_doc(open(os.path.join(repo, board, 'index.md'), encoding='utf-8').read())
        cfg = parse_value(fm_get(e, 'config')) if fm_get(e, 'config') else {}
        for k in (cfg or {}).get('labels') or []:
            if isinstance(k, dict) and k.get('single') is True and k.get('type'):
                s.add(str(k['type']).lower())
    except (OSError, ValueError, IndexError, AttributeError):
        pass
    return s


def version_of(data):
    head = (data or b'')[:400].decode('utf-8', 'replace').split('\n')[:3]
    for l in head:
        m = re.search(r'lanework-[a-z-]+ v(\d+)', l)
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
        try:
            so, st = o.decode('utf-8'), drop_bom(t.decode('utf-8'))
            sb = drop_bom(b.decode('utf-8')) if b else ''
        except UnicodeDecodeError:
            kind = None
        else:
            crlf = '\r\n' in so
            n = lambda s: s.replace('\r\n', '\n')
            text, losses, win = merge_doc(n(sb), n(so), n(st), kind, board_singles(repo, c['board']))
            if crlf:
                text = text.replace('\n', '\r\n')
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


def is_merge_comment(text):
    return 'session: "merge"' in text.split('\n---', 2)[0] + text[:600] and HEADER in text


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
                text = open(fp, encoding='utf-8').read()
                if is_merge_comment(text):
                    fm_end = text.index('\n---\n', 3) + 5
                    head, body = text[:fm_end], text[fm_end:].rstrip('\n').split('\n')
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
    try:
        e, _ = split_doc(data.decode('utf-8').replace('\r\n', '\n'))
    except UnicodeDecodeError:
        return None
    ls = fm_get(e, 'created')
    return ' '.join(ls).split(':', 1)[1].strip() if ls else None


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
    e, _ = split_doc(text or '')
    ls = fm_get(e, 'title')
    try:
        return str(parse_value(ls)) if ls else 'untitled'
    except (ValueError, IndexError):
        return 'untitled'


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
    """index.md with `modified` set to now, signed by the pass: a trash arrival the pass made (the guide's stamp rule).
    A file with a byte-order mark is returned as it is: never rewritten."""
    if data.startswith(BOM_BYTES):
        return data
    e, body = split_doc(data.decode('utf-8', 'replace').replace('\r\n', '\n'))
    if e is None:
        return data
    line = ['modified: {at: %s, by: %s}' % (now_utc(), signer(model))]
    e = [(k, line if k == 'modified' else ls) for k, ls in e] if fm_get(e, 'modified') else e + [('modified', line)]
    return join_doc(e, body).encode()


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
               title=None):
    """Move a card folder out of a lane git deleted, to gone_home: tracked files by `git mv`, untracked ones carried along, never
    over a file already there (keep_beside first, in a trash arrival): the same bytes there → the source dropped, the copy staged;
    different, or a plain file where a folder goes → both kept, named. Then fill(new folder, arrival) writes what the caller adds.
    A trash arrival (`fresh`, into .trash/): index.md restamped by the merge signer, gone_line after `lines` in the merge comment.
    A plain file at the new folder, or where that merge comment goes → nothing moved, named. The emptied lane folder is pruned.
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
            write_atomic(repo, idx, restamp(open(os.path.join(repo, idx), 'rb').read(), model))
            added.append(idx)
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


def process_card(repo, trees, revs, board, card, model, notes, um):
    base, ours, theirs = revs
    (lb, fb), (lo, fo), (lt, ft) = (trees.card(r, board, card) for r in revs)
    get = lambda f, w: trees.blob(f[w][1]) if w in f else None
    io, it = get(fo, 'index.md'), get(ft, 'index.md')
    text = lambda x: x.decode('utf-8', 'replace').replace('\r\n', '\n')
    eo = split_doc(text(io))[0] if io else None
    et = split_doc(text(it))[0] if it else None
    win = later(eo, et) if (eo and et) else 'ours'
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
            data, ls, ex, _ = merge_bytes(repo, c, b, o, t)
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
            data, ls, ex, _ = (wt, [], {}, 'ours') if t is None or t == b else merge_bytes(repo, c, b, wt, t)
            files[w] = ((fo.get(w) or ft.get(w) or fb.get(w) or ('100644',))[0], data)
            extras.update(ex)
            losses += ls
            carried.append(p)
    if trash_arrival and 'index.md' in files:
        files['index.md'] = (files['index.md'][0], restamp(files['index.md'][1], model))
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
        to, title = place_gone(repo, board, card, loc, (), model, notes, fresh=not is_trash(sl), fill=fill, lines=[line], note=False,
                               gone_line=LANE_GONE_SOLO if op_state(repo)[0] is None else LANE_GONE, title=ctitle)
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


def refresh_install(repo):
    d = git(repo, 'config', '--get', 'merge.lanework.driver', check=False).decode()
    dst = os.path.join(state_dir(repo), 'lanework-merge.py')
    if d and os.path.isfile(dst) and open(dst, 'rb').read() != open(__file__, 'rb').read() \
            and os.path.abspath(__file__) != os.path.abspath(dst):
        shutil.copy2(__file__, dst)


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
    notes = {'placed': [], 'lanegone': [], 'comments': [], 'leftover': [], 'beside': [], 'carried': [], 'rehomed': [], 'skipped': [], 'restored': [], 'unrestored': [], 'kept': [], 'blocked': [], 'unmerged': [], 'marked': [], 'paths': 0}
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
            if any(re.search(rb'^kind:\s*"?lane', trees.blob(k[1]), re.M) for k in kinds):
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
        s.append('No merge, rebase or cherry-pick in progress%s.' % ('' if notes['skipped'] or notes['unrestored'] or notes['blocked'] else ', and no file left behind by a move: nothing to resolve'))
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
        elif not notes['restored'] and not ((notes['unmerged'] or notes['marked']) and len(left) == notes['paths']):  # every card left is blocked: nothing resolved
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
    return 1 if (left or bad) else 0


# ---------------------------------------------------------------- install

def cmd_install(argv):
    repo = git(os.path.abspath(argv[0]), 'rev-parse', '--show-toplevel').decode().strip()
    dst = os.path.join(state_dir(repo), 'lanework-merge.py')
    if os.path.abspath(__file__) != os.path.abspath(dst):
        shutil.copy2(__file__, dst)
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
    if argv[0] in ('resolve', 'install'):
        try:
            git(os.path.abspath(argv[1]), 'rev-parse', '--show-toplevel')
        except RuntimeError:
            sys.stderr.write('lanework-merge: not a git repo: %s\n' % argv[1])
            return 2
    return {'driver': cmd_driver, 'resolve': cmd_resolve, 'install': cmd_install}[argv[0]](argv[1:])


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
