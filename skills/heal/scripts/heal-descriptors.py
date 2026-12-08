#!/usr/bin/env python3
# heal-descriptors.py: bring a board's lane bodies and pipeline sheet up to the current templates. Python 3, standard library only.
"""heal-descriptors.py: check that a board's lane bodies name who acts on each lane and what starts it.

    heal-descriptors.py <board>... [--skip LANE]... [--apply --model M [--name N] [--session S] [--expect DIGEST]] [-h|--help]

Dry run by default: one line per change, `<where>: <code> <what>`, nothing written.
`--apply` writes each changed file (staged outside the board, then moved in) and restamps that
file's `modified` whole with the running agent: `--model` is required (exit 2 without it,
nothing written); `--name` defaults to `claude`, `--session` is optional. Idempotent: a
second run finds nothing.

Exit codes: exit 0 done (dry run or applied) or `-h`/`--help` (prints this text). exit 2 `--apply` with no `--model`.
exit 3 `--expect` digest differs. exit 64 usage or setup, nothing written: a flag with no value, an unknown
argument, no board, `--expect` without `--apply`, with `--apply` only an empty, padded (leading or trailing whitespace) or reserved `--name` (reserved: anyone, board,
healer, shortcuts, tracker), a path that is not a board (no `index.md`), lane templates missing beside this script.

Every run ends with `digest <hex>`, a hash of the full change list (each board, lane, code and new text).
`--apply --expect <digest>` recomputes the list and refuses (exit 3, nothing written) when it differs, so only
what the dry run showed is applied. `--skip <lane title>` (repeatable; `board sheet` for the sheet) leaves
that change out, in the digest too.

The source is the template tables, read at run time, never a copy: `lanework/templates/pipeline-lanes.md`,
`design-loop-lanes.md`, `datapoint-lanes.md` and `discovery/templates/lanes.md`, plus the permission
line of `lanework/templates/pipeline-index.md`. A board's lane titles pick the lane set (at
least 75% of a set's titles present, and one set clearly best); no set, no descriptor changes.
The second sentence of a template body is its actor/trigger sentence (`lanework/references/board-kinds.md`).

Per lane of the matched set:
  fill-body          the body is empty: the current template body
  replace-body       the body is the current template's predecessor, word for word (OLD_BODIES): the current body
  insert-actor       a customised body that does not yet say it: the actor/trigger sentence goes after
                     its first sentence, or above the body as its own paragraph when that opens with a
                     heading, list, quote, fence, table or tag. Nothing else is touched, never a replacement
  (nothing)          the body is the current template's, or already carries the sentence word for word
Pipeline boards also get, on the board sheet (`index.md` body):
  drop-stale         the released sentence "A chore the owner files in Tasks has passed both." leaves the sheet: line by
                     line, every hit outside a fence or a quote, and a line left empty or bullet-only goes whole
  replace-flow       the released Flow bullet becomes the current template's; a customised Flow keeps its prose and
                     only the released Tasks clause becomes "and Tasks as a side entrance"
  insert-permission  the `Agent lanes` bullet (naming only the lanes the board has), after the `Two human gates`
                     bullet and its wrapped lines

Never touched: `.trash/`, cards, comments, the guide, `.schema/`, `collapsed`, `order`, `width`, and any lane
whose title is not in the matched set. Never read or written: a lane folder or `index.md` (the board sheet's
included) that is a symbolic link, or whose real path is outside the board's: a `skip` line each.
`skip` lines name what was left for the owner, among them a lane or
board sheet that starts with a UTF-8 byte-order mark (read through for the lane set, never written).
"""

import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone

HERE = os.path.dirname(os.path.abspath(__file__))
SKILLS = os.path.normpath(os.path.join(HERE, "..", ".."))        # siblings by relative path: users symlink each skill folder
TEMPLATES = {
    "pipeline": os.path.join(SKILLS, "lanework", "templates", "pipeline-lanes.md"),
    "design-loop": os.path.join(SKILLS, "lanework", "templates", "design-loop-lanes.md"),
    "datapoint": os.path.join(SKILLS, "lanework", "templates", "datapoint-lanes.md"),
    "discovery": os.path.join(SKILLS, "discovery", "templates", "lanes.md"),
}
PIPELINE_INDEX = os.path.join(SKILLS, "lanework", "templates", "pipeline-index.md")
PERMISSION_MARK = "- **Agent lanes**"
ANCHOR_MARK = "- **Two human gates**"
RESERVED_NAMES = {"anyone", "board", "healer", "shortcuts", "tracker"}
MATCH = 0.75

