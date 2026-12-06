#!/usr/bin/env python3
"""migrate-asks.py: convert a board's old-style question comments to the `ask` frontmatter key.

usage: migrate-asks.py <board> [--dry-run] [--force]

Python 3, standard library only. See ../references/rules.md for the rules; the header here is the short form.

Reads every live comment (<lane>/<card>/comments/<uuid>/index.md; any dot folder, `.trash/` included, is skipped; a symlinked
lane, card, comments or comment folder, or a symlinked index.md, is never followed: a `skip` line) and, for one
with no `ask` key, reads its body as the app read it before the key existed (a port of AskShape.read(_:), read(_:addressedTo:),
parseOption, isOptionLabel, labelSplit, tailPrefixes, and MentionGrammar.tokens/codeExclusionRanges). When it was a question,
adds `ask` as new lines at the end of the frontmatter and removes the option lines, the `Options:` line and the opening handles
from the body. Nothing else changes, byte for byte: no stamp, no other line, CRLF kept as it is; a BOM file is a skip. Cards are read for
`waiting` only. Each file is written whole to a temp file in its own folder, then renamed over it.

Output: the board as given (`board <path>`), then one line per comment converted (`convert <path>: <what>`) or skipped (`skip <path>: <why>`), paths relative to the board,
then `converted N, skipped M` (`would convert N, skipped M` under --dry-run). A comment that is no question, one already
carrying `ask`, and an old question to a named handle that nothing points at are left alone and not printed.
Exit 0: the run completed (nothing to do included). Exit 1: refused or an error, nothing written on a refusal. Usage errors exit 2.
Refusals: not a board (no index.md); the board's guide line is below lanework/scripts/lib.sh GUIDE_FLOOR (read through lib.sh
guide_version, so the number lives there; no guide file passes, a guide file with no readable number is refused; no override: open the board once in the current app);
lib.sh cannot be read, lacks guide_version or guide_absent, or gives an impossible verdict (a broken install: its own message, no word of the app); the board is in a
git repo and a comment it would rewrite has uncommitted changes (--force overrides). A dry run never refuses: it prints its plan and notes
the guide or the dirty files on stderr and exits 0.
"""
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import unicodedata

USAGE = "migrate-asks.py <board> [--dry-run] [--force]"

# ---------------------------------------------------------------- the old reading (AskShape.swift, MentionGrammar.swift)

TAIL_PREFIXES = ("Why now:", "If no answer:", "Context:")
MAX_LABEL = 24
ANYONE = "anyone"


def is_space(ch):
    """Swift CharacterSet.whitespaces: tab and the Unicode space separators (Zs)."""
    return ch == "\t" or unicodedata.category(ch) == "Zs"


def trim(s):
    a, b = 0, len(s)
    while a < b and is_space(s[a]):
        a += 1
    while b > a and is_space(s[b - 1]):
        b -= 1
    return s[a:b]


def is_blank(s):
    return trim(s) == ""


def fold(handle):
    return handle.lower()


def is_handle_char(ch):
    return ch.isalpha() or ch.isnumeric() or ch == "-" or ch == "_"


def code_exclusions(text):
    """Ranges (start, end) of fenced blocks and inline backtick spans, as MentionGrammar.codeExclusionRanges."""
    ranges = []
    fence = None
    pos = 0
    while pos <= len(text):
        nl = text.find("\n", pos)
        end = len(text) if nl < 0 else nl
        if text[pos:end].lstrip(" \t").startswith("```"):
            if fence is not None:
                ranges.append((fence, end + 1 if end < len(text) else end))
                fence = None
            else:
                fence = pos
        if end >= len(text):
            break
        pos = end + 1
    if fence is not None:
        ranges.append((fence, len(text)))
    span = None
    for i, ch in enumerate(text):
        if ch != "`" or any(a <= i < b for a, b in ranges):
            continue
        if span is not None:
            ranges.append((span, i + 1))
            span = None
        else:
            span = i
    return ranges


def mention_tokens(text):
    """Every @handle in text, left to right, as (start, end, handle); not inside code, not against a handle character."""
    ex = code_exclusions(text)
    out = []
    prev = None
    for i, ch in enumerate(text):
        before, prev = prev, ch
        if ch != "@" or (before is not None and is_handle_char(before)):
            continue
        if any(a <= i < b for a, b in ex):
            continue
        j = i + 1
        while j < len(text) and is_handle_char(text[j]):
            j += 1
        if j > i + 1:
            out.append((i, j, text[i + 1:j]))
    return out


