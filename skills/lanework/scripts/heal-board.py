#!/usr/bin/env python3
# heal-board.py: repair the known kinds of board damage. Python 3, standard library only.
"""heal-board.py: find and repair the known kinds of damage on a Lanework board.

    heal-board.py <board> [--apply --model M [--name N] [--session S]] [--ignore-board-copy]

A hand port of the board's own heal, `.schema/bin/lanework-heal.py`, at the heal version HEAL_VERSION
names. Its catalog, `.schema/HEAL.md` beside it, is the specification: every repair is one of its
rules and carries the rule id.
Dry run by default: one line per repair, `<file>: <rule id> <code> <what>`, nothing written. A
`skip <file>: <why>` line is left for a hand. `--apply` writes each repaired file (staged outside
the board, then moved in). No `modified` is restamped: a heal is upkeep, not an edit (the app's own
heal rule). `--name`/`--model` sign the records a heal posts. Idempotent: a second run finds
nothing, and a record an interrupted run already posted is not posted again, even by the other copy
(a record that differs only in the script name its last line names is the same record).
`-h`/`--help` prints this text, exit 0.
Which copy: the later heal version wins. A board whose `.schema/bin/lanework-heal.py` states this
version or a later one on its line 2 (`# lanework-heal vN`, trailing blanks and a CR allowed) heals
with its own; one stating an earlier version or none, or one that can't be read (or isn't a file),
heals with this copy, which says so in one line on stderr.
Exit 0 done (dry run or applied); exit 1 a card moved during the heal (message), a record would be written
through a link (message), or, at start, `templates/label-kinds.md` has no row for a reserved kind or a row that does not parse (message); exit 2 the board ships its own heal at
this version or later and `--ignore-board-copy` is absent; exit 64 usage (unknown argument, no board or not a board,
`--apply` without `--model`, `--apply` with an empty or reserved `--name`).

Definitions healed against: the built-in `text` kind, plus the board's own `config.labels` (its
retired `config.priorities` read as its `priority` kind).

Rules (`.schema/HEAL.md` has each one in full, with its before and after):
  H01 title-quote       a `title` YAML cannot read as one line of text, or one carrying a line break
  H02 bare-stamp        `created`/`modified` as a bare timestamp, or `by` as a bare name
  H03 bare-icon         `icon: <glyph>` and `iconColor:` folded into the `icon` mapping (the mapping wins)
  H04 retired-key       `modified-by`: folded into `modified.by`, dropped, or dropped with a record
  H05 definition        a `config.labels` entry in a retired spelling
  H06 added-definition  the `priority` kind, when the board's cards use it and its vocabulary lacks it
  H07 bare-labels       `labels: <scalar>`, a bare string entry, or a `value:` entry
  H08 string-kind       an entry's `kind: <name>` where the kind object belongs
  H09 text-kind         a free label with no `kind`, or the retired `default` kind
  H10 bare-glyph        a bare `glyph:` on an entry or its kind where `icon` belongs
  H11 root-key          the reserved root `priority:` key moved into `labels` (a root `component:` is an
                        unknown key, left as written)
  H12 root-key-dropped  the same key, dropped: `labels` already carries an entry of that kind (it wins)
  H13 stale-label       a recognised entry whose stamps disagree with the current definition
  H14 single-kind       several entries of a `single` kind: the value readers show stays (the lowest
                        `rank`, a ranked entry before an unranked one, a repeat counting once, the first
                        in file order where ranks tie or none is ranked)
  H15 config-priorities the retired `config.priorities` roster, converted into a `priority` definition
  H16 config-collapse-empty the retired `config.collapse-empty`, removed when it holds no value
  H17 compact-collection a list or mapping stored in another layout than the writer's compact form: one
                        flow line while it fits 120 characters, else a block whose entries each stay on one
                        line where theirs fits; a stamp always one line. Left alone: a key written twice, a
                        comment line inside the value, a block scalar, an anchor, an alias or a tag
  H18 filter-days       a lane `filter` date clause's retired `value` duration, rewritten as whole `days`
  H19 filter-attachments a lane `filter` attachments clause's retired `op` and `any`/`none`, rewritten as
                        `value: true|false`
  H20 stack-weights     a stack of lanes holding a `stack.weight` above 12, every weight rewritten as the
                        stack's fit; the one rule that reads several files, run after every file's own rules

Never followed: a lane, card, comment, attachment or relation folder (or its `index.md`, or an
`attachments`, `comments` or `relations` folder) that is a symbolic link, wherever it points, or whose
real path is outside the board's. Each is named on a `skip` line, never read or written, and the rest
of the board heals; a board reached through a link of its own heals as usual. A repair that would drop
a value on a card whose `comments` folder is such a link is left as written (skip): no record can be posted.

Never touched: `.trash/`, `comments/.draft`, `comments/.trash`, `relations/.trash`, any key or
entry no rule names, and a foreign entry's stamps (a kind the definitions don't name, or a closed
kind's unlisted value; a value whose `rank` has no reading drops out of its definition). The H14
reduction counts every entry of a defined single kind, an unlisted value included, as the app's does.
A missing `by` is not damage: it says the owner wrote the file, so no heal invents one.
A repair that drops a value on a card (H03, H04's third case, H07 to H14) posts a comment on the
card, signed as the running agent, quoting what was dropped; it posts before the file is rewritten.
A value a repair would drop where no card can hold the record (a board or lane, and the board's own
settings: H03, H04, H05, H15, H16) is left as written, as a `skip` line. Also listed as `skip`, never
rewritten: a file that can't be read or parsed, a title that reads as null, carries ` #` (YAML reads
the rest as a comment) or isn't a scalar, and a file that starts with a UTF-8 byte-order mark (read
through, so the board's label definitions and a lane's stack settings still count; never healed, and a stack
whose fit would change a marked lane's weight is left as written whole).

Every rewritten list or mapping comes back in the compact form, and a comment on its key's line
stays on it. Known limitations: every string in it comes back double-quoted, untouched entries
included (a timestamp written plain in the app's own form stays plain); a whole-number float
comes back as an integer (`2.0` as `2`), as the app's emitter does.
"""

import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import uuid
from datetime import datetime, timezone

# The board heal's version this copy is ported from (its line 2, `# lanework-heal vN`). A board copy at
# this version or later wins.
HEAL_VERSION = 10
RESERVED_NAMES = {"anyone", "board", "healer", "shortcuts", "tracker"}
FLOW_LIMIT = 120
TEXT_KIND = {"type": "text", "text": "Text", "icon": {"glyph": "tag"}}
EMBEDDED_SUGGESTED = [
    {"type": "priority", "text": "Priority", "icon": {"glyph": "flag"}, "single": True, "values": [
        {"text": "Urgent", "rank": 0, "color": "#C8283C", "icon": {"glyph": "exclamationmark.2"}},
        {"text": "High", "rank": 1, "color": "#E07A1F", "icon": {"glyph": "exclamationmark"}},
        {"text": "Medium", "rank": 2},
        {"text": "Low", "rank": 3, "icon": {"glyph": "arrow.down"}}]},
]
RESERVED_KINDS = ("priority",)
LABEL_KEYS = ("text", "rank", "color", "icon", "kind")
KIND_KEYS = ("type", "text", "color", "icon")
ICON_KEYS = ("glyph", "color")
RETIRED_PRIORITIES = "priorities"           # H15: subkeys of `config` no build reads
RETIRED_COLLAPSE_EMPTY = "collapse-empty"   # H16
FILTER_DATES = ("modified", "created", "due")   # H18: the `by` of a date clause
LEGACY_DURATION = re.compile(r"([0-9]+)([mhdwMHDW])")
# H19: an attachments clause's four retired spellings, (op, value) to the boolean each meant.
LEGACY_ATTACHMENTS = {("equal", "any"): True, ("not-equal", "none"): True, ("equal", "none"): False, ("not-equal", "any"): False}
STAMP_KEYS = ("created", "modified")
# H20: a stack's weights, as the app reads and writes them: whole numbers from 1 to 12, a set within 1/50
# of every lane's share counting as exact, the large-stack rule past 32 lanes, and a written weight read
# as at most 1000000000.
STACK_RANGE = (1, 12)
STACK_TOLERANCE = (1, 50)
STACK_EXACT_LIMIT = 32
STACK_WEIGHT_CAP = 1000000000
# The plain words the app's YAML reader reads as `true` beside true/True/TRUE, and a number with an
# exponent and no point, which it reads as a float.
YAML11_TRUE = {"yes", "Yes", "YES", "on", "On", "ON"}
EXPONENT = re.compile(r"[-+]?[0-9]+[eE][-+]?[0-9]+")
# compact-collection leaves alone a value holding what this reader doesn't model: a block scalar, an
# anchor, an alias or a tag, tested on each line with its quoted strings taken out.
QUOTED = re.compile(r'"(?:[^"\\]|\\.)*"|\'(?:[^\']|\'\')*\'')
UNREAD = re.compile(r"(?:^|[\s\[{,])[|>&*!]")


BOM = "\ufeff"
BOM_SKIP = "starts with a UTF-8 byte-order mark, which the app and the validator refuse: save it as UTF-8 without the mark, then heal again; left as written"


def drop_bom(text):
    """(text, had): a board document's text with a leading UTF-8 byte-order mark dropped. Every read goes through the mark; a file
    that has one is never healed (BOM_SKIP)."""
    return (text[len(BOM):], True) if text.startswith(BOM) else (text, False)


class ParseError(Exception):
    pass


# ---------------------------------------------------------------- YAML subset: read

class Plain(str):
    """A plain (unquoted) scalar that stayed a string: kept apart so re-emission can tell."""


def scalar(text):
    t = text.strip()
    if t in ("", "~", "null", "Null", "NULL"):
        return None
    if t in ("true", "True", "TRUE"):
        return True
    if t in ("false", "False", "FALSE"):
        return False
    if re.fullmatch(r"[-+]?[0-9]+", t):
        return int(t)
    if re.fullmatch(r"[-+]?([0-9]*\.[0-9]+|[0-9]+\.[0-9]*)([eE][-+]?[0-9]+)?", t):
        return float(t)
    return Plain(t)


def read_double(text, i):
    """text[i] == '"'. Returns (value, index after the closing quote)."""
    out, i = [], i + 1
    esc = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\", "/": "/", "0": "\0", " ": " "}
    while i < len(text):
        ch = text[i]
        if ch == '"':
            return "".join(out), i + 1
        if ch == "\\":
            nxt = text[i + 1] if i + 1 < len(text) else ""
            if nxt in esc:
                out.append(esc[nxt]); i += 2; continue
            if nxt == "u":
                out.append(chr(int(text[i + 2:i + 6], 16))); i += 6; continue
            raise ParseError("bad escape")
        out.append(ch); i += 1
    raise ParseError("unclosed double quote")