# Bodies earlier templates shipped, per lane set and lane title. A board founded before a template changed
# carries one of these word for word. Source: `git log -p` of the four lanes tables
# (lanework/templates/{pipeline,design-loop,datapoint}-lanes.md, discovery/templates/lanes.md, and their
# earlier paths under lanework-boards/), every distinct body per lane on main up to the v0.8.0 release (released history
# only). Not covered: the grill-me predecessor board's bodies (found-grill-board.sh), whose Brief differs. When a
# released template body changes, add the body it replaces here, in the same commit.
OLD_BODIES = {
    "pipeline": {
        "Ideas": [
            "The inbox and the triage queue. Zero bar to entry, a one-line card is fine. Triage moves each card on to Shaping, or out.",
        ],
        "Issues": [
            "The side entrance for something broken in the running system. An issue skips triage and is shaped or fixed on its own merit.",
        ],
        "Shaping": [
            "The agent work lane. A raw idea is developed here into a proposal with scope, constraints, risks and a recommendation in the body.",
            "The agent work lane. A raw idea is developed here into a proposal with scope, constraints, risks and a recommendation in the body. Once the proposal is finished and its open questions are answered, the agent moves it to Proposed.",
            "Where the owner puts a card to be shaped. An agent develops it into a proposal with scope, risks and a recommendation, and moves it to Proposed once its open questions are answered.",
        ],
        "Proposed": [
            "The human review gate. The proposal is finished and waiting on the owner. Agents never move a card out of this lane.",
            "The human review gate. The agent moves a finished proposal in, and it waits here on the owner. Agents never move a card out of this lane.",
        ],
        "Approved": [
            "The ready-to-build queue, ranked in build order, top is next. The spec is frozen, so a scope change bounces the card back to Shaping.",
            "The ready-to-build queue, ranked in build order, top is next. Approving a card is the go-ahead: an agent takes the top card into Active without waiting to be asked. The spec is frozen, so a scope change bounces the card back to Shaping.",
            "The build queue, top first. Approval is the go-ahead: an agent takes the top card into Active unasked. The spec is frozen: a scope change bounces the card to Shaping.",
            "The build queue: highest priority first, then in lane order. Approval is the go-ahead: an agent takes the first card into Active unasked. The spec is frozen: a scope change bounces the card to Shaping.",
        ],
        "Active": [
            "The build lane. One session holds a card at a time, claiming it with a comment naming the session and the branch.",
            "Work in progress. An agent moves a card in as it starts, claiming it with a comment naming the session and branch, and moves it to Done when its done-when is met.",
        ],
        "Done": [
            "Shipped work. A card arrives when its done-when is met, with a closing comment carrying the evidence.",
        ],
        "Tasks": [
            "The owner's side entrance for small, clear chores. A card the owner files here is already approved, so it is built straight through Active. Agents file the chores they find in Ideas, never here.",
        ],
    },
    "design-loop": {
        "Brief": [
            "The standing reference: the inventory, the constraints, the evidence, and the calls still open.",
        ],
        "Alternatives": [
            "One candidate direction per card, as a paragraph and its reasoning. Agents move cards on to Mockups when there is something to draw.",
        ],
        "Mockups": [
            "Drawn directions. Renders are attached to the card, light and dark, for every variant it lists. A card that shows no picture is not in Mockups.",
        ],
        "Sittings": [
            "The owner has walked the card. Rulings are recorded on it in the owner's words, and a card can loop back to Mockups. Only happens with the owner present.",
        ],
        "Chosen": [
            "The direction that won. Only the owner chooses. It leaves as build cards on a pipeline board, linked both ways.",
        ],
        "Dead ends": [
            "Directions that died, one line each saying why. Collapsed because it is read least and regretted most when lost.",
        ],
    },
    "datapoint": {
        "Brief": [
            "The map: what the record is, where the values are pushed, and what the limits are.",
        ],
        "Ideas": [
            "What is not a card yet. An idea about an existing value is a comment on its card, never a new card.",
        ],
        "Drafting": [
            "The body is ahead of the file: the value is still being written. A card drops back here the moment its body changes.",
        ],
        "Filed": [
            "The body matches the file in the repository, and the live system does not have it yet. Filed in the same commit that writes the file.",
        ],
        "Pushed": [
            "The live system holds exactly what the body says, verified by reading it back. Pushing is the owner's.",
        ],
    },
    "discovery": {
        "Brief": [
            "The two standing references: the Topic card (scope) and the Discovery map card (every decision, by corner of the space). The agent rewrites the map at the close of each round, and a resuming session reads it first.",
            "The two standing references. The Topic card states the scope and what a shared understanding must cover. The Discovery map card is the outline of every decision, grouped by corner of the space, rewritten by the agent at the close of each round, and is the first thing a resuming session reads.",
        ],
        "Facts": [
            "One card per fact the agent established: from the code, the docs, the filesystem, a tool, or the web. The body is the fact and its source; the raw report is an attachment. A fact found wrong gets a dated correction comment, never an edit that hides the first reading.",
        ],
        "Asked": [
            "One card per open question, filed by the agent, waiting on the owner. The body is the question, the options and the recommendation. Answer by commenting on the card or by replying in chat. Only the agent moves a card out, and only once the ruling is written into the body.",
        ],
        "Settled": [
            "Answered questions. The body ends with a dated ruling in the owner's words. This lane is the design record: read it in order to see what was decided and why. A settled question is never edited; a change of mind is a new question in a later round that links this one.",
        ],
        "Parked": [
            "Questions the owner deferred or declined, with the reason as the ruling. Collapsed because it is read least; reopen one by asking it again as a new card that links this one.",
        ],
        "Decisions": [
            "One card per ADR or PDR, titled `ADR" ":` or `PDR:`, with `Record` and `Status` labels and line 1 linking its question. The agent files it from a question's ruling, before the question settles. Cards never leave; an overturned decision gets the `superseded` status and a dated comment linking its replacement.",   # v0.8.0; the split keeps a grep for the stale advice clean
            "One card per ADR or PDR, filed by the agent straight into this lane from a ruling in Settled. The title starts `ADR:` or `PDR:`, the `Record` and `Status` labels say which and whether it still stands, and line 1 of the body links the question it came from. Cards never leave this lane. A decision overturned keeps its card: it gets the `superseded` status and a dated comment linking its replacement, and the new card links it under Related.",
            "One card per ADR or PDR, filed by the agent straight into this lane from a question's ruling, before the question settles. The title starts `ADR:` or `PDR:`, the `Record` and `Status` labels say which and whether it still stands, and line 1 of the body links the question it came from. Cards never leave this lane. A decision overturned keeps its card: it gets the `superseded` status and a dated comment linking its replacement, and the new card links it under Related.",
        ],
    },
}