# The exception list of UAX #29's SpacingMark rule: 31 spacing marks (Mc) that join nothing, so each counts as a character of its own
# (Myanmar, Tai Tham, Cham, Ahom).
NOT_SPACING_MARKS = {chr(c) for a, b in ((0x102B, 0x102C), (0x1038, 0x1038), (0x1062, 0x1064), (0x1067, 0x106D), (0x1083, 0x1083),
                                         (0x1087, 0x108C), (0x108F, 0x108F), (0x109A, 0x109C), (0x1A61, 0x1A61), (0x1A63, 0x1A64),
                                         (0xAA7B, 0xAA7B), (0xAA7D, 0xAA7D), (0x11720, 0x11721))
                     for c in range(a, b + 1)}


def extends(c):
    """True for a code point that clusters with the one before it (grapheme Extend and SpacingMark, as Swift applies them): a mark
    other than UAX #29's SpacingMark exceptions (NOT_SPACING_MARKS), ZWNJ, ZWJ, half-width voiced marks, Thai and Lao sara am, an
    emoji modifier, a tag character. Exact ranges: a wide rule would also catch `A-b`."""
    return (unicodedata.category(c).startswith("M") and c not in NOT_SPACING_MARKS or c in "\u200c\u200d\uff9e\uff9f\u0e33\u0eb3"
            or "\U0001f3fb" <= c <= "\U0001f3ff" or "\U000e0020" <= c <= "\U000e007f")


def label_len(label):
    """Swift counts Characters (grapheme clusters); code points that extend the one before (extends) are the part that matters here."""
    return sum(1 for c in label if not extends(c))


def joins_first(label):
    """True when the label's second code point joins its first into one grapheme (extends): the old app's `first.isASCII` saw that
    cluster, not the ASCII letter."""
    return len(label) >= 2 and extends(label[1])


def is_option_label(label):
    if not label or not (label[0].isascii() and label[0].isalpha()) or joins_first(label):
        return False
    return label_len(label) <= MAX_LABEL and ":" not in label


# Prepend letters of category Lo: each joins the character after it (U+0D4E, U+111C2, U+111C3, U+113D1, U+1193F, U+11941,
# U+11A84 to U+11A89, U+11D46, U+11F02). The Cf prepend characters are caught by category.
PREPEND_LO = set("\u0d4e\U000111c2\U000111c3\U000113d1\U0001193f\U00011941\U00011d46\U00011f02") | {chr(c) for c in range(0x11A84, 0x11A8A)}


def inexact(label):
    """True when this script's count of the label may differ from the old app's grapheme count: a non-ASCII code point in Cc, Cf, Co,
    Cs, Cn, Sk or So, a Hangul jamo, a prepend letter of category Lo (PREPEND_LO: U+0D4E, U+111C2, U+111C3, U+113D1,
    U+1193F, U+11941, U+11A84 to U+11A89, U+11D46, U+11F02), or one extends() accepts, a
    virama among them. Precomposed letters and digits count exactly."""
    for c in label:
        if c.isascii():
            continue
        if (unicodedata.category(c) in ("Cc", "Cf", "Co", "Cs", "Cn", "Sk", "So")
                or "\u1100" <= c <= "\u11ff" or "\ua960" <= c <= "\ua97f" or "\ud7b0" <= c <= "\ud7ff" or c in PREPEND_LO
                or extends(c)):
            return True
    return False


def doubtful_label(label):
    """A non-ASCII label that only fails on length by this script's count, and whose count may differ (inexact): the old app counted
    clusters, so it may have been an option."""
    return (bool(label) and label[0].isascii() and label[0].isalpha() and not joins_first(label) and ":" not in label
            and not label.isascii() and label_len(label) > MAX_LABEL and inexact(label))


def parse_option(line):
    """`<ws>- <label>: <text>` on one physical line: (label, text), or ("doubtful", label) for an option-shaped line whose label may
    have been one to the old app (doubtful_label), or None."""
    rest = line.lstrip(" \t")
    if not rest.startswith("- "):
        return None
    rest = rest[2:]
    k = rest.find(": ")
    if k < 0:
        return None
    label, text = rest[:k], rest[k + 2:]
    if text != "" and doubtful_label(label):
        return "doubtful", label
    if not is_option_label(label) or text == "":
        return None
    return label, text