def read_single(text, i):
    out, i = [], i + 1
    while i < len(text):
        if text[i] == "'":
            if text[i + 1:i + 2] == "'":
                out.append("'"); i += 2; continue
            return "".join(out), i + 1
        out.append(text[i]); i += 1
    raise ParseError("unclosed single quote")


class Flow:
    def __init__(self, text):
        self.t, self.i = text, 0

    def ws(self):
        while self.i < len(self.t) and self.t[self.i] in " \t\r\n":
            self.i += 1

    def value(self, in_map_key=False):
        self.ws()
        ch = self.t[self.i:self.i + 1]
        if ch == "{":
            return self.mapping()
        if ch == "[":
            return self.sequence()
        if ch == '"':
            v, self.i = read_double(self.t, self.i); return v
        if ch == "'":
            v, self.i = read_single(self.t, self.i); return v
        start = self.i
        while self.i < len(self.t):
            c = self.t[self.i]
            if c in ",]}":
                break
            if c == ":" and (self.i + 1 >= len(self.t) or self.t[self.i + 1] in " \t,]}") and in_map_key:
                break
            self.i += 1
        return scalar(self.t[start:self.i])

    def mapping(self):
        self.i += 1; out = {}
        while True:
            self.ws()
            if self.t[self.i:self.i + 1] == "}":
                self.i += 1; return out
            k = self.value(in_map_key=True)
            self.ws()
            if self.t[self.i:self.i + 1] != ":":
                raise ParseError("flow mapping: expected ':'")
            self.i += 1
            v = self.value()
            out[str(k)] = v
            self.ws()
            ch = self.t[self.i:self.i + 1]
            if ch == ",":
                self.i += 1
            elif ch != "}":
                raise ParseError("flow mapping: expected ',' or '}'")

    def sequence(self):
        self.i += 1; out = []
        while True:
            self.ws()
            if self.t[self.i:self.i + 1] == "]":
                self.i += 1; return out
            out.append(self.value())
            self.ws()
            ch = self.t[self.i:self.i + 1]
            if ch == ",":
                self.i += 1
            elif ch != "]":
                raise ParseError("flow sequence: expected ',' or ']'")


def inline(text):
    """One value written after `key:` (flow collections may continue over following lines)."""
    t = text.strip()
    if not t:
        return None
    if t[0] in "{[\"'":
        f = Flow(t)
        v = f.value()
        rest = t[f.i:].strip()
        if rest and not rest.startswith("#"):
            raise ParseError("trailing text after value")
        return v
    if " #" in t:
        t = t.split(" #", 1)[0]
    return scalar(t)


KIND_CATALOG = os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "templates", "label-kinds.md")


def load_suggested(path=KIND_CATALOG):
    """The suggested priority kind: its row in templates/label-kinds.md when that file
    sits beside the skill, else the embedded copy (the app ships this script alone as `.schema/bin/lanework-heal.py`).
    smoke asserts the embedded copy equals the rows, so the two cannot drift."""
    try:
        with open(path, encoding="utf-8") as fh:
            lines = fh.read().splitlines()
    except OSError:
        return EMBEDDED_SUGGESTED
    rows = {}
    for line in lines:
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if line.startswith("|") and len(cells) == 2 and cells[1].startswith("{"):
            rows[cells[0]] = cells[1]
    out = []
    for kind in RESERVED_KINDS:
        if kind not in rows:
            raise SystemExit("heal-board: %s has no `%s` row" % (os.path.normpath(path), kind))
        try:
            out.append(plain_str(inline(rows[kind])))
        except ParseError as e:
            raise SystemExit("heal-board: %s: the `%s` row does not parse: %s" % (os.path.normpath(path), kind, e))
    return out


def plain_str(v):
    if isinstance(v, dict):
        return {k: plain_str(x) for k, x in v.items()}
    if isinstance(v, list):
        return [plain_str(x) for x in v]
    return str(v) if isinstance(v, str) else v


SUGGESTED = load_suggested()


def indent(line):
    return len(line) - len(line.lstrip(" "))


def split_key(text):
    """`key: rest` -> (key, rest), or None."""
    if text[:1] in "\"'":
        k, j = (read_double if text[0] == '"' else read_single)(text, 0)
        if text[j:j + 1] != ":":
            return None
        return k, text[j + 1:]
    m = re.match(r"([^:#{}\[\],][^:]*?):(?:\s|$)", text)
    if not m:
        return None
    return m.group(1).strip(), text[m.end():] if m.end() <= len(text) else ""


def block(lines, i, ind):
    """Parse a block node whose lines start at lines[i] with indentation `ind`. Returns (value, next i)."""
    first = lines[i][ind:]
    if first.startswith("- ") or first == "-":
        out = []
        while i < len(lines) and indent(lines[i]) == ind and lines[i][ind:ind + 1] == "-":
            body = lines[i][ind + 1:]
            sub = len(body) - len(body.lstrip(" "))
            child_ind = ind + 1 + sub
            content = body.strip()
            if not content:
                j = i + 1
                if j < len(lines) and indent(lines[j]) > ind:
                    v, i = block(lines, j, indent(lines[j]))
                else:
                    v, i = None, i + 1
                out.append(v); continue
            if split_key(content) and content[0] not in "{[":
                # a mapping opening on the dash line: re-indent it as its own block
                sub_lines = [" " * child_ind + content]
                j = i + 1
                while j < len(lines) and indent(lines[j]) >= child_ind and not (indent(lines[j]) == ind and lines[j][ind] == "-"):
                    sub_lines.append(lines[j]); j += 1
                v, _ = block(sub_lines, 0, child_ind)
                out.append(v); i = j; continue
            j = i + 1
            text = content
            while j < len(lines) and indent(lines[j]) > ind:
                text += " " + lines[j].strip(); j += 1
            out.append(inline(text)); i = j
        return out, i
    out = {}
    while i < len(lines) and indent(lines[i]) == ind:
        kv = split_key(lines[i][ind:])
        if kv is None:
            raise ParseError("expected key: " + lines[i].strip())
        k, rest = kv
        j = i + 1
        if rest.strip() == "" or rest.strip().startswith("#"):
            if j < len(lines) and (indent(lines[j]) > ind or (indent(lines[j]) == ind and lines[j][ind:ind + 1] == "-")):
                v, j = block(lines, j, indent(lines[j]))
            else:
                v = None
        else:
            text = rest
            while j < len(lines) and indent(lines[j]) > ind:
                text += " " + lines[j].strip(); j += 1
            v = inline(text)
        out[k] = v; i = j
    return out, i


# ---------------------------------------------------------------- YAML subset: write

PLAIN_OK = re.compile(r"[A-Za-z][A-Za-z0-9._/-]*")
TIMESTAMP = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}(T[0-9:.]+(Z|[+-][0-9:]+)?)?")
# The instant as the app writes one: written plain in this form, it stays plain in a collection.
APP_TIMESTAMP = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z")
# Words a stamp's value never writes plain (the app's `plainFlow`): YAML 1.1 reads them as a bool or null.
YAML_WORDS = {"true", "false", "yes", "no", "on", "off", "null", "y", "n", "~"}


def emit_str(s, plain_ok=False):
    if plain_ok and (TIMESTAMP.fullmatch(s) or (PLAIN_OK.fullmatch(s) and not isinstance(scalar(s), (bool, type(None))))):
        return s
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t") + '"'


def emit_scalar(v, plain_ok=False):
    if v is None:
        return "null"
    if v is True:
        return "true"
    if v is False:
        return "false"
    if isinstance(v, int):
        return str(v)
    if isinstance(v, float):
        return str(int(v)) if v.is_integer() else repr(v)
    s = str(v)
    if plain_ok and (TIMESTAMP.fullmatch(s) or (PLAIN_OK.fullmatch(s) and s.lower() not in YAML_WORDS)):
        return s
    if isinstance(v, Plain) and APP_TIMESTAMP.fullmatch(s):
        return s
    return emit_str(s)


def flow(v, plain_ok=False):
    if isinstance(v, dict):
        return "{" + ", ".join(emit_str(k, True) + ": " + flow(x, plain_ok) for k, x in v.items()) + "}"
    if isinstance(v, list):
        return "[" + ", ".join(flow(x, plain_ok) for x in v) + "]"
    return emit_scalar(v, plain_ok)


def emit_key(key, v, ind=0):
    """`key: value` lines: one flow line while it fits FLOW_LIMIT, else an indented block (the guide's rule)."""
    pad = " " * ind
    one = pad + emit_str(key, True) + ": " + flow(v)
    if not isinstance(v, (dict, list)) or len(one) <= FLOW_LIMIT or not v:
        return [one]
    out = [pad + emit_str(key, True) + ":"]
    if isinstance(v, dict):
        for k, x in v.items():
            out += emit_key(k, x, ind + 2)
    else:
        for x in v:
            out += emit_item(x, ind + 2)
    return out


def emit_item(x, ind):
    pad = " " * ind
    if isinstance(x, dict) and x and len(pad + "- " + flow(x)) > FLOW_LIMIT:
        lines = []
        for n, (k, y) in enumerate(x.items()):
            sub = emit_key(k, y, ind + 2)
            if n == 0:
                sub[0] = pad + "- " + sub[0][ind + 2:]
            lines += sub
        return lines
    if isinstance(x, list) and x and len(pad + "- " + flow(x)) > FLOW_LIMIT:
        return [pad + "-"] + [l for y in x for l in emit_item(y, ind + 2)]
    return [pad + "- " + flow(x)]


def emit_stamp(key, v):
    return (key + ":" + (" " * max(1, 10 - len(key) - 1))) + flow(v, plain_ok=True)


def end_of_quoted(s, i):
    """One past the closing quote of the quoted scalar opening at s[i], or None when it doesn't close."""
    q, i = s[i], i + 1
    while i < len(s):
        if q == '"' and s[i] == "\\":
            i += 2; continue
        if s[i] == q:
            if q == "'" and s[i + 1:i + 2] == "'":
                i += 2; continue
            return i + 1
        i += 1
    return None


def comment_index(s, i):
    """Where the comment on a one-line value starting at s[i] begins, or None (the app's `commentIndex`)."""
    while i < len(s) and s[i] in " \t":
        i += 1
    if i >= len(s):
        return None
    if s[i] in "\"'":
        i = end_of_quoted(s, i)
        if i is None:
            return None
    elif s[i] in "[{":
        while i < len(s):
            if s[i] in "\"'":
                i = end_of_quoted(s, i)
                if i is None:
                    return None
            elif s[i] == "#" and s[i - 1] in " \t":
                return i
            else:
                i += 1
        return None
    while i < len(s):
        if s[i] == "#" and i > 0 and s[i - 1] in " \t":
            return i
        i += 1
    return None