# Sheet text earlier pipeline-index templates shipped that the current one drops (Tasks chores were pre-approved).
# Source: `git log -p` of lanework/templates/pipeline-index.md (and its lanework-boards/ path), released history
# on main up to 35ba2ce. Removed or replaced like a predecessor lane body.
OLD_SHEET = {
    "sentence": "A chore the owner files in Tasks has passed both.",
    "flow": [
        "- **Flow**: Ideas to Shaping to Proposed to Approved to Active to Done, with Issues as the side entrance for things broken in the running system, and Tasks as the owner's side entrance for chores that need no shaping.",
    ],
    "tasks_clause": "and Tasks as the owner's side entrance for chores that need no shaping",
}

UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
BOUNDARY = re.compile(r"[.!?][\"')\]*`]*\s+(?=[A-Z`\"*(\[])")


def norm(text):
    return re.sub(r"\s+", " ", text).strip().lower()


def read_templates():
    """{set name: [(title, body)]} from the template tables, in file order. A missing file drops its set."""
    sets = {}
    for name, path in TEMPLATES.items():
        try:
            with open(path, encoding="utf-8") as f:
                lines = f.read().split("\n")
        except OSError:
            continue
        rows = []
        for line in lines:
            if re.match(r"\|\s*\d+\s*\|", line):
                cells = [c.strip() for c in line.strip().strip("|").split("|")]
                if len(cells) >= 5:
                    rows.append((cells[1], "|".join(cells[4:]).strip()))
        if rows:
            sets[name] = rows
    return sets