def read_old(lines):
    """Port of the old readers over the body split on "\\n" alone, so a CR stays on its line as in the app. Returns None when
    there is no non-blank line, else a dict: first (index), opening (the contiguous opening mention tokens), options
    [(index, label, text)], doubtful (indexes of option-shaped lines with a doubtful label), markers (indexes of `Options:` lines above the first option), question (any old reading),
    strong (a reading other than the bare question mark)."""
    i = 0
    while i < len(lines) and is_blank(lines[i]):
        i += 1
    if i >= len(lines):
        return None
    first = lines[i]
    toks = mention_tokens(first)
    opening, cur = [], 0
    for t in toks:
        if first[cur:t[0]].strip(" \t") != "":
            break
        opening.append(t)
        cur = t[1]
    anyone_anywhere = any(fold(t[2]) == ANYONE for t in toks)
    strong = bool(opening) or anyone_anywhere
    reads_as_question = strong or "?" in first
    options, markers, doubtful = [], [], []
    j = i + 1
    while j < len(lines):
        line = lines[j]
        t = trim(line)
        if any(t.startswith(p) for p in TAIL_PREFIXES):
            break
        opt = parse_option(line)
        if opt and opt[0] == "doubtful":
            doubtful.append(j)
        elif opt:
            options.append((j, opt[0], opt[1]))
        elif not options and t == "Options:":
            markers.append(j)
            reads_as_question = strong = True
        j += 1
    return {"first": i, "opening": opening, "options": options, "doubtful": doubtful, "markers": markers, "question": reads_as_question, "strong": strong}


# ---------------------------------------------------------------- the new form

WORDS = {"yes", "no", "true", "false", "on", "off", "null", "y", "n"}


def quote(s):
    """A double-quoted YAML string: JSON escaping, plus \\u for the characters YAML will not take raw."""
    out = json.dumps(s, ensure_ascii=False)
    return re.sub("[\x7f-\x9f  ﻿￾￿]", lambda m: "\\u%04x" % ord(m.group()), out)


def plain_or_quoted(s, pattern):
    """A bare scalar only when it cannot be read as anything but a string."""
    return s if re.fullmatch(pattern, s) and s.lower() not in WORDS else quote(s)


def ask_lines(handles, options):
    if len(handles) == 1:
        f = "for: " + plain_or_quoted(handles[0], r"[A-Za-z][A-Za-z0-9_-]*")
    else:
        f = "for: [" + ", ".join(plain_or_quoted(h, r"[A-Za-z][A-Za-z0-9_-]*") for h in handles) + "]"
    out = ["ask:", "  " + f]
    if options:
        out.append("  options:")
        for label, text in options:
            out.append("    - {label: %s, text: %s}" % (plain_or_quoted(label, r"[A-Za-z][A-Za-z0-9_ -]*"), quote(text)))
    return out


# ---------------------------------------------------------------- one comment

def drop_bom(text):
    """A board document's text with a leading UTF-8 byte-order mark dropped: a read goes through the mark (a write never does: convert)."""
    return text[1:] if text.startswith("\ufeff") else text


def waiting_comment(card_path):
    """The uuid of the card's `waiting.comment`, lower-cased, or None. A marked card is read through."""
    try:
        with open(card_path, "rb") as fh:
            text = fh.read().decode("utf-8")
    except (OSError, UnicodeDecodeError):
        return None
    lines = drop_bom(text).replace("\r", "").split("\n")
    if not lines or lines[0].rstrip() != "---":
        return None
    seg, on = [], False
    for ln in lines[1:]:
        if ln.rstrip() == "---":
            break
        if re.match(r"waiting\s*:", ln):
            on = True
            seg.append(ln)
        elif on and (ln[:1] in (" ", "\t") or ln.startswith("- ")):
            seg.append(ln)
        else:
            on = False
    m = re.search(r"""comment\s*:\s*["']?([0-9A-Fa-f-]{36})""", "\n".join(seg))
    return m.group(1).lower() if m else None


class Skip(Exception):
    pass