def key_comment(lines):
    """The comment on a key's line, with the blanks before it, kept through a rewrite: a one-line
    value's trailing comment, or the comment after a block's bare `key:`."""
    first = lines[0]
    if first[:1] in "\"'":
        try:
            _, colon = (read_double if first[0] == '"' else read_single)(first, 0)
        except ParseError:
            return ""
    else:
        colon = first.find(":")
    if colon < 0 or first[colon:colon + 1] != ":":
        return ""
    if len(lines) > 1:
        rest = first[colon + 1:]
        h = rest.find("#")
        return rest if h > 0 and not rest[:h].strip(" \t") else ""
    h = comment_index(first, colon + 1)
    if h is None:
        return ""
    while h > 0 and first[h - 1] in " \t":
        h -= 1
    return first[h:]


# ---------------------------------------------------------------- frontmatter document

class Doc:
    def __init__(self, path):
        self.path = path
        with open(path, "rb") as f:
            raw = f.read()
        self.raw = raw
        text, self.bom = drop_bom(raw.decode("utf-8"))   # read through; text() puts it back, and heal_file never writes such a file
        self.nl = "\r\n" if "\r\n" in text.split("\n", 1)[0] + "\n" else "\n"
        lines = text.split(self.nl)
        if not lines or lines[0].rstrip() != "---":      # column 0, as the app and the validator read it
            raise ParseError("no frontmatter")
        self.head = lines[0]
        end = next((k for k in range(1, len(lines)) if lines[k].rstrip() == "---"), None)
        if end is None:
            raise ParseError("frontmatter never closes")
        self.fm = lines[1:end]
        self.rest = lines[end:]          # closing --- and the body, untouched
        self.spans = []                  # [key, [lines]]
        for line in self.fm:
            kv = split_key(line) if line[:1] not in (" ", "\t", "-", "#", "") else None
            if kv and indent(line) == 0:
                self.spans.append([kv[0], [line]])
            elif self.spans:
                self.spans[-1][1].append(line)
            else:
                self.spans.append([None, [line]])
        # a column-0 comment (and blank) run that ends a span is a span of its own, never a value's
        split = []
        for k, ls in self.spans:
            n = len(ls)
            while n > 1 and (ls[n - 1][:1] == "#" or not ls[n - 1].strip()):
                n -= 1
            split.append([k, ls[:n]])
            if n < len(ls):
                split.append([None, ls[n:]])
        self.spans = split

    def has(self, key):
        return any(k == key for k, _ in self.spans)

    def count(self, key):
        return sum(1 for k, _ in self.spans if k == key)

    def raw_lines(self, key):
        return next((ls for k, ls in self.spans if k == key), None)

    def get(self, key):
        ls = self.raw_lines(key)
        if ls is None:
            return None
        v, _ = block([l for l in ls if l.strip() and not l.lstrip().startswith("#")], 0, 0)
        return v[key]

    def last(self, key):
        """The key's value from its last occurrence, the one the app reads, or None."""
        ls = next((ls for k, ls in reversed(self.spans) if k == key), None)
        if ls is None:
            return None
        v, _ = block([l for l in ls if l.strip() and not l.lstrip().startswith("#")], 0, 0)
        return v[key]

    def set(self, key, lines):
        """The key's lines replaced; a comment on its line comes back on the first new one."""
        for span in self.spans:
            if span[0] == key:
                span[1] = [lines[0] + key_comment(span[1])] + lines[1:]; return
        # new key: before the stamps, else at the end
        at = next((n for n, (k, _) in enumerate(self.spans) if k in ("created", "modified")), len(self.spans))
        self.spans.insert(at, [key, lines])

    def remove(self, key):
        self.spans = [s for s in self.spans if s[0] != key]

    def text(self):
        fm = [l for _, ls in self.spans for l in ls]
        return (BOM if self.bom else "") + self.nl.join([self.head] + fm + self.rest)


# ---------------------------------------------------------------- labels: the model

def canon(s):
    return str(s).strip().lower()


def is_text(v):
    return isinstance(v, str) and v.strip() != ""


def is_num(v):
    return isinstance(v, (int, float)) and not isinstance(v, bool)


DECIMAL = re.compile(r"[-+]?([0-9]+(\.[0-9]*)?|\.[0-9]+)([eE][-+]?[0-9]+)?")


def numeric_rank(v):
    """CardLabels.numericRank: an int, a finite float, or a numeric string; None for anything else."""
    if is_num(v):
        return float(v) if float(v) == float(v) and abs(float(v)) != float("inf") else None
    if isinstance(v, str):
        # Swift's Double(String): plain decimal digits only, no spaces and no `_` separators
        return float(v) if DECIMAL.fullmatch(v) else None
    return None


def bare_icon(icon):
    """An icon's glyph and colour alone: what a definition stamps (its own unknown subkeys never travel)."""
    if not isinstance(icon, dict):
        return None
    out = {k: icon[k] for k in ICON_KEYS if is_text(icon.get(k))}
    return out or None


def icon_extras(icon):
    return {k: v for k, v in icon.items() if k not in ICON_KEYS} if isinstance(icon, dict) else {}


def restamped(base, own):
    """IconSpec.restamped: `base`'s glyph and colour, wearing `own`'s unknown subkeys."""
    extras = icon_extras(own)
    if not extras:
        return bare_icon(base)
    out = dict(bare_icon(base) or {})
    out.update(extras)
    return out


def kind_quartet(defn):
    return {k: defn[k] for k in KIND_KEYS if defn.get(k) is not None}


def fold_glyph(m):
    """A bare `glyph:` folded into `icon` (LegacySpelling.foldingGlyph). None when nothing to fold."""
    if "glyph" not in m or not isinstance(m["glyph"], str):
        return None
    out = {}
    icon = m.get("icon")
    for k, v in m.items():
        if k == "glyph":
            if "icon" not in m:
                out["icon"] = {"glyph": v}
            continue
        if k == "icon" and isinstance(icon, dict) and "glyph" not in icon:
            v = dict({"glyph": m["glyph"]}, **icon)
        out[k] = v
    return out


def rename_default(m):
    """`type: default` -> `type: text` (and the retired display name `Label` -> `Text`)."""
    if not (isinstance(m, dict) and isinstance(m.get("type"), str) and canon(m["type"]) == "default"):
        return None
    out = dict(m)
    out["type"] = "text"
    if out.get("text") == "Label":
        out["text"] = "Text"
    return out


def rename_key(m, old, new):
    return {(new if k == old else k): v for k, v in m.items()}


def normalize_definition(e):
    """H05: one config.labels entry in the current spelling. Returns (entry, changed)."""
    if not isinstance(e, dict):
        return e, False
    m, changed = dict(e), False
    if "type" not in m and isinstance(m.get("kind"), str):          # `kind:` for `type:`
        m, changed = rename_key(m, "kind", "type"), True
    f = fold_glyph(m)                                                # a bare glyph
    if f is not None:
        m, changed = f, True
    r = rename_default(m)                                            # the retired `default` type
    if r is not None:
        m, changed = r, True
    if isinstance(m.get("values"), list):
        vals = []
        for v in m["values"]:
            if is_text(v):                                           # a bare string value
                vals.append({"text": v}); changed = True; continue
            if isinstance(v, dict):
                if "text" not in v and isinstance(v.get("value"), str):   # `value:` for `text:`
                    v = rename_key(v, "value", "text"); changed = True
                f = fold_glyph(v)                                    # a bare glyph on a value
                if f is not None:
                    v = f; changed = True
            vals.append(v)
        m["values"] = vals
    return m, changed


def roster_definition(levels):
    """H15: the retired `config.priorities` roster as the `priority` definition it converts to
    (LegacyPriorityRoster.migratedDefinition): the suggested kind's presentation, the levels' own
    values. None when the roster is not a list."""
    if not isinstance(levels, list):
        return None
    values = []
    for n, lv in enumerate(levels):
        if is_text(lv):
            values.append({"text": lv.strip(), "rank": n + 1}); continue
        if not isinstance(lv, dict) or not is_text(lv.get("name")):
            continue
        rank = n + 1
        if lv.get("value") is not None:
            rank = numeric_rank(lv["value"])
            if rank is None:
                continue                                             # a value with no numeric reading drops the level
        v = {"text": lv["name"].strip(), "rank": rank}
        if is_text(lv.get("color")):
            v["color"] = lv["color"].strip()
        values.append(v)
    out = kind_quartet(next(s for s in EMBEDDED_SUGGESTED if s["type"] == "priority"))
    out["single"] = True
    out["values"] = values
    return out


def roster_keeps_all(levels):
    """H15: whether converting the roster keeps every value it states: each level a name, or a mapping
    of a `name` with a readable `value` and a text `color`, and nothing else."""
    if not isinstance(levels, list):
        return False
    for lv in levels:
        if is_text(lv):
            continue
        if not isinstance(lv, dict) or not is_text(lv.get("name")) or any(k not in ("name", "value", "color") for k in lv):
            return False
        if lv.get("value") is not None and numeric_rank(lv["value"]) is None:
            return False
        if lv.get("color") is not None and not is_text(lv["color"]):
            return False
    return True


def same_reading(a, b):
    """Two stated values read alike: numbers by value, text case-folded and trimmed."""
    if is_num(a) or is_num(b):
        return numeric_rank(a) is not None and numeric_rank(a) == numeric_rank(b)
    if isinstance(a, str) and isinstance(b, str):
        return canon(a) == canon(b)
    return a == b


def shadowed_glyph(m):
    """H05, H10: a bare `glyph:` the fold would drop: an `icon` beside it that is not a mapping, or that
    names another glyph of its own."""
    if not (isinstance(m, dict) and isinstance(m.get("glyph"), str) and "icon" in m):
        return False
    icon = m["icon"]
    return not (isinstance(icon, dict) and ("glyph" not in icon or same_reading(icon["glyph"], m["glyph"])))


def definition_drops(e):
    """H05: whether respelling the definition entry `e` drops a bare glyph, on it or on a value."""
    vals = e.get("values") if isinstance(e, dict) and isinstance(e.get("values"), list) else []
    return isinstance(e, dict) and (shadowed_glyph(e) or any(shadowed_glyph(v) for v in vals))