def actor_sentence(body):
    """The template body's second sentence: who acts on the lane and what starts it."""
    para = body.split("\n\n", 1)[0]
    m = BOUNDARY.search(para)
    if not m:
        return None
    rest = para[m.end():]
    n = BOUNDARY.search(rest)
    return (rest[:n.start() + 1] if n else rest).strip()


def template_line(mark):
    try:
        with open(PIPELINE_INDEX, encoding="utf-8") as f:
            for line in f.read().split("\n"):
                if line.startswith(mark):
                    return line.rstrip()
    except OSError:
        pass
    return None


def permission_line():
    return template_line(PERMISSION_MARK)


def compose_permission(line, titles):
    """The template's Agent lanes line, naming only the lanes this board has (None: it has none of them)."""
    m = re.match(r"(.*?\*\*: )([^:]+?)(: .*)$", line)
    if not m:
        return line
    have = {t.lower() for t in titles}
    keep = [n for n in re.split(r", | and ", m.group(2)) if n.lower() in have]
    if not keep:
        return None
    names = keep[0] if len(keep) == 1 else ", ".join(keep[:-1]) + " and " + keep[-1]
    return m.group(1) + names + m.group(3)


def says(body, sentence):
    """Does the body already carry the sentence, word for word. A paraphrase doesn't count: the owner's prose
    can't be told from a missing trigger by word overlap (a Tasks body saying "built straight through Active" lacks it)."""
    return norm(sentence) in norm(body)


NOT_PROSE = re.compile(r"(#|[-*+]\s|>|```|~~~|\||<|\d+[.)]\s)")


def opens_with_markup(body):
    """True when a heading, list, quote, fence, table, tag or numbered item opens the body (leading blanks aside)."""
    return bool(NOT_PROSE.match(body.lstrip()))


def insert_after_first_sentence(body, sentence):
    lead = body[:len(body) - len(body.lstrip())]
    content = body.lstrip()
    if opens_with_markup(body):       # a heading, list, quote, fence, table or tag opens it: the sentence is its own paragraph above
        return lead + sentence + "\n\n" + content
    cut = content.find("\n\n")
    para, tail = (content[:cut], content[cut:]) if cut >= 0 else (content.rstrip(), "")
    if cut < 0:
        tail = content[len(content.rstrip()):]
    m = BOUNDARY.search(para)
    if m:       # the match keeps a closing quote or bracket with the sentence it ends
        new = para[:m.end()].rstrip() + " " + sentence + " " + para[m.end():]
    else:
        new = para + ("" if re.search(r"[.!?]$", para) else ".") + " " + sentence
    return lead + new + tail


BOM = "\ufeff"
BOM_SKIP = "starts with a UTF-8 byte-order mark, which the validator fails: heal the board, or where the heal leaves the file, save it as UTF-8 without the mark, then run again; left as written"


def drop_bom(text):
    """(text, had): a board document's text with a leading UTF-8 byte-order mark dropped. Every read goes through the mark; a file
    that has one is never written (BOM_SKIP)."""
    return (text[len(BOM):], True) if text.startswith(BOM) else (text, False)


def fm_key(line):
    """A frontmatter line's key by the rule of lanework/scripts/lib.sh fm_key: the text before the first colon, blanks before it
    dropped, one pair of quotes dropped; a line that starts with a blank is never a key. Accepted limit: an escape or a colon inside a quoted key is not decoded."""
    if line[:1] in (" ", "\t") or ":" not in line:
        return ""
    k = line.split(":", 1)[0].rstrip(" \t")
    if len(k) >= 2 and k[0] == k[-1] and k[0] in "\"'" and k[0] not in k[1:-1]:
        k = k[1:-1]
    return k