def convert(raw, comment_uuid, waiting):
    """(new bytes, what) for a comment to convert, None to leave it alone, or raises Skip(reason)."""
    if raw.startswith(b"\xef\xbb\xbf"):
        raise Skip("has a byte-order mark: the validator fails the file; heal the board, or where the heal leaves the file, save it as UTF-8 without the mark")
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError:
        raise Skip("not UTF-8")
    parts = text.split("\n")
    if parts[0].rstrip() != "---":
        raise Skip("no frontmatter")
    close = next((n for n in range(1, len(parts)) if parts[n].rstrip() == "---"), None)
    if close is None:
        raise Skip("frontmatter never closes")
    if any(re.match(r"""["']?ask["']?\s*:""", p) for p in parts[1:close]):
        return None
    body_raw = parts[close + 1:]
    lines = body_raw   # a CR stays on its line: what is blank, `Options:` or option text is decided with it, as the app did
    old = read_old(lines)
    if old is None:
        return None
    opening, options = old["opening"], old["options"]
    if old["question"] and old["doubtful"] and len(options) + len(old["doubtful"]) >= 2:
        raise Skip("an option label the old app may have counted differently: fix by hand")
    handles = list(dict.fromkeys(fold(t[2]) for t in opening))
    anyone = ANYONE in handles
    if len(options) >= 2 and old["question"]:
        if not old["strong"]:
            raise Skip("reads as a question by its question mark alone: check by hand")
        labels = [o[1].strip().lower() for o in options]
        if len(set(labels)) != len(labels):
            raise Skip("two options share a label (ignoring case): fix by hand")
        kept = [(o[1].strip(), o[2][:-1] if o[2].endswith("\r") else o[2]) for o in options]
        if any("\r" in x for pair in kept for x in pair):
            raise Skip("a CR inside an option line: fix by hand")
        if any(t == "" for _, t in kept):
            raise Skip("an option's text is empty once its line ending is removed: fix by hand")
        drop = {o[0] for o in options} | set(old["markers"])
        what = "ask with %d options for %s" % (len(kept), ", ".join(handles) or ANYONE)
    else:
        kept, drop = [], set()
        if not opening:
            return None
        if not anyone and waiting != comment_uuid:
            return None
        what = "ask with no options for %s" % (ANYONE if anyone else ", ".join(handles))
    for_list = [ANYONE] if (anyone or not handles) else handles
    codes = ASK_PROBLEMS({"for": for_list[0] if len(for_list) == 1 else for_list,
                          "options": [{"label": l, "text": t} for l, t in kept]})
    if codes:
        raise Skip("the key would be malformed (%s): fix by hand" % ", ".join(dict.fromkeys(c[0] for c in codes)))
    new_lines = ask_lines(for_list, kept)

    # body: the opening handles leave line 1, the options and the Options: lines go, a doubled blank collapses
    out, cleaned = [], False
    for n, p in enumerate(body_raw):
        if n == old["first"] and opening:
            s = lines[n]
            cr = s.endswith("\r")
            rest = (s[:-1] if cr else s)[opening[-1][1]:]
            if rest[:1] in (":", ","):
                rest = rest[1:]
            res = rest.lstrip(" \t")
            if res == "":
                cleaned = True
                continue
            p = res + ("\r" if cr else "")
        elif n in drop:
            cleaned = True
            continue
        elif cleaned and is_blank(lines[n].rstrip("\r")) and out and is_blank(out[-1].rstrip("\r")):
            cleaned = False
            continue
        cleaned = False
        out.append(p)
    eol = "\r\n" if parts[close - 1].endswith("\r") and close > 1 else "\n"
    fm = parts[:close] + [l + ("\r" if eol == "\r\n" else "") for l in new_lines]
    new = "\n".join(fm + [parts[close]] + out)
    return new.encode("utf-8"), what


# ---------------------------------------------------------------- the board