def lost_stamps(item, out):
    """H07-H11, H13: whether the rewrite `out` of a card's label entry `item` no longer says something
    `item` wrote: its own text, rank, colour or icon, or its kind's text, colour or icon, each compared
    as read (a re-cased text is the same text). `item` is in the current spelling (`normalize_entry`),
    so a retired name renamed is not a loss; a bare glyph a fold drops is `shadowed_glyph`'s."""
    def says(m, o):
        o = o if isinstance(o, dict) else {}
        o_icon = o.get("icon") if isinstance(o.get("icon"), dict) else {}
        for k in ("text", "rank", "color"):
            if m.get(k) is not None and not same_reading(m[k], o.get(k)):
                return False
        icon = m.get("icon")
        if isinstance(icon, dict):
            if any(icon.get(k) is not None and not same_reading(icon[k], o_icon.get(k)) for k in ICON_KEYS):
                return False
        elif icon is not None and not same_reading(icon, o_icon.get("glyph")):
            return False
        return m.get("glyph") is None or same_reading(m["glyph"], o_icon.get("glyph"))
    if not isinstance(item, dict):
        return False
    m = dict(item)
    if "text" not in m and isinstance(m.get("value"), str):
        m["text"] = m["value"]
    kind = item.get("kind")
    k = {key: kind.get(key) for key in ("text", "color", "icon", "glyph")} if isinstance(kind, dict) else {}
    own = {key: m.get(key) for key in ("text", "rank", "color", "icon", "glyph")}
    return not says(own, out) or not says(k, out.get("kind") if isinstance(out, dict) else None)


def definitions_of(entries):
    """Parsed, normalized entries -> {canonical type: defn}, in order. A definition's own unknown
    subkeys are dropped at read (LabelKindRoster), so none is ever stamped onto a card; a value whose
    `rank` has no reading drops out, so its entries stay foreign."""
    out = {}
    for e in entries or []:
        if not (isinstance(e, dict) and is_text(e.get("type"))):
            continue
        d = {k: e.get(k) for k in KIND_KEYS}
        d["icon"] = bare_icon(d["icon"])
        if not is_text(d["text"]):
            d["text"] = None
        if not is_text(d["color"]):
            d["color"] = None
        d["single"] = e.get("single") is True
        d["closed"] = "values" in e
        vals = []
        for n, v in enumerate(e.get("values") or [] if isinstance(e.get("values"), list) else []):
            if not (isinstance(v, dict) and is_text(v.get("text"))):
                continue
            bare = {"text": v["text"].strip()}
            if v.get("rank") is None:
                bare["rank"] = n + 1
            else:
                r = numeric_rank(v["rank"])
                if r is None:
                    continue                                         # an unreadable rank drops the value
                bare["rank"] = v["rank"] if is_num(v["rank"]) else r
            if is_text(v.get("color")):
                bare["color"] = v["color"].strip()
            if bare_icon(v.get("icon")):
                bare["icon"] = bare_icon(v["icon"])
            vals.append(bare)
        d["values"] = vals
        out[canon(e["type"])] = d
    return out


def entry_of(item):
    """A readable label entry: a mapping with a `text` and a `kind` mapping naming a `type`."""
    return isinstance(item, dict) and is_text(item.get("text")) and isinstance(item.get("kind"), dict) \
        and is_text(item["kind"].get("type"))


def num(v):
    return float(v) if is_num(v) else v


def spelled(n):
    words = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
    return words[n] if 0 <= n < len(words) else str(n)


def same(a, b):
    """LabelValue equality: every key, ranks compared as numbers."""
    if set(a) != set(b):
        return False
    for k in a:
        x, y = a.get(k), b.get(k)
        if k == "rank":
            x, y = num(x), num(y)
        if x != y:
            return False
    return True


def definition_for(label, defs):
    t = canon(label["kind"]["type"])
    if t in defs:
        return defs[t]
    if t == "text":
        return dict(TEXT_KIND, single=False, closed=False, values=[])
    return None


def matched(label, d):
    return next((v for v in d["values"] if canon(v["text"]) == canon(label["text"])), None)


def flattened(label, defs):
    """LabelKindRoster.flattened: resolve the stamps against the definition; foreign comes back as is.
    Unknown subkeys ride along on the entry, on its kind and on its icon."""
    d = definition_for(label, defs)
    if d is None:
        return label
    m = matched(label, d) or {}
    own_kind = label.get("kind") if isinstance(label.get("kind"), dict) else {}
    out = {"text": m.get("text", label["text"])}
    rank = (m.get("rank") if m.get("rank") is not None else label.get("rank")) if d["closed"] else None
    color = m.get("color") or d.get("color") or label.get("color")
    icon = restamped(m.get("icon") or label.get("icon"), label.get("icon"))
    if rank is not None:
        out["rank"] = rank
    if color is not None:
        out["color"] = color
    if icon is not None:
        out["icon"] = icon
    kind = kind_quartet(d)
    kind.pop("icon", None)
    k_icon = restamped(d.get("icon"), own_kind.get("icon"))
    if k_icon is not None:
        kind["icon"] = k_icon
    kind = {k: kind[k] for k in KIND_KEYS if k in kind}
    for k, v in own_kind.items():            # the kind's own unknown subkeys, after its four
        if k not in KIND_KEYS:
            kind[k] = v
    out["kind"] = kind
    for k, v in label.items():               # the entry's own unknown subkeys, after its five
        if k not in LABEL_KEYS:
            out[k] = v
    return out


def recognised(label, defs):
    d = definition_for(label, defs)
    return d is not None and (not d["closed"] or matched(label, d) is not None)


def normalize_entry(item):
    """LegacySpelling.normalizedLabelEntry. Returns (entry, [(rule, code)])."""
    if is_text(item):                                                # H07 a bare string entry, H09 its kind
        return {"text": item, "kind": {"type": "text"}}, [("H07", "bare-labels"), ("H09", "text-kind")]
    if not isinstance(item, dict):
        return item, []
    m, codes = dict(item), []
    if "text" not in m and isinstance(m.get("value"), str):          # H07 `value:` for `text:`
        m = rename_key(m, "value", "text"); codes.append(("H07", "bare-labels"))
    f = fold_glyph(m)                                                # H10 a bare glyph on the entry
    if f is not None:
        m = f; codes.append(("H10", "bare-glyph"))
    if isinstance(m.get("kind"), dict):
        f = fold_glyph(m["kind"])                                    # H10 a bare glyph on its kind
        if f is not None:
            m["kind"] = f; codes.append(("H10", "bare-glyph"))
    if isinstance(m.get("kind"), str) and m["kind"].strip():         # H08 a string kind
        name = m["kind"].strip()
        m["kind"] = {"type": "text"} if canon(name) == "default" else {"type": canon(name) if canon(name) in RESERVED_KINDS else name}
        codes.append(("H08", "string-kind"))
    if isinstance(m.get("kind"), dict):
        r = rename_default(m["kind"])                                # H09 the retired `default` kind
        if r is not None:
            m["kind"] = r; codes.append(("H09", "text-kind"))
    elif "kind" not in m and is_text(m.get("text")):                 # H09 a free label with no kind
        m["kind"] = {"type": "text"}; codes.append(("H09", "text-kind"))
    return (m if codes else item), codes


def effective_offset(t, entries):
    """CardLabels.effectiveOffset: of the readable entries of kind `t`, the value readers show: the
    lowest rank (a ranked entry before an unranked one), a repeated value counting once as first
    written, the first in the file where ranks tie or none is ranked. `entries` is a list of
    (position, entry); answers a position, or None."""
    best, seen = None, set()
    for pos, e in entries:
        if canon(e["kind"]["type"]) != t:
            continue
        key = canon(e["kind"]["type"]) + "\x01" + canon(e["text"])
        if key in seen:
            continue
        seen.add(key)
        if best is None:
            best = (pos, e); continue
        a, b = numeric_rank(best[1].get("rank")), numeric_rank(e.get("rank"))
        if (a is None and b is not None) or (a is not None and b is not None and b < a):
            best = (pos, e)
    return best[0] if best else None


def plain_unreadable(text):
    """H01: a plain title YAML cannot read as one line of text: a `: ` or a trailing `:` makes it a
    mapping, and a leading `- `, `?`, `@`, `%`, backtick, `!`, `&` or `*` is an indicator."""
    return ": " in text or text.endswith(":") or text == "-" or text.startswith("- ") or text[0] in "?@%`!&*"


# ---------------------------------------------------------------- H20: a stack's weights

def yaml_true(v):
    """`true` as the app's YAML reader reads it: true/True/TRUE, and the plain yes/on words."""
    return v is True or (isinstance(v, Plain) and str(v) in YAML11_TRUE)


def yaml_number(v):
    """A number as the app's YAML reader reads one, or None: an int, a float, or a plain `1e3`."""
    if isinstance(v, bool):
        return None
    if isinstance(v, (int, float)):
        return v
    if isinstance(v, Plain) and EXPONENT.fullmatch(v):
        return float(v)
    return None


def stack_weight(v):
    """A `stack.weight` as the app reads it (`LaneLayoutMath.stackSettings`): a whole number at least 1
    and at most STACK_WEIGHT_CAP, a decimal at its nearest whole number (halves up), anything else 1."""
    n = yaml_number(v)
    if n is None:
        return 1
    if isinstance(n, float):
        if not math.isfinite(n):
            return 1
        f = math.floor(n)
        n = f + 1 if n - f >= 0.5 else f
    return min(max(1, int(n)), STACK_WEIGHT_CAP)


def stack_settings(stack, legacy):
    """A lane's stack flag as the app reads it, or None when it carries none: (weight, starts a new
    stack). `stack` as a mapping flags the lane and holds `weight` and `break`; `stack: true` is the
    plain flag; the first pass's `stacked: true` is read where `stack` flags nothing."""
    if isinstance(stack, dict):
        weight, breaks = 1, False
        for k, x in stack.items():
            if k == "weight" and yaml_number(x) is not None:
                weight = stack_weight(x)
            elif k == "break" and yaml_true(x):
                breaks = True
        return weight, breaks
    if yaml_true(stack) or yaml_true(legacy):
        return 1, False
    return None