class Document:
    """A board file: frontmatter lines, a body, the file's own line ending."""

    def __init__(self, path):
        self.path = path
        with open(path, "rb") as f:
            self.raw = f.read()
        text, self.bom = drop_bom(self.raw.decode("utf-8"))
        self.nl = "\r\n" if "\r\n" in text.split("\n", 1)[0] + "\n" else "\n"
        lines = text.split(self.nl)
        if not lines or lines[0].rstrip() != "---":
            raise ValueError("no frontmatter")
        end = next((k for k in range(1, len(lines)) if lines[k].rstrip() == "---"), None)
        if end is None:
            raise ValueError("frontmatter never closes")
        self.fm = lines[1:end]
        self.body = self.nl.join(lines[end + 1:]).replace("\r\n", "\n")

    def title(self):
        for line in self.fm:
            m = re.match(r"title:\s*(.*)$", line)
            if m:
                v = m.group(1).strip()
                q = re.match(r'"((?:[^"\\]|\\.)*)"\s*(?:#.*)?$', v)       # a quoted value; only blanks and a # comment may follow it
                if q:
                    return q.group(1).replace('\\"', '"').replace("\\\\", "\\")
                q = re.match(r"'((?:[^']|'')*)'\s*(?:#.*)?$", v)
                if q:
                    return q.group(1).replace("''", "'")
                if v.startswith("#"):                          # a value that is only a comment is YAML null, as heal-board.py's heal_title reads it
                    return None
                v = re.sub(r"\s+#.*$", "", v).strip()          # a plain value ends at the first # that follows a blank
                return None if v in ("~", "null", "Null", "NULL") else v      # YAML's null words, the tuple in heal-board.py's heal_title
        return None

    def plain_title(self):
        """The whole plain (unquoted) title value when it carries a blank before a #, else None."""
        for line in self.fm:
            m = re.match(r"title:\s*(.*)$", line)
            if m:
                v = m.group(1).strip()
                return v if v[:1] not in ('"', "'", "#") and re.search(r"\s#", v) else None
        return None

    def order(self):
        for line in self.fm:
            m = re.match(r"order:\s*(-?[0-9.]+)\s*(?:#.*)?$", line)
            if m:
                return float(m.group(1))
        return float("inf")

    def kind(self):
        for line in self.fm:
            m = re.match(r"kind:\s*(\S+)", line)
            if m:
                return m.group(1).strip("\"'")
        return None

    def render(self, body, stamp_line):
        fm, out, skipping = self.fm, [], False
        replaced = False
        for line in fm:
            if fm_key(line) == "modified":
                out.append(stamp_line); replaced = True; skipping = True; continue
            if skipping and line[:1] in (" ", "\t"):
                continue                      # a block-style modified: its continuation lines go with it
            skipping = False
            out.append(line)
        if not replaced:
            out.append(stamp_line)
        text = self.nl.join(["---"] + out + ["---"])
        body = body.replace("\n", self.nl)
        return text + self.nl + body


_YAML_NUM = re.compile(r"[-+]?(0[xob][0-9a-f_]+|[0-9._]+(e[-+]?[0-9]+)?|\.?(inf|nan))", re.I)


def scalar(v):   # the rule of lanework/scripts/lib.sh yaml_scalar
    bare = (re.fullmatch(r"[A-Za-z0-9._-]+", v) and re.search(r"[A-Za-z]", v)
            and v.lower() not in ("null", "true", "false", "yes", "no", "on", "off") and not _YAML_NUM.fullmatch(v))
    return v if bare else '"' + v.replace("\\", "\\\\").replace('"', '\\"') + '"'


def stamp_line(at, name, model, session):
    by = "{name: %s, kind: agent, model: %s" % (scalar(name), scalar(model))
    if session:
        by += ', session: "%s"' % session.replace("\\", "\\\\").replace('"', '\\"')
    return "modified: {at: %s, by: %s}}" % (at, by)


def match_set(titles, sets):
    have = {t.lower() for t in titles}
    scored = []
    for name, rows in sets.items():
        hit = sum(1 for t, _ in rows if t.lower() in have)
        scored.append((hit / len(rows), hit, name))
    scored.sort(reverse=True)
    if not scored or scored[0][0] < MATCH:
        return None
    if len(scored) > 1 and scored[1][0] == scored[0][0]:
        return None
    return scored[0][2]


def move_in(src, dst, board):
    try:
        os.replace(src, dst)
    except OSError:
        near = tempfile.mkdtemp(prefix=".lanework-heal-", dir=os.path.dirname(os.path.abspath(board)))
        try:
            shutil.move(src, os.path.join(near, "x"))
            os.replace(os.path.join(near, "x"), dst)
        finally:
            shutil.rmtree(near, ignore_errors=True)