def live_comments(board):
    """Yields ("comment", index.md path, uuid, its card's index.md path) and ("link", path) for a symlinked folder or index.md met on
    the way, in a fixed order. Dot folders are never entered; a link is never followed, nor anything whose real path leaves the board."""
    real = os.path.realpath(board)

    def inside(p):
        r = os.path.realpath(p)
        return r == real or r.startswith(real + os.sep)

    def dirs(p):
        """(path, is_link) of each folder under p, a dir-pointing link included; the caller does not descend a link."""
        try:
            names = sorted(os.listdir(p))
        except OSError:
            return
        for d in names:
            full = os.path.join(p, d)
            if d.startswith("."):
                continue
            if os.path.islink(full) and not os.path.exists(full):
                yield d, full, True   # a broken link: reported, never followed
                continue
            if not os.path.isdir(full):
                continue
            yield d, full, os.path.islink(full) or not inside(full)

    for lane, lp, bad in dirs(board):
        if bad:
            yield ("link", lp)
            continue
        for card, cp, bad in dirs(lp):
            if bad:
                yield ("link", cp)
                continue
            comments = os.path.join(cp, "comments")
            if os.path.islink(comments) or (os.path.isdir(comments) and not inside(comments)):
                yield ("link", comments)
                continue
            for c, dp, bad in dirs(comments):
                if bad:
                    yield ("link", dp)
                    continue
                f = os.path.join(dp, "index.md")
                if os.path.islink(f) or (os.path.isfile(f) and not inside(f)):
                    yield ("link", f)
                elif os.path.isfile(f):
                    yield ("comment", f, c.lower(), os.path.join(cp, "index.md"))


def dirty_files(board, paths):
    """Paths with uncommitted changes (modified, staged or untracked), when the board is in a git repo; [] when it is not."""
    try:
        r = subprocess.run(["git", "-C", board, "rev-parse", "--is-inside-work-tree"], capture_output=True, text=True)
    except OSError:
        return []
    if r.returncode != 0 or r.stdout.strip() != "true":
        return []
    bad = []
    for i in range(0, len(paths), 100):
        chunk = paths[i:i + 100]
        r = subprocess.run(["git", "--literal-pathspecs", "-C", board, "status", "--porcelain", "-z", "--untracked-files=all", "--"] + chunk,
                           capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError("git status failed: %s" % r.stderr.strip())
        for ent in r.stdout.split("\0"):
            if ent:
                bad.append(ent[3:])
    return bad


def write_atomic(path, data):
    d = os.path.dirname(path)
    fd, tmp = tempfile.mkstemp(prefix=".migrate-", dir=d)
    try:
        with os.fdopen(fd, "wb") as fh:
            fh.write(data)
        os.chmod(tmp, os.stat(path).st_mode & 0o7777)
        os.replace(tmp, path)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


ASK_KEY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "work", "scripts", "ask-key.py")
ASK_PROBLEMS = None


def load_ask_problems():
    """`ask_problems` from work/scripts/ask-key.py, the one copy of the rule for a well-formed key, loaded by path; None when it cannot be."""
    sys.dont_write_bytecode = True   # no __pycache__ in work's folder
    try:
        spec = importlib.util.spec_from_file_location("ask_key", ASK_KEY)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        return mod.ask_problems
    except (OSError, ImportError, AttributeError, SyntaxError):
        return None


LIB = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "lanework", "scripts", "lib.sh")


def below_gate(board):
    """None when the board passes the ask-key gate (lib.sh GUIDE_FLOOR, or no guide file), else which fault: ("lib",) lib.sh cannot be read or
    sourced, lacks guide_version or guide_absent (one `type` call each: with two names bash 3.2 answers for either), or answers "below" with a number that is not below the
    gate (the gate's own functions are broken; a guide stamped twice is no such case: it has no one number); or the shell cannot start;
    ("nonum", gate) the guide has no readable number, ("below", number, gate) the board is below the gate. Asks lib.sh so the number is not
    copied here; what lib.sh prints to stdout while it is sourced is discarded, so it changes no verdict. A gate that cannot be checked writes nothing."""
    sh = ('. "$1" >/dev/null || exit 3; type guide_version >/dev/null 2>&1 || exit 3; type guide_absent >/dev/null 2>&1 || exit 3; '
          'case "${GUIDE_FLOOR:-}" in ""|*[!0-9]*) exit 3 ;; esac; v=$(guide_version "$2"); case "$v" in "") ! guide_absent "$2" || exit 0 ;; *[!0-9]*) ;; *) [ "$v" -lt "$GUIDE_FLOOR" ] || exit 0 ;; esac; '
          'printf "%s\\n%s" "$v" "$GUIDE_FLOOR"; exit 1')
    try:
        r = subprocess.run(["bash", "-c", sh, "_", LIB, board], capture_output=True, text=True)
    except OSError:
        return ("lib",)
    if r.returncode == 0:
        return None
    parts = r.stdout.split("\n")
    if r.returncode != 1 or not parts[-1].isdigit():
        return ("lib",)
    if len(parts) == 2 and parts[0].isdigit():
        return ("below", parts[0], parts[1]) if int(parts[0]) < int(parts[1]) else ("lib",)
    return ("nonum", parts[-1])