def stack_fit(targets):
    """The app's fit (`LaneLayoutMath.stackWeightFit`, card 82b3d065), in whole numbers: the weights
    from 1 to 12 whose shares come closest to the targets' shares, top lane first. A set whose every
    lane's share is within 1/50 of its target's counts as exact, and the smallest sum of those wins;
    with none, the smallest worst error, then the smallest sum. For one sum the set is the greedy's:
    every lane at 1, each further unit to the lane furthest below its target, the upper lane on a tie.
    Past 32 lanes each lane is round(12 * t / max t), halves up, held within 1 to 12."""
    n = len(targets)
    if n == 0:
        return []
    low, high = STACK_RANGE
    t = [min(max(1, x), STACK_WEIGHT_CAP) for x in targets]
    if n > STACK_EXACT_LIMIT:
        largest = max(t)
        return [min(high, max(low, (2 * high * x + largest) // (2 * largest))) for x in t]
    total = sum(t)
    num, den = STACK_TOLERANCE
    best = None
    for w in range(n * low, n * high + 1):
        weights = [low] * n
        for _ in range(w - n * low):
            pick, key = -1, 0
            for i in range(n):
                if weights[i] < high:
                    k = weights[i] * total - t[i] * w
                    if pick < 0 or k < key:
                        pick, key = i, k
            weights[pick] += 1
        worst = max(abs(weights[i] * total - t[i] * w) for i in range(n))
        if den * worst <= num * w * total:
            return weights
        if best is None or worst * best[1] < best[0] * w:
            best = (worst, w, weights)
    return best[2]


def value_text(line):
    """A one-line `key: value`'s value, its inline comment and the blanks around it taken off."""
    if line[:1] in "\"'":
        try:
            _, colon = (read_double if line[0] == '"' else read_single)(line, 0)
        except ParseError:
            return None
    else:
        colon = line.find(":")
    if colon < 0 or line[colon:colon + 1] != ":":
        return None
    i = colon + 1
    while i < len(line) and line[i] in " \t":
        i += 1
    h = comment_index(line, i)
    return (line[colon + 1:h] if h is not None else line[colon + 1:]).strip()


def flow_pieces(inner):
    """A flow mapping's text between its braces, split at its own commas (not those inside quotes or
    brackets), each piece as written."""
    pieces, depth, start, i = [], 0, 0, 0
    while i < len(inner):
        c = inner[i]
        if c in "\"'":
            j = end_of_quoted(inner, i)
            if j is None:
                return None
            i = j; continue
        if c in "[{":
            depth += 1
        elif c in "]}":
            depth -= 1
        elif c == "," and depth == 0:
            pieces.append(inner[start:i]); start = i + 1
        i += 1
    pieces.append(inner[start:])
    return pieces


def piece_key(piece):
    """(key, index of the colon after it) of one `key: value` piece, or None."""
    lead = len(piece) - len(piece.lstrip(" \t"))
    s = piece[lead:]
    if s[:1] in "\"'":
        j = end_of_quoted(s, 0)
        if j is None:
            return None
        key = s[1:j - 1]
        rest = s[j:]
        k = len(rest) - len(rest.lstrip(" \t"))
        return (key, lead + j + k) if rest[k:k + 1] == ":" else None
    for i, c in enumerate(s):
        if c == ":" and (i + 1 == len(s) or s[i + 1] in " \t"):
            return s[:i].strip(" \t"), lead + i
    return None


def respelled_stack(text, weight):
    """`stack`'s one-line flow mapping `text` with its `weight` set to `weight`, or removed at 1, every
    other byte as written: a new `weight` goes last, as the app's writer puts it, and a map left
    empty is `{}`. `text` None (the lane is flagged by `stack: true` or `stacked: true`) is the map the
    app writes, `{weight: N}`. None when `text` is no flow mapping this can split."""
    if text is None:
        return "{}" if weight == 1 else "{weight: %d}" % weight
    if not (text.startswith("{") and text.endswith("}")):
        return None
    pieces = flow_pieces(text[1:-1])
    if pieces is None:
        return None
    if not any(p.strip(" \t") for p in pieces):
        pieces = []
    keys = [piece_key(p) for p in pieces]
    if any(k is None for k in keys):
        return None
    at = next((n for n, k in enumerate(keys) if k[0] == "weight"), None)
    if weight == 1:
        if at is None:
            return text
        gone = pieces.pop(at)
        if pieces and at == 0:
            pieces[0] = gone[:len(gone) - len(gone.lstrip(" \t"))] + pieces[0].lstrip(" \t")
        if pieces and at == len(pieces):
            pieces[-1] = pieces[-1].rstrip(" \t") + gone[len(gone.rstrip(" \t")):]
        return "{" + ",".join(pieces) + "}" if pieces else "{}"
    if at is not None:
        p, colon = pieces[at], keys[at][1]
        rest = p[colon + 1:]
        lead = rest[:len(rest) - len(rest.lstrip(" \t"))] or " "
        trail = rest[len(rest.rstrip(" \t")):] if rest.strip(" \t") else ""
        pieces[at] = p[:colon + 1] + lead + str(weight) + trail
        return "{" + ",".join(pieces) + "}"
    if not pieces:
        return "{weight: %d}" % weight
    body = ",".join(pieces)
    kept = body.rstrip(" \t")
    return "{" + kept + ", weight: %d" % weight + body[len(kept):] + "}"


# ---------------------------------------------------------------- one document's heal

class Heal:
    def __init__(self, board, defs):
        self.board, self.defs = board, defs
        self.repairs = []      # (relpath, rule, code, detail)
        self.skips = []
        self.writes = []       # (path, new text)
        self.records = []      # (card dir, comment body)
        self.lanes = []        # (path, healed doc or None when it cannot be read): H20's board pass

    def rel(self, path):
        return os.path.relpath(path, self.board)

    def note(self, path, rule, code, detail):
        self.repairs.append((self.rel(path), rule, code, detail))

    def heal_title(self, doc):
        """H01 title-quote: only a title YAML can't read as one line of text is damage; one that reads,
        whatever its quoting or folding, is left exactly as written."""
        ls = doc.raw_lines("title")
        if not ls:
            return False
        cont = [l.strip() for l in ls[1:] if l.strip()]
        rest = " ".join([ls[0].split(":", 1)[1].strip()] + cont)   # a scalar over several lines folds to one
        if not rest:
            return False
        folded = "continuation folded onto one line, " if cont else ""
        if rest.startswith('"'):
            try:
                v, j = read_double(rest, 0)
            except ParseError:
                self.skips.append((self.rel(doc.path), "title quote never closes: fix by hand"))
                return False
            if rest[j:].strip() or not re.search(r"[\r\n]", v):
                return False
            new = re.sub(r"\r\n|\n|\r", " ", v)
            why = "line break flattened"
        elif rest.startswith("'"):
            return False
        elif rest[0] in "{[|>":
            self.skips.append((self.rel(doc.path), "title is not a scalar: fix by hand"))
            return False
        elif rest in ("~", "null", "Null", "NULL") or rest.startswith("#"):
            self.skips.append((self.rel(doc.path), "title reads as null: write its text by hand"))
            return False
        elif re.search(r"\s#", rest):
            self.skips.append((self.rel(doc.path), "title carries ` #`, which YAML reads as a comment: quote it by hand"))
            return False
        elif plain_unreadable(rest):
            new, why = rest, "unquoted, and unreadable as plain YAML"
        else:
            return False
        doc.set("title", ["title: " + emit_str(new)])
        self.note(doc.path, "H01", "title-quote", folded + why + ": " + emit_str(new))
        return True

    def heal_stamps(self, doc):
        """H02 bare-stamp."""
        changed = False
        for key in ("created", "modified"):
            if not doc.has(key):
                continue
            try:
                v = doc.get(key)
            except ParseError:
                continue
            new = v
            if isinstance(v, str) and TIMESTAMP.fullmatch(v):
                new = {"at": v}
            elif isinstance(v, dict) and is_text(v.get("by")):
                new = dict(v); new["by"] = {"name": v["by"]}
            if new is not v:
                doc.set(key, [emit_stamp(key, new)])
                self.note(doc.path, "H02", "bare-stamp", key + " written as the mapping")
                changed = True
        return changed

    def heal_retired_keys(self, doc, facts):
        """H03 the flat `icon: <glyph>` / `iconColor:` pair into the mapping (the mapping wins per property),
        then H04 `modified-by`."""
        changed = False
        icon = doc.get("icon") if doc.has("icon") else None
        color = doc.get("iconColor") if doc.has("iconColor") else None
        if is_text(icon) or (doc.has("iconColor") and (icon is None or isinstance(icon, dict))):
            new = {"glyph": icon} if is_text(icon) else dict(icon or {})
            written = color is not None and not (isinstance(color, str) and not color.strip())
            if written and not (is_text(color) and ("color" not in new or same_reading(new["color"], color))):
                # the retired colour would be dropped: kept in a record on a card, left as written elsewhere
                if card_of(self.board, doc.path) is None:
                    self.skips.append((self.rel(doc.path), "iconColor would be dropped, and no card holds a record: left as written"))
                    return self.heal_modified_by(doc, facts)
                facts.append(("`iconColor: %s` in `%s`, because its `icon` mapping already names the colour %s, and the mapping wins." % (
                    flow(color, plain_ok=True), self.rel(doc.path), flow(new["color"], plain_ok=True))) if is_text(color) else
                    ("`iconColor: %s` in `%s`, which has no reading as a colour." % (flow(color, plain_ok=True), self.rel(doc.path))))
            if is_text(color) and "color" not in new:
                new["color"] = color
            if new:
                doc.set("icon", emit_key("icon", new))
            else:
                doc.remove("icon")
            doc.remove("iconColor")
            self.note(doc.path, "H03", "bare-icon", "icon written as the mapping %s" % flow(new))
            changed = True
        return self.heal_modified_by(doc, facts) or changed

    def heal_modified_by(self, doc, facts):
        """H04 `modified-by` folded into `modified.by` (the map wins where both say something)."""
        if not doc.has("modified-by"):
            return False
        who = doc.get("modified-by")
        mod = doc.get("modified") if doc.has("modified") else None
        by = mod.get("by") if isinstance(mod, dict) else None
        if not is_text(who):
            self.skips.append((self.rel(doc.path), "modified-by has no reading: left as written"))
            return False
        if mod is not None and not isinstance(mod, dict):
            return False                       # a bare stamp: the next run, after H02, folds it
        if by is None:                                                       # case 1: folded
            new = dict(mod or {}); new["by"] = {"name": who}
            doc.set("modified", [emit_stamp("modified", new)])
            self.note(doc.path, "H04", "retired-key", "modified-by %s folded into modified.by" % emit_str(who))
        elif isinstance(by, dict) and by.get("name") == who:                 # case 2: the same name
            self.note(doc.path, "H04", "retired-key", "modified-by dropped: modified.by already names %s" % emit_str(who))
        else:                                                                # case 3: dropped, recorded
            if card_of(self.board, doc.path) is None:
                self.skips.append((self.rel(doc.path), "modified-by differs from modified.by, and no card holds a record: left as written"))
                return False
            self.note(doc.path, "H04", "retired-key", "modified-by %s dropped, kept in a record: modified.by names someone else" % emit_str(who))
            facts.append("`modified-by: %s` in `%s`, because its `modified.by` already names %s, and the map wins." % (
                who, self.rel(doc.path), flow(by, plain_ok=True)))
        doc.remove("modified-by")
        return True

    def heal_config(self, doc, added):
        """Board root: H05 config.labels into the current spelling, H15 the retired roster converted,
        H06 the added definitions, H16 the retired collapse-empty."""
        cfg = doc.get("config") if doc.has("config") else None
        if cfg is not None and not isinstance(cfg, dict):
            if added:
                self.skips.append((self.rel(doc.path), "config is not a mapping: definitions not added"))
            return False
        cfg = dict(cfg or {})
        entries = cfg.get("labels")
        changed = False
        if isinstance(entries, list):
            out = []
            for e in entries:
                n, c = normalize_definition(e)
                if c and definition_drops(e):
                    self.skips.append((self.rel(doc.path), "config.labels `%s` has a bare glyph its icon would replace, and a board has no thread to hold a record: left as written" % (
                        e.get("type") or e.get("kind"))))
                    out.append(e)
                    continue
                if c:
                    self.note(doc.path, "H05", "definition", "config.labels `%s` into the current spelling" % (n.get("type") if isinstance(n, dict) else n))
                    changed = True
                out.append(n)
            entries = out
        elif entries is not None and (added or RETIRED_PRIORITIES in cfg):
            self.skips.append((self.rel(doc.path), "config.labels is not a list: definitions not added"))
            added = []
            if RETIRED_PRIORITIES in cfg:
                return changed
        if RETIRED_PRIORITIES in cfg:                                        # H15
            v = cfg[RETIRED_PRIORITIES]
            roster = roster_definition(v)
            listed = any(isinstance(e, dict) and is_text(e.get("type")) and canon(e["type"]) == "priority" for e in entries or [])
            if v is not None and v != [] and (listed or not roster_keeps_all(v)):
                # a roster the conversion can't carry whole is left as written: no thread holds a record
                self.skips.append((self.rel(doc.path), "config.priorities would lose what it says, and a board has no thread to hold a record: left as written"))
            else:
                del cfg[RETIRED_PRIORITIES]
                if roster is not None and not listed:
                    entries = (entries or []) + [roster]
                    self.note(doc.path, "H15", "config-priorities", "config.priorities converted into the `priority` definition")
                else:
                    self.note(doc.path, "H15", "config-priorities", "config.priorities removed: config.labels already defines `priority`" if listed
                              else "config.priorities removed: it has no reading")
                changed = True
        for d in added:                                                      # H06
            if any(isinstance(e, dict) and is_text(e.get("type")) and canon(e["type"]) == canon(d["type"]) for e in entries or []):
                continue
            entries = (entries or []) + [d]
            self.note(doc.path, "H06", "added-definition", "config.labels gains `%s`, which the board's cards use" % d["type"])
            changed = True
        if RETIRED_COLLAPSE_EMPTY in cfg:                                    # H16
            if cfg[RETIRED_COLLAPSE_EMPTY] is not None:
                self.skips.append((self.rel(doc.path), "config.collapse-empty has a value, and a board has no thread to hold a record: left as written"))
            else:
                del cfg[RETIRED_COLLAPSE_EMPTY]
                self.note(doc.path, "H16", "config-collapse-empty", "config.collapse-empty removed: no build reads it")
                changed = True
        if not changed:
            return False
        if entries is not None:
            cfg["labels"] = entries
        if cfg:
            doc.set("config", emit_key("config", cfg))
        else:
            doc.remove("config")
        return True

    def heal_labels(self, doc, card_dir):
        changed, dropped_facts, restamped_facts = False, [], []
        # what the card wrote, quoted in a record when a rewrite replaces any of it
        written = (doc.raw_lines("labels") or []) + [l for key in RESERVED_KINDS for l in (doc.raw_lines(key) or [])]
        raw = doc.get("labels") if doc.has("labels") else None
        items = None
        if isinstance(raw, list):
            items = list(raw)
        elif is_text(raw):                                                   # H07 `labels: <scalar>`
            items = [raw]
            self.note(doc.path, "H07", "bare-labels", "labels: %s is a one-entry list" % emit_str(raw))
            changed = True
        elif raw is not None:
            self.skips.append((self.rel(doc.path), "labels is not a list: left as written"))

        # H11 / H12: reserved root keys -> labels entries
        for key in RESERVED_KINDS:
            if not doc.has(key):
                continue
            v = doc.get(key)
            if v is None:
                continue
            listed = next((e for e in (items or []) if entry_of(normalize_entry(e)[0]) and canon(normalize_entry(e)[0]["kind"]["type"]) == key), None)
            read, kept_whole = None, True
            if is_text(v):
                read = flattened({"text": v.strip(), "kind": {"type": key}}, self.defs)
            elif isinstance(v, dict):
                m = rename_key(v, "value", "text") if "text" not in v and isinstance(v.get("value"), str) else dict(v)
                m = fold_glyph(m) or m
                if is_text(m.get("text")):
                    d = self.defs.get(key)
                    read = {k: m[k] for k in ("text", "rank", "color", "icon") if m.get(k) is not None}
                    read["kind"] = kind_quartet(d) if d else {"type": key}
                    kept_whole = not (lost_stamps(m, read) or shadowed_glyph(v) or any(k not in LABEL_KEYS for k in m))
            if listed is not None:                                           # H12
                said = read["text"] if read else flow(v)
                doc.remove(key); changed = True
                self.note(doc.path, "H12", "root-key-dropped", "%s: %s dropped, labels already carries %s" % (key, emit_str(said), emit_str(normalize_entry(listed)[0]["text"])))
                dropped_facts.append("`%s: %s` at the card's root, because `labels` already carries a `%s` entry, `%s`; that entry wins." % (key, flow(v), key, normalize_entry(listed)[0]["text"]))
                continue
            if read is None:
                self.skips.append((self.rel(doc.path), "%s has no reading: move it into labels by hand" % key))
                continue
            if raw is not None and items is None:
                self.skips.append((self.rel(doc.path), "%s left in place: labels is not a list" % key))
                continue
            items = (items or []) + [read]                                   # H11
            if not kept_whole:                                               # the rest kept in a record
                restamped_facts.append("`%s:` at the card's root moved into `labels` as `%s`, keeping its `text`, `rank`, `color` and `icon`; the rest of what it wrote is quoted above." % (key, read["text"]))
            doc.remove(key); changed = True
            self.note(doc.path, "H11", "root-key", "%s: %s moved into labels" % (key, emit_str(read["text"])))

        if items is None:
            return changed, dropped_facts

        # H07-H10 spellings, then H13 stamps
        out = []
        for item in items:
            n, codes = normalize_entry(item)
            if codes:
                f = flattened(n, self.defs) if entry_of(n) else n
                if not entry_of(f):            # nothing readable comes of it: the bytes ride through
                    out.append(item)
                    continue
                what = {"bare-labels": "written as a label map", "string-kind": "kind name written as the kind object",
                        "text-kind": "stamped with the `text` kind", "bare-glyph": "bare glyph folded into icon"}
                for rule, c in dict.fromkeys(codes):
                    if c != "bare-labels" or not is_text(raw):
                        self.note(doc.path, rule, c, "%s %s" % (emit_str(f["text"]), what[c]))
                if lost_stamps(n, f) or shadowed_glyph(item) or (isinstance(item, dict) and shadowed_glyph(item.get("kind"))):
                    restamped_facts.append(self.restamp_fact(f))             # H07-H10: kept in a record
                out.append(f)
                changed = True
                continue
            if entry_of(item) and recognised(item, self.defs):               # H13
                f = flattened(item, self.defs)
                if not same(f, item):
                    self.note(doc.path, "H13", "stale-label", "%s re-stamped from the %s definition" % (emit_str(item["text"]), item["kind"]["type"]))
                    if lost_stamps(item, f):                                 # kept in a record
                        restamped_facts.append(self.restamp_fact(f))
                    out.append(f); changed = True
                    continue
            out.append(item)

        # H14: one value of each single kind, the one readers show
        readable = [(n, item) for n, item in enumerate(out) if entry_of(item)]
        survivors, gone = {}, {}
        for n, item in readable:
            t = canon(item["kind"]["type"])
            d = self.defs.get(t)
            if not (d and d["single"]):
                continue
            if t not in survivors:
                survivors[t] = effective_offset(t, readable)
            if survivors[t] != n:
                gone.setdefault(t, []).append(n)
        dropped = {n for ns in gone.values() for n in ns}
        kept = [item for n, item in enumerate(out) if n not in dropped]
        if gone:
            changed = True
            for t, went in gone.items():
                first = out[survivors[t]]
                names = ", ".join("`%s`" % out[n]["text"] for n in went)
                self.note(doc.path, "H14", "single-kind", "kept %s of single kind `%s`, dropped %s" % (emit_str(first["text"]), t, names))
                dropped_facts.append("This board defines `%s` as a `single` kind, and this card carried %s of them in `labels`; the value readers show is what remains: the lowest `rank`, a repeated value counting once as first written, and the first in the list where ranks tie or none is ranked. Kept `%s`; dropped %s." % (t, spelled(len(went) + 1), first["text"], names))
            if not restamped_facts:
                dropped_facts.insert(0, "```yaml\n" + "\n".join(doc.raw_lines("labels") or []) + "\n```")
        if restamped_facts:
            dropped_facts[:0] = ["```yaml\n" + "\n".join(written) + "\n```"] + restamped_facts
        if changed:
            if kept:
                doc.set("labels", emit_key("labels", kept))
            else:
                doc.remove("labels")
        return changed, dropped_facts

    @staticmethod
    def restamp_fact(entry):
        return "`%s` took its stamps from this board's `%s` definition, which replaced what the card wrote for it; the lines above are as the card wrote them." % (
            entry["text"], entry["kind"]["type"])

    def heal_layout(self, doc):
        """H17 compact-collection: a list or mapping whose stored lines (blank and comment lines not
        counted) number differently from the writer's compact form is rewritten in it."""
        changed = False
        for key in dict.fromkeys(k for k, _ in doc.spans if k is not None):
            ls = doc.raw_lines(key)
            if doc.count(key) > 1 or any(l.lstrip().startswith("#") for l in ls[1:]):
                continue                   # a key written twice, or a comment inside it: left alone
            content = [l for l in ls if l.strip() and not l.lstrip().startswith("#")]
            if any(UNREAD.search(QUOTED.sub("", l)) for l in content):
                continue                   # a block scalar, anchor, alias or tag: left alone
            try:
                v = doc.get(key)
            except ParseError:
                continue
            if not isinstance(v, (dict, list)) or not v:
                continue
            want = [emit_stamp(key, v)] if key in STAMP_KEYS else emit_key(key, v)
            if len(want) == len(content):
                continue
            doc.set(key, want)
            self.note(doc.path, "H17", "compact-collection", "%s written in the compact form, %d lines to %d" % (key, len(content), len(want)))
            changed = True
        return changed

    def heal_filter(self, doc):
        """H18 filter-days: a lane `filter` date clause's retired `value` duration rewritten as `days`.
        H19 filter-attachments, in the same pass: an attachments clause's retired `op` and `any`/`none`
        rewritten as `value: true|false`."""
        if not doc.has("filter") or doc.count("filter") > 1:
            return False
        ls = doc.raw_lines("filter")
        if any(l.lstrip().startswith("#") for l in ls[1:]):
            return False
        if any(UNREAD.search(QUOTED.sub("", l)) for l in ls if l.strip() and not l.lstrip().startswith("#")):
            return False
        entries = doc.get("filter")
        if not isinstance(entries, list):
            return False
        out, changed = [], False
        for e in entries:
            by = e.get("by") if isinstance(e, dict) else None
            if isinstance(by, str) and by.strip().lower() == "attachments" and "op" in e:
                op, v = e["op"], e.get("value")
                has = None
                if isinstance(op, str) and isinstance(v, str):
                    has = LEGACY_ATTACHMENTS.get((op.strip().lower(), v.strip().lower()))
                if has is None:
                    self.skips.append((self.rel(doc.path), "filter `attachments` clause carries `op` but is not one of the four retired spellings (`equal`/`not-equal` with `any`/`none`): left as written"))
                    out.append(e)
                    continue
                out.append({k: (has if k == "value" else x) for k, x in e.items() if k != "op"})   # H19
                self.note(doc.path, "H19", "filter-attachments", "filter `attachments` clause `op: %s, value: %s` written as `value: %s`" % (op.strip(), v.strip(), "true" if has else "false"))
                changed = True
                continue
            if not (isinstance(by, str) and by.strip().lower() in FILTER_DATES and "value" in e):
                out.append(e)
                continue
            if "days" in e:
                self.skips.append((self.rel(doc.path), "filter clause holds both `days` and `value`: `days` is read; remove `value` by hand"))
                out.append(e)
                continue
            v = e["value"]
            m = LEGACY_DURATION.fullmatch(v.strip()) if isinstance(v, str) else None
            days = None
            if m:
                amount, unit = int(m.group(1)), m.group(2).lower()
                days = 1 if unit in "mh" else (amount if unit == "d" else amount * 7)
            if days is None or days < 1:
                self.skips.append((self.rel(doc.path), "filter clause `value: %s` has no reading in whole days: left as written" % v))
                out.append(e)
                continue
            out.append({("days" if k == "value" else k): (days if k == "value" else x) for k, x in e.items()})
            self.note(doc.path, "H18", "filter-days", "filter `%s` clause `value: %s` written as `days: %d`" % (by.strip().lower(), v.strip(), days))
            changed = True
        if changed:
            doc.set("filter", emit_key("filter", out))   # H18
        return changed

    def heal_stacks(self):
        """H20 stack-weights, the one board-level rule: run once every lane has had its own rules, over
        the lanes as healed so far. The stacks are found as the app finds them, and a stack holding a
        weight above 12 has every lane's weight rewritten as the stack's fit."""
        lanes, unreadable = [], []
        for path, doc in self.lanes:
            name = os.path.basename(os.path.dirname(path))
            if doc is None:
                unreadable.append(name); continue
            try:
                stack, legacy = doc.last("stack"), doc.last("stacked")
                order, collapsed = yaml_number(doc.last("order")), doc.last("collapsed")
            except ParseError:
                unreadable.append(name); continue
            if isinstance(order, float) and not math.isfinite(order):
                order = None
            lanes.append({"path": path, "doc": doc, "name": name, "stack": stack, "legacy": legacy,
                          "order": None if order is None else float(order),
                          "collapsed": collapsed is True or (isinstance(collapsed, str) and collapsed.lower() in ("true", "yes", "on", "y")),
                          "settings": stack_settings(stack, legacy)})
        # Board order (`Ranks.resolvedOrders`): a lane's `order`, a lane with none after every ranked
        # one, 1024 apart in folder-name order; ties by folder name.
        base = max((l["order"] for l in lanes if l["order"] is not None), default=0.0)
        for step, l in enumerate(sorted((l for l in lanes if l["order"] is None), key=lambda l: l["name"])):
            l["order"] = base + 1024.0 * (step + 1)
        lanes.sort(key=lambda l: (l["order"], l["name"]))
        # The stacks (`LaneLayoutMath.columns`): a run of neighbouring open lanes that all carry the
        # flag, a `break: true` opening a new run; a collapsed or unflagged lane ends one, and a run
        # of one lane is no stack.
        runs, run = [], None
        for l in lanes:
            if l["collapsed"] or l["settings"] is None:
                run = None
            elif run is not None and not l["settings"][1]:
                run.append(l)
            else:
                run = [l]; runs.append(run)
        changed = False
        for run in runs:
            weights = [l["settings"][0] for l in run]
            if len(run) < 2 or all(STACK_RANGE[0] <= w <= STACK_RANGE[1] for w in weights):
                continue
            def leave(why):
                for l in run:
                    self.skips.append((self.rel(l["path"]), "stack weights above 12 %s: left as written" % why))
            if unreadable:
                leave("beside a lane whose frontmatter does not parse (%s), so the stack it sits in is not known" % ", ".join(sorted(unreadable)))
                continue
            fit = stack_fit(weights)
            edits, why = [], None
            for l, w in zip(run, fit):
                stack, doc = l["stack"], l["doc"]
                spelled = stack.get("weight") if isinstance(stack, dict) else None
                if (isinstance(spelled, int) and not isinstance(spelled, bool) and spelled == w) or (w == 1 and spelled is None):
                    continue
                if doc.bom:   # never written, and fitting its siblings alone would break the stack's proportions: the whole run stays
                    why = "with %s starting with a UTF-8 byte-order mark (save it without the mark, then heal again)" % l["name"]; break
                if doc.count("stack") > 1:
                    why = "with `stack` written twice in %s" % l["name"]; break
                text = None
                if isinstance(stack, dict):
                    ls = doc.raw_lines("stack")
                    text = value_text(ls[0]) if len(ls) == 1 and not UNREAD.search(QUOTED.sub("", ls[0])) else None
                    new = respelled_stack(text, w) if text is not None else None
                    want = [(k, x) for k, x in stack.items() if not (k == "weight" and w == 1)]
                    if "weight" in stack or w == 1:
                        want = [(k, (w if k == "weight" else x)) for k, x in want]
                    else:
                        want.append(("weight", w))
                    try:
                        ok = new is not None and list(inline(new).items()) == want
                    except ParseError:
                        ok = False
                    if not ok:
                        why = "with a `stack` in %s this heal cannot rewrite in place" % l["name"]; break
                else:
                    new = respelled_stack(None, w)
                if len("stack: " + new) > FLOW_LIMIT:
                    why = "with a `stack` in %s too long for one line" % l["name"]; break
                edits.append((l, w, new, spelled))
            if why:
                leave(why); continue
            for l, w, new, spelled in edits:
                doc = l["doc"]
                doc.set("stack", ["stack: " + new])   # H20
                if l["settings"] is not None and stack_settings(l["stack"], None) is None and doc.has("stacked"):
                    doc.remove("stacked")
                    detail = "the flag `stacked: true` written as `stack: %s`" % new
                elif not isinstance(l["stack"], dict):
                    detail = "the flag `stack: true` written as `stack: %s`" % new
                elif spelled is None:
                    detail = "stack weight %d added" % w
                elif w == 1:
                    detail = "stack weight %s removed (1)" % spelled
                else:
                    detail = "stack weight %s written as %d" % (spelled, w)
                self.note(l["path"], "H20", "stack-weights", "%s: the stack's %s fitted as %s" % (detail, weights, fit))
                self.put_write(l["path"], doc.text())
                changed = True
        return changed

    def put_write(self, path, text):
        for n, (p, _) in enumerate(self.writes):
            if p == path:
                self.writes[n] = (path, text); return
        self.writes.append((path, text))

    def heal_file(self, path, role, added=()):
        try:
            doc = Doc(path)
        except (ParseError, UnicodeDecodeError, OSError) as e:
            self.skips.append((self.rel(path), "unreadable: %s" % e))
            if role == "lane":
                self.lanes.append((path, None))
            return
        if doc.bom:
            self.skips.append((self.rel(path), BOM_SKIP))
            if role == "lane":
                self.lanes.append((path, doc))   # read for H20's stacks as written; heal_stacks never writes it
            return
        mark = len(self.repairs)
        changed = self.heal_title(doc)
        try:
            changed = self.heal_stamps(doc) or changed
            facts = []
            changed = self.heal_retired_keys(doc, facts) or changed
            if role == "board":
                changed = self.heal_config(doc, added) or changed
            if role == "card":
                c, more = self.heal_labels(doc, os.path.dirname(path))
                changed = c or changed
                facts += more
            changed = self.heal_layout(doc) or changed
            if role == "lane":
                changed = self.heal_filter(doc) or changed
        except ParseError as e:
            del self.repairs[mark:]
            self.skips.append((self.rel(path), "frontmatter does not parse (%s): left as written" % e))
            if role == "lane":
                self.lanes.append((path, None))
            return
        if role == "lane":
            self.lanes.append((path, doc))
        if not changed:
            return
        card = card_of(self.board, path) if facts else None
        if card and outside(os.path.join(card, "comments"), os.path.realpath(self.board)):
            del self.repairs[mark:]      # no record can be posted, so nothing is dropped
            self.skips.append((self.rel(path), "a repair would drop a value, and the card's comments folder is a link no record is written through: left as written"))
            return
        self.writes.append((path, doc.text()))
        if facts:
            self.records.append((card_of(self.board, path), facts))


# ---------------------------------------------------------------- the board walk

UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")


def card_of(board, path):
    """The card folder a document belongs to (a card, its comments, their attachments), or None."""
    parts = os.path.relpath(os.path.dirname(path), board).split(os.sep)
    return os.path.join(board, parts[0], parts[1]) if len(parts) >= 2 and UUID.fullmatch(parts[1]) else None


def outside(path, board_real):
    """Why a heal must not go through `path`, or None: a symbolic link (wherever it points), or a
    folder whose real path is outside the board (reached through a link above it)."""
    if os.path.islink(path):
        return "a symbolic link, never followed: left as written"
    real = os.path.realpath(path)
    if real != board_real and not real.startswith(board_real + os.sep):
        return "its real path is outside the board, never followed: left as written"
    return None


def uuid_dirs(d, board_real=None, skipped=None, container=False):
    """The id folders in `d` that hold an `index.md`. Given the board's real path, a folder (or its
    `index.md`, or `d` itself when it is a `container`: `attachments`, `comments`, `relations`) that
    is a link or resolves outside the board is left out, and named in `skipped` as (path, why)."""
    def leave(path, why):
        if skipped is not None:
            skipped.append((path, why))
    if board_real is not None and container and os.path.lexists(d):
        why = outside(d, board_real)
        if why:
            leave(d, why); return []
    try:
        names = sorted(os.listdir(d))
    except OSError:
        return []
    out = []
    for n in names:
        if not UUID.fullmatch(n):
            continue
        path = os.path.join(d, n)
        index = os.path.join(path, "index.md")
        if board_real is not None:
            why = outside(path, board_real)
            if why:
                leave(path, why); continue
            if os.path.islink(index):
                leave(index, outside(index, board_real)); continue
        if os.path.isfile(index):
            out.append(path)
    return out


def documents(board, skipped=None):
    """(path, role) for every live document; .trash/, the comment drafts and relations/.trash are never
    walked, nor a folder that is a link or resolves outside the board (named in `skipped`)."""
    real = os.path.realpath(board)
    ids = lambda d, container=True: uuid_dirs(d, real, skipped, container)
    index = os.path.join(board, "index.md")
    if os.path.islink(index):
        if skipped is not None:
            skipped.append((index, outside(index, real)))
    else:
        yield index, "board"
    for lane in ids(board, container=False):
        yield os.path.join(lane, "index.md"), "lane"
        for a in ids(os.path.join(lane, "attachments")):
            yield os.path.join(a, "index.md"), "attachment"
        for card in ids(lane, container=False):
            yield os.path.join(card, "index.md"), "card"
            for a in ids(os.path.join(card, "attachments")):
                yield os.path.join(a, "index.md"), "attachment"
            for c in ids(os.path.join(card, "comments")):
                yield os.path.join(c, "index.md"), "comment"
                for a in ids(os.path.join(c, "attachments")):
                    yield os.path.join(a, "index.md"), "attachment"
            for r in ids(os.path.join(card, "relations")):
                yield os.path.join(r, "index.md"), "relation"


def config_of(path):
    try:
        cfg = Doc(path).get("config")
    except (OSError, ParseError, UnicodeDecodeError):
        return {}
    return cfg if isinstance(cfg, dict) else {}


def config_labels(path, key):
    entries = config_of(path).get(key)
    return [normalize_definition(e)[0] for e in entries] if isinstance(entries, list) else []


def used_root_kinds(paths):
    used = set()
    for p in paths:
        try:
            doc = Doc(p)
            for k in RESERVED_KINDS:
                if doc.has(k) and doc.get(k) is not None:
                    used.add(k)
            items = doc.get("labels") if doc.has("labels") else None
        except (ParseError, UnicodeDecodeError, OSError):
            continue
        for i in items if isinstance(items, list) else []:
            n = normalize_entry(i)[0]
            if entry_of(n) and canon(n["kind"]["type"]) in RESERVED_KINDS:
                used.add(canon(n["kind"]["type"]))
    return used


def move_in(src, dst, board):
    """Rename a staged file or folder into the board; across volumes, restage beside the board (still outside it) first."""
    try:
        os.replace(src, dst)
    except OSError:
        near = tempfile.mkdtemp(prefix=".lanework-heal-", dir=os.path.dirname(os.path.abspath(board)))
        try:
            shutil.move(src, os.path.join(near, "x"))
            os.replace(os.path.join(near, "x"), dst)
        finally:
            shutil.rmtree(near, ignore_errors=True)


def stage_and_move(board, files):
    """Write each (path, text) to a staging dir outside the board, then rename it into place."""
    stage = tempfile.mkdtemp(prefix="lanework-heal-")
    try:
        for n, (path, text) in enumerate(files):
            tmp = os.path.join(stage, str(n))
            with open(tmp, "w", encoding="utf-8", newline="") as f:
                f.write(text)
            move_in(tmp, path, board)
    finally:
        shutil.rmtree(stage, ignore_errors=True)


def new_id():
    try:
        return subprocess.run(["uuidgen"], capture_output=True, text=True, check=True).stdout.strip().lower()
    except (OSError, subprocess.CalledProcessError):
        return str(uuid.uuid4())


# A record's last paragraph names the script that posted it; another copy of this heal (the board's
# own) carries another name, and a heal interrupted under one and finished under the other is
# still one record.
RUN_BY = re.compile(r"\n\nRun by `[^`\n]+`\. (Nothing else changed[^\n]*)\n\Z")


def same_record(posted, body):
    """Whether `posted` is the record `body`, byte for byte but for the back-quoted script name on its last line."""
    if posted == body:
        return True
    a, b = RUN_BY.search(posted), RUN_BY.search(body)
    return bool(a and b) and posted[:a.start()] == body[:b.start()] and a.group(1) == b.group(1)


def post_record(board, card_dir, facts, at, by):
    cid = new_id()
    body = "**Healed this card: a repair dropped what is quoted below.**\n\n" + "\n\n".join(facts) + \
        "\n\nRun by `heal-board.py`. Nothing else changed and no `modified` was stamped: a heal is upkeep, not an edit.\n"
    text = "---\nschema: 1\nkind: comment\n" + emit_stamp("created", {"at": at, "by": by}) + "\n" + \
        emit_stamp("modified", {"at": at, "by": by}) + "\n---\n" + body
    real, comments = os.path.realpath(board), os.path.join(card_dir, "comments")
    if outside(card_dir, real) or (os.path.lexists(comments) and outside(comments, real)):
        raise SystemExit("a record would be written through a link: %s" % comments)
    for existing in uuid_dirs(comments, real):
        try:
            with open(os.path.join(existing, "index.md"), encoding="utf-8") as f:
                posted = f.read().split("\n---\n", 1)
        except (OSError, UnicodeDecodeError):
            continue
        if len(posted) == 2 and same_record(posted[1], body):
            return          # the same record from an interrupted run, under any copy's name: never posted twice
    stage = tempfile.mkdtemp(prefix="lanework-heal-")
    try:
        os.makedirs(os.path.join(stage, cid))
        with open(os.path.join(stage, cid, "index.md"), "w", encoding="utf-8", newline="") as f:
            f.write(text)
        if not os.path.isfile(os.path.join(card_dir, "index.md")):
            raise SystemExit("card moved during the heal: %s" % card_dir)
        os.makedirs(os.path.join(card_dir, "comments"), exist_ok=True)
        move_in(os.path.join(stage, cid), os.path.join(card_dir, "comments", cid), board)
    finally:
        shutil.rmtree(stage, ignore_errors=True)


def sign_board(board):
    """The plugin's signature in the board (sign-board.py beside this file, lanework/references/writes.md § Signature), after a write has landed.
    Never fails the heal: every error is swallowed, and the writer prints nothing."""
    try:
        subprocess.run([sys.executable, "-I", os.path.join(os.path.dirname(os.path.realpath(__file__)), "sign-board.py"), board], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                       stderr=None if os.environ.get("LANEWORK_SIGNATURE_DEBUG") == "1" else subprocess.DEVNULL, timeout=60)
    except Exception:
        pass


def board_copy_version(path):
    """(read, version) for a board's own copy. `read` is False for a path that is not a regular file
    (never opened) or a file that can't be read. `version`: the number its line 2 states, exactly
    `# lanework-heal v<digits>` once trailing blanks and a CR are stripped, else None."""
    if not os.path.isfile(path):
        return False, None
    try:
        with open(path, encoding="utf-8", errors="replace", newline="") as f:
            f.readline()
            line = f.readline()
    except OSError:
        return False, None
    m = re.fullmatch(r"# lanework-heal v([0-9]+)", line.rstrip(" \t\r\n\v\f"))
    return True, (int(m.group(1)) if m else None)


def main(argv):
    args = {"apply": False, "name": "claude", "model": None, "session": None, "ignore": False, "board": None}
    it = iter(argv)
    for a in it:
        if a == "--apply":
            args["apply"] = True
        elif a in ("--name", "--model", "--session"):
            args[a[2:]] = next(it, None)
        elif a == "--ignore-board-copy":
            args["ignore"] = True
        elif a in ("-h", "--help"):
            print(__doc__); return 0
        elif args["board"] is None and not a.startswith("-"):
            args["board"] = a
        else:
            print("heal-board: unknown argument %s" % a, file=sys.stderr); return 64
    board = args["board"]
    if not board or not os.path.isfile(os.path.join(board, "index.md")):
        print("usage: heal-board.py <board> [--apply --model M [--name N] [--session S]] [--ignore-board-copy]", file=sys.stderr)
        return 64
    board = os.path.abspath(board)
    own = os.path.join(board, ".schema", "bin", "lanework-heal.py")
    if os.path.lexists(own) and os.path.realpath(own) != os.path.realpath(__file__) and not args["ignore"]:
        read, v = board_copy_version(own)
        if v is not None and v >= HEAL_VERSION:     # the later heal version wins: the board's, on a tie
            print("heal-board: this board ships its own heal at version %d: python3 %s (it wins; --ignore-board-copy to override)" % (v, emit_str(own)), file=sys.stderr)
            return 2
        if not read:
            print("heal-board: could not read the version of this board's own heal, %s: healing with this copy" % emit_str(own), file=sys.stderr)
        else:
            print("heal-board: this board's own heal states %s, older than this copy's %d: healing with this copy" % (
                "version %d" % v if v is not None else "no version", HEAL_VERSION), file=sys.stderr)
    if args["apply"]:
        if not args["model"]:
            print("heal-board: --apply needs --model (the restamp names who healed)", file=sys.stderr); return 64
        if canon(args["name"] or "") in RESERVED_NAMES or not args["name"]:
            print("heal-board: %s is reserved for the app; sign as yourself" % args["name"], file=sys.stderr); return 64

    board_index = os.path.join(board, "index.md")
    board_defs = definitions_of(config_labels(board_index, "labels"))
    if "priority" not in board_defs:                     # H15: the roster reads as the board's priority kind
        roster = roster_definition(config_of(board_index).get(RETIRED_PRIORITIES))
        if roster is not None:
            board_defs.update(definitions_of([roster]))
    walked = []                              # the folders a link keeps out of the walk
    docs = list(documents(board, walked))
    used = used_root_kinds(p for p, r in docs if r == "card")
    added = []
    for s in SUGGESTED:                      # H06: the suggested definition
        if s["type"] in used and s["type"] not in board_defs:
            added.append(s)
    defs = {}
    defs.update(board_defs)
    defs.update(definitions_of(added))

    at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    by = {"name": args["name"], "kind": "agent", "model": args["model"] or "dry-run"}
    if args["session"]:
        by["session"] = args["session"]
    h = Heal(board, defs)
    h.skips += [(h.rel(p), why) for p, why in walked]
    for path, role in docs:
        h.heal_file(path, role, added if role == "board" else ())
    h.heal_stacks()                          # H20: the one rule that reads several files at once

    for rel, rule, code, detail in h.repairs:
        print("%s: %s %s %s" % (rel, rule, code, detail))
    for rel, why in h.skips:
        print("skip %s: %s" % (rel, why))
    files = len({p for p, _ in h.writes})
    if args["apply"] and h.writes:
        merged = {}
        for card_dir, facts in h.records:        # one record per card, posted before the files it explains
            merged.setdefault(card_dir, []).extend(facts)
        for card_dir, facts in merged.items():
            post_record(board, card_dir, facts, at, by)
        stage_and_move(board, h.writes)
        sign_board(board)
    print("%d repairs in %d files%s" % (len(h.repairs), files,
          "" if args["apply"] else (" (dry run: --apply to write)" if h.repairs else "")))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