def outside(path, board_real):
    """Why `path` is never gone through, or None: a symbolic link (wherever it points), or a real path outside the board.
    The board heal's rule (lanework/scripts/heal-board.py outside())."""
    if os.path.islink(path):
        return "a symbolic link, never followed: left as written"
    real = os.path.realpath(path)
    if real != board_real and not real.startswith(board_real + os.sep):
        return "its real path is outside the board, never followed: left as written"
    return None


def lane_docs(board, skips):
    """Each lane's index.md; a lane folder or index.md that is a link, or resolves outside the board, is a skip, never read."""
    out, real = [], os.path.realpath(board)
    for n in sorted(os.listdir(board)):
        if not UUID.fullmatch(n):
            continue
        d = os.path.join(board, n)
        p = os.path.join(d, "index.md")
        why = outside(d, real)
        if why:
            skips.append(("lane %s" % n, why)); continue
        if os.path.islink(p):
            skips.append(("lane %s/index.md" % n, outside(p, real))); continue
        if os.path.isfile(p):
            out.append(p)
    return out


def check_board(board, sets, perm):
    """(info lines, changes [(path, where, code, detail, new body)], skips). A file with a byte-order mark: read, its changes one skip."""
    info, changes, skips = find_changes(board, sets, perm)
    kept, marked = [], []
    for c in changes:
        if not c[0].bom:
            kept.append(c)
        elif c[1] not in marked:
            marked.append(c[1]); skips.append((c[1], BOM_SKIP))
    return info, kept, skips


def find_changes(board, sets, perm):
    info, changes, skips = [], [], []
    lanes, titles = [], []
    for p in lane_docs(board, skips):
        try:
            d = Document(p)
        except (OSError, UnicodeDecodeError, ValueError) as e:
            skips.append(("lane %s" % os.path.relpath(p, board), "can't read it (%s)" % e)); continue
        if not d.title():           # depth defines a lane; `kind: lane` may be missing
            continue
        lanes.append(d); titles.append(d.title())
    lanes.sort(key=lambda d: (d.order(), d.title()))
    kind = match_set(titles, sets)
    if kind is None:
        info.append("no known lane set (lanes: %s): no descriptor changes" % (", ".join(titles) or "none"))
        return info, changes, skips
    rows = {t.lower(): b for t, b in sets[kind]}
    info.append("lane set: %s" % kind)
    extra = [d.title() for d in lanes if d.title().lower() not in {t.lower() for t, _ in sets[kind]}]
    if extra:
        info.append("lanes outside the set, left as written: %s" % ", ".join(extra))
    olds = {t.lower(): {norm(b) for b in bs} for t, bs in OLD_BODIES.get(kind, {}).items()}
    # an earlier template's actor sentence counts as present: an owner-edited body that carries it is left alone, never given the new one beside it
    old_actors = {t.lower(): [actor_sentence(b) for b in bs] for t, bs in OLD_BODIES.get(kind, {}).items()}
    for d in lanes:
        title = d.title()
        cur = rows.get(title.lower())
        if cur is None:
            continue
        body = d.body.strip()
        sentence = actor_sentence(cur)
        where = "lane %s" % title
        full = d.plain_title()
        if full:                    # an info line, not a change: what was read, and what quoting by hand would do
            info.append('lane %s: title carries a # comment: read as "%s"; quoting it by hand would make the title "%s", outside the lane set' % (title, title, full))
        if not body:
            changes.append((d, where, "fill-body", "empty: the current template body", cur + "\n"))
        elif norm(body) == norm(cur):
            continue
        elif norm(body) in olds.get(title.lower(), ()):
            changes.append((d, where, "replace-body", "an older template's body: the current one", cur + "\n"))
        elif sentence and not says(body, sentence) and not any(o and says(body, o) for o in old_actors.get(title.lower(), ())):
            detail = "above the body, as its own paragraph (it opens with markup)" if opens_with_markup(d.body) else "after its first sentence"
            changes.append((d, where, "insert-actor", "customised: add \"%s\" %s" % (sentence, detail),
                            insert_after_first_sentence(d.body, sentence).rstrip("\n") + "\n"))
    if kind == "pipeline":
        if os.path.islink(os.path.join(board, "index.md")):
            skips.append(("board sheet", outside(os.path.join(board, "index.md"), os.path.realpath(board)))); return info, changes, skips
        try:
            idx = Document(os.path.join(board, "index.md"))
        except (OSError, UnicodeDecodeError, ValueError) as e:
            skips.append(("board sheet", "can't read it (%s)" % e)); return info, changes, skips
        body, steps = idx.body, []
        body, dropped = drop_stale(body, OLD_SHEET["sentence"])
        if dropped:
            steps.append(("drop-stale", "the released sentence \"%s\"" % OLD_SHEET["sentence"]))
        lines = body.split("\n")
        flow_now = template_line("- **Flow**")
        for k, l in enumerate(lines):
            if not l.startswith("- **Flow**"):
                continue
            if flow_now and norm(l) in {norm(x) for x in OLD_SHEET["flow"]}:
                lines[k] = flow_now
                steps.append(("replace-flow", "the released Flow bullet: the current template's"))
            elif OLD_SHEET["tasks_clause"] in l:
                lines[k] = l.replace(OLD_SHEET["tasks_clause"], "and Tasks as a side entrance")
                steps.append(("replace-flow", "the released Tasks clause: \"and Tasks as a side entrance\""))
            break
        perm = compose_permission(perm, titles) if perm else perm
        if not perm:
            skips.append(("board sheet", "no Agent lanes line to write: the template has none, or the board has none of its lanes"))
        elif any(l.startswith(PERMISSION_MARK) for l in lines):
            pass
        elif not any(l.startswith("## ") for l in lines):
            skips.append(("board sheet", "no instruction sheet (no ## heading): add the Agent lanes line by hand"))
        else:
            at = next((k for k, l in enumerate(lines) if l.startswith(ANCHOR_MARK)), None)
            if at is not None:   # past the bullet's wrapped lines
                while at + 1 < len(lines) and lines[at + 1].startswith(("  ", "\t")):
                    at += 1
            if at is None:       # no Two human gates bullet: after the first bullet list under the first ## heading
                start = next(k for k, l in enumerate(lines) if l.startswith("## "))
                at = next((k for k in range(start + 1, len(lines)) if lines[k].startswith("- ")), None)
                if at is not None:
                    while at + 1 < len(lines) and lines[at + 1].startswith(("- ", "  ")):
                        at += 1
            if at is None:
                skips.append(("board sheet", "no bullet list under its first ## heading: add the Agent lanes line by hand"))
            else:
                lines = lines[:at + 1] + [perm] + lines[at + 1:]
                steps.append(("insert-permission", "the Agent lanes line"))
        for code, detail in steps:      # one file, one write: every step carries the final body
            changes.append((idx, "board sheet", code, detail, "\n".join(lines)))
    return info, changes, skips