def main(argv):
    args = argv[1:]
    dry = force = False
    board = None
    for a in args:
        if a == "--dry-run":
            dry = True
        elif a == "--force":
            force = True
        elif a.startswith("-") or board is not None:
            print("migrate-asks.py: unknown argument: %s\nusage: %s" % (a, USAGE), file=sys.stderr)
            return 2
        else:
            board = a
    if board is None:
        print("usage: " + USAGE, file=sys.stderr)
        return 2
    global ASK_PROBLEMS
    ASK_PROBLEMS = load_ask_problems()
    if ASK_PROBLEMS is None:
        print("migrate-asks.py: cannot load work/scripts/ask-key.py (skills are installed side by side): %s" % os.path.normpath(ASK_KEY), file=sys.stderr)
        return 1
    shown = board
    board = os.path.abspath(board)
    if not os.path.isfile(os.path.join(board, "index.md")):
        print("migrate-asks.py: not a board: %s" % board, file=sys.stderr)
        return 1

    gate = below_gate(board)
    if gate:
        if gate[0] == "lib":
            msg = "migrate-asks.py: cannot read lanework/scripts/lib.sh (skills are installed side by side): %s" % os.path.normpath(LIB)
        elif gate[0] == "nonum":
            msg = ("migrate-asks.py: this board's guide has no readable version number, so the gate (%s, the first with the `ask` key) cannot be checked: "
                   "open the board once in the current Lanework app, which rewrites the guide" % gate[1])
        else:
            msg = ("migrate-asks.py: this board's guide line is %s, below %s, the first with the `ask` key (older builds draw no buttons for it): "
                   "open the board once in the current Lanework app, which rewrites the guide" % gate[1:])
        if not dry:
            print(msg + "; nothing written", file=sys.stderr)
            return 1
        print(msg + "; applying would refuse", file=sys.stderr)

    plan, skips, errors = [], [], 0
    waits = {}
    for ent in live_comments(board):
        if ent[0] == "link":
            skips.append((os.path.relpath(ent[1], board), "symlink: not followed, left alone"))
            continue
        _, f, uuid, card = ent
        rel = os.path.relpath(f, board)
        try:
            with open(f, "rb") as fh:
                raw = fh.read()
        except OSError as e:
            skips.append((rel, "unreadable: %s" % e.strerror))
            continue
        if card not in waits:
            waits[card] = waiting_comment(card)
        try:
            res = convert(raw, uuid, waits[card])
        except Skip as s:
            skips.append((rel, str(s)))
            continue
        if res is not None and res[0] != raw:
            plan.append((f, rel, res[0], res[1]))

    try:
        bad = dirty_files(board, [p[0] for p in plan])
    except RuntimeError as e:
        print("migrate-asks.py: %s" % e, file=sys.stderr)
        return 1
    if bad and not force:
        if dry:
            print("migrate-asks.py: note: %d comment(s) to rewrite have uncommitted changes; applying would refuse without --force" % len(bad), file=sys.stderr)
        else:
            print("migrate-asks.py: refused, nothing written: uncommitted changes in files it would rewrite (commit them, or pass --force):", file=sys.stderr)
            for b in bad:
                print("  " + b, file=sys.stderr)
            return 1

    done = 0
    print("board %s" % shown)
    rows = [("convert", rel, what, f, data) for f, rel, data, what in plan] + [("skip", rel, why, None, None) for rel, why in skips]
    for kind, rel, what, f, data in sorted(rows, key=lambda r: r[1]):
        if kind == "convert" and not dry:
            try:
                write_atomic(f, data)
            except OSError as e:
                print("error %s: %s" % (rel, e.strerror or e), file=sys.stderr)
                errors += 1
                continue
        if kind == "convert":
            done += 1
        print("%s %s: %s" % (kind, rel, what))
    print("%s %d, skipped %d" % ("would convert" if dry else "converted", done, len(skips)))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