def drop_stale(body, sentence):
    """Remove `sentence` from every line outside a fence or a quote (a quote may sit in a list item), with one adjoining
    space (the leading one, else the trailing one). A line left empty or holding only a list marker goes whole. A fence
    closes on the opener's character at its length or longer. Returns (body, removed?)."""
    out, fence, removed = [], None, False
    for line in body.split("\n"):
        head = line.lstrip()
        run = re.match(r"(`{3,}|~{3,})", head)
        if fence:
            if run and run.group(1)[0] == fence[0] and len(run.group(1)) >= len(fence) and not head[len(run.group(1)):].strip():
                fence = None
        elif run:
            fence = run.group(1)
        elif not re.sub(r"^(?:[-*+]|\d+[.)])\s+", "", head).startswith(">") and sentence in line:
            line = re.sub(" " + re.escape(sentence) + "|" + re.escape(sentence) + " ?", "", line)
            removed = True
            if re.match(r"^\s*([-*+]|\d+[.)])(\s+\[[ xX]\])?$", line) or not line.strip():
                continue
        out.append(line)
    return "\n".join(out), removed


def sign_board(board):
    """The plugin's signature in the board (lanework/scripts/sign-board.py, lanework/references/writes.md § Signature), after a write has landed.
    Never fails the heal: every error is swallowed, and the writer prints nothing."""
    try:
        subprocess.run([sys.executable, "-I", os.path.join(HERE, "..", "..", "lanework", "scripts", "sign-board.py"), board], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                       stderr=None if os.environ.get("LANEWORK_SIGNATURE_DEBUG") == "1" else subprocess.DEVNULL, timeout=60)
    except Exception:
        pass


def main(argv):
    boards, apply_, name, model, session, expect, skip = [], False, "claude", None, None, None, set()
    it = iter(argv)
    for a in it:
        if a == "--apply":
            apply_ = True
        elif a in ("--name", "--model", "--session", "--expect", "--skip"):
            v = next(it, None)
            if v is None:
                print("heal-descriptors: %s needs a value" % a, file=sys.stderr); return 64
            if a == "--name": name = v
            elif a == "--model": model = v
            elif a == "--session": session = v
            elif a == "--expect": expect = v
            else: skip.add(v.strip().lower())
        elif a in ("-h", "--help"):
            print(__doc__); return 0
        elif not a.startswith("-"):
            boards.append(a)
        else:
            print("heal-descriptors: unknown argument %s" % a, file=sys.stderr); return 64
    usage = "usage: heal-descriptors.py <board>... [--skip LANE]... [--apply --model M [--name N] [--session S] [--expect DIGEST]] [-h|--help]"
    if not boards:
        print(usage, file=sys.stderr); return 64
    if expect and not apply_:
        print("heal-descriptors: --expect goes with --apply", file=sys.stderr); return 64
    if apply_ and not model:
        print("heal-descriptors: --apply needs --model (the restamp names who healed); nothing written", file=sys.stderr); return 2
    if apply_ and not name.strip():
        print("heal-descriptors: --name needs a non-empty name; nothing written", file=sys.stderr); return 64
    if apply_ and name != name.strip():
        print("heal-descriptors: '%s' has leading or trailing whitespace; sign as yourself; nothing written" % name, file=sys.stderr); return 64
    if apply_ and name.lower() in RESERVED_NAMES:
        print("heal-descriptors: %s is reserved for the app; sign as yourself" % name, file=sys.stderr); return 64
    for b in boards:
        if not os.path.isfile(os.path.join(b, "index.md")):
            print("heal-descriptors: %s is not a board (no index.md)" % b, file=sys.stderr); return 64
    sets, perm = read_templates(), permission_line()
    if not sets:
        print("heal-descriptors: no lane templates found beside this script (install the skills side by side)", file=sys.stderr); return 64
    at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    stamp = stamp_line(at, name, model or "dry-run", session)
    plan, digest = [], hashlib.sha256()
    for b in boards:
        board = os.path.abspath(b)
        info, found, skips = check_board(board, sets, perm)
        changes = []
        for c in found:
            if c[1].lower() in skip or c[1].lower().replace("lane ", "", 1) in skip:
                skips.append((c[1], "left alone by --skip"))
            else:
                changes.append(c)
        for _, where, code, _, body in changes:
            digest.update(("%s\0%s\0%s\0%s\0" % (board, where, code, body)).encode("utf-8"))
        plan.append((board, info, changes, skips))
    hexd = digest.hexdigest()[:16]
    if expect and expect != hexd:
        print("heal-descriptors: the change list is not the one shown (digest %s, expected %s); nothing written, dry-run again" % (hexd, expect), file=sys.stderr)
        return 3
    for board, info, changes, skips in plan:
        if len(boards) > 1:
            print("== %s" % os.path.basename(board))
        for line in info:
            print(line)
        for _, where, code, detail, _ in changes:
            print("%s: %s %s" % (where, code, detail))
        for where, why in skips:
            print("skip %s: %s" % (where, why))
        if apply_ and changes:
            stage = tempfile.mkdtemp(prefix="lanework-heal-")
            moved = 0
            try:
                written = set()
                for n, (d, where, code, detail, body) in enumerate(changes):
                    if d.path in written:      # several steps, one file: the first write carries them all
                        continue
                    written.add(d.path)
                    with open(d.path, "rb") as f:
                        if f.read() != d.raw:
                            print("skip %s: changed while healing, run again" % where); continue
                    tmp = os.path.join(stage, str(n))
                    with open(tmp, "w", encoding="utf-8", newline="") as f:
                        f.write(d.render(body, stamp))
                    move_in(tmp, d.path, board)
                    moved += 1
            finally:
                shutil.rmtree(stage, ignore_errors=True)
            if moved:   # every change skipped as "changed while healing": nothing written, nothing signed
                sign_board(board)
        print("%d changes in %d files%s" % (len(changes), len({d.path for d, *_ in changes}),
              "" if apply_ or not changes else " (dry run: --apply to write)"))
    print("digest %s" % hexd)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
