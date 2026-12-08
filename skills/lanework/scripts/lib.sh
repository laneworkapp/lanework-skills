#!/bin/bash
# lib.sh: board helpers shared by every skill's scripts. Source it; never run it.
# From a sibling skill: . "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# flat_str <s>: a title on one line: each CRLF, CR and LF becomes one space. Markdown headings use it as is.
flat_str() { local s="${1//$'\r\n'/ }"; s="${s//$'\n'/ }"; printf '%s' "${s//$'\r'/ }"; }

# title_str <s>: a title's text for use inside double quotes (no outer quotes, so a prefix like "Q3: " can precede it): flat_str, then
# frontmatter.py's quote (the one quoting function: backslash and quote escaped, a control character an escape). Every title a script
# writes goes through it. A title that is not UTF-8 prints nothing and returns 1: a script checks its title with input_free first.
title_str() { local s; s="$(flat_str "$1")"; s=$(python3 -I -B "$LIB_DIR/frontmatter.py" quote "$s") || return 1; s=${s#\"}; printf '%s' "${s%\"}"; }

# merge_kinds <list> <have> <new>: a repeated --labels. Appends <new>'s kinds to <list> (comma list; <have> non-empty once a --labels was given),
# skipping a kind an earlier flag already named. An empty name is kept, so found-board.sh rejects it.
merge_kinds() {
  local out="$1" have="$2" rest="$3," k
  while [ -n "$rest" ]; do
    k="${rest%%,*}"; rest="${rest#*,}"
    if [ -n "$k" ]; then case ",$1," in *",$k,"*) continue ;; esac; fi
    if [ -n "$have" ]; then out="$out,$k"; else out="$k"; have=1; fi
  done
  printf '%s' "$out"
}

# require_model <script> <usage>: MODEL from --model, else CLAUDE_MODEL; exit 2 with the usage line when neither. Never stamps a guess.
require_model() {
  MODEL="${MODEL:-${CLAUDE_MODEL:-}}"
  [ -n "$MODEL" ] || { printf '%s: no model: pass --model <your model> or set CLAUDE_MODEL\nusage: %s\n' "$1" "$2" >&2; exit 2; }
}

# need_value "$@": call as the first line of a flag's case arm; no second argument, or an empty one -> "<script>: <flag> needs a value", the usage, exit 2.
need_value() {
  [ $# -ge 2 ] && [ -n "$2" ] || { printf '%s: %s needs a value\nusage: %s\n' "$(basename "$0")" "$1" "${USAGE:-}" >&2; exit 2; }
}

# A board file that starts with a UTF-8 byte-order mark (EF BB BF): every reader reads through the mark; no script writes to the file but the heal.
# BOM_AWK: an awk rule spliced first into a reading program (awk "$BOM_AWK"'...'), ahead of any line-1 match: drops the mark from each
# file's line 1, alike under LC_ALL=C and a UTF-8 locale (index and length agree on the mark in both). A writer calls bom_free first instead.
BOM_AWK='FNR == 1 && index($0, "\357\273\277") == 1 { $0 = substr($0, length("\357\273\277") + 1) }
'
# nobom <file>: the file with a leading mark dropped, on stdout. Read it through <(nobom f), not a pipe: an awk's early exit would fail a pipefail pipeline with SIGPIPE.
nobom() { perl -pe 's/^\xEF\xBB\xBF// if $. == 1' "$1"; }
# has_bom <file>: 0 when the file starts with the mark.
has_bom() { [ "$(head -c 3 "$1" 2>/dev/null)" = $'\xef\xbb\xbf' ]; }
# bom_note <file>: the one refusal message, on stderr. bom_free <file>...: the guard ahead of a script's first write: bom_note and 1 for
# the first file that has the mark, else 0. Writing a new file beside a marked one (a comment under a marked card) is no write to it.
bom_note() { printf '%s: %s starts with a UTF-8 byte-order mark, which the validator fails: heal the board, or where the heal leaves the file, save it as UTF-8 without the mark, then run again; nothing written\n' "$(basename "$0")" "$1" >&2; }
bom_free() { local f; for f in "$@"; do if has_bom "$f"; then bom_note "$f"; return 1; fi; done; }

# fm_free <file>...: the writers' frontmatter gate, called after bom_free and the script's other refusals, before anything is written: the first
# file outside the written form (frontmatter.py) -> `<script>: <path>:<line>: <rule>: <the written form>; nothing written` on stderr and 1,
# else 0. A writer names the files it writes and the files it decides from (the board's and the lane's index.md where it reads them); a
# sibling it only scans is skipped and named by the reader (next_order, lane_by_title). A file that cannot be read is not named here.
fm_free() { fm_lib free "$@"; }

# input_free --file <path> [--as <name>]... | input_free <label> <value> [<label> <value>]...: the input gate, for what a script writes from
# its arguments (--as: the name the message gives a staged copy). The first body file or value that is not UTF-8 -> `<script>: <path>:<line>:
# not-utf8: every byte UTF-8; nothing written`
# (a value: `<script>: <label>: not-utf8: ...`) on stderr and 1. stamp_args_ok runs it on the stamp values; a script runs it on its
# body files and titles before it writes. Bytes below 0x80 alone are UTF-8: values and regular files with no other byte are passed here
# (ascii_args, ascii_files), with no Python start; any other byte, or a file that is not regular or that grep cannot read, goes to fm_lib input.
input_free() {
  if [ "${1:-}" = --file ]; then ascii_files "${@:2}" || fm_lib input "$@"
  else ascii_args "$@" || fm_lib input "$@"; fi
}
ascii_args() { local LC_ALL=C a; for a in "$@"; do case $a in *[$'\x80'-$'\xff']*) return 1 ;; esac; done; }
ascii_files() {   # the files of fm_lib input --file's arguments (a `--as <name>` after a file is its name), each regular and grep-read
  local hi seen="" rc; hi=$(printf '[\200-\377]')
  while [ $# -gt 0 ]; do
    if [ "$1" = --as ] && [ -n "$seen" ] && [ $# -gt 1 ]; then shift 2; continue; fi
    seen=1; [ -f "$1" ] || return 1
    rc=0; LC_ALL=C grep -q -e "$hi" -- "$1" 2>/dev/null || rc=$?; [ "$rc" = 1 ] || return 1
    shift
  done
}

# A CR anywhere in a file a script would restamp and append LF text to (resolve-ticket.sh, settle-question.sh) refuses it: the readers read a
# CRLF file, but such a write would mix line ends. label-card.sh keeps its own check. has_cr, cr_note, cr_free: has_bom, bom_note, bom_free's
# shapes, called where those are.
has_cr() { LC_ALL=C grep -q $'\r' "$1" 2>/dev/null; }
cr_note() { printf '%s: %s holds a carriage return (CRLF line endings), which this script does not rewrite: save it with LF line ends, then run again; nothing written\n' "$(basename "$0")" "$1" >&2; }
cr_free() { local f; for f in "$@"; do if has_cr "$f"; then cr_note "$f"; return 1; fi; done; }

# A card holding a byte that is not UTF-8 (anywhere, the body included) is a file the app and the validator (`not-utf8`) refuse, and an awk
# under a UTF-8 locale dies on it. post-ask.sh refuses it before it writes. has_non_utf8, utf8_note, utf8_free: has_bom, bom_note, bom_free's
# shapes. The test is Python's strict decode, the validator's own call: iconv passes a code point above U+10FFFF, Perl's utf8::decode a surrogate.
# has_non_utf8 <file>: 0 only when the file reads and does not decode.
has_non_utf8() { python3 -I -B -c 'import sys
try: data = open(sys.argv[1], "rb").read()
except OSError: sys.exit(1)
try: data.decode("utf-8")
except UnicodeDecodeError: sys.exit(0)
sys.exit(1)' "$1"; }
utf8_note() { printf '%s: %s is not valid UTF-8, which the app and the validator refuse: save it as UTF-8, then run again; nothing written\n' "$(basename "$0")" "$1" >&2; }
utf8_free() { local f; for f in "$@"; do if has_non_utf8 "$f"; then utf8_note "$f"; return 1; fi; done; }

# FM_KEY_FN: the key rule of the scripts that still match keys by hand (part 3 of the frontmatter-reader card moves them onto
# frontmatter.py; the lib.sh readers below no longer use it). fm_key(line): the text before the first colon, blanks before the colon and
# one pair of quotes round it dropped, so `title : x` and `"title": x` are `title`; "" with no colon.
# A writer that restamps `order` or `modified` splices this function alone: with FM_KEY_AWK's line rule it would rewrite a CRLF file as LF.
FM_KEY_FN='function fm_key(l,   n, k) { n = index(l, ":"); if (!n) return ""; k = substr(l, 1, n - 1); sub(/[ \t]+$/, "", k)
  if (k ~ /^"[^"]*"$/ || k ~ /^\x27[^\x27]*\x27$/) k = substr(k, 2, length(k) - 2); return k }
'
# FM_KEY_AWK: FM_KEY_FN with its line rule (the CR before each LF dropped, the `---` fences included), spliced after BOM_AWK by the
# scripts that read keys by hand (read-board.sh's Python fm_value mirrors it). Goes with part 3.
FM_KEY_AWK='{ sub(/\r$/, "") }
'"$FM_KEY_FN"

# PY_FD3: a Python program's head that runs the program on fd 3 (a here-document at the call: `python3 -I -B -c "$PY_FD3" <arg>... 3<<'EOF'`),
# in __main__'s globals and as `<string>`, as -c runs it. The long programs are here-documents at their call, never read into a variable when
# lib.sh is sourced: bash reads `read -d ''` one byte at a time, which cost every script that sources lib.sh ~12 ms of CPU.
PY_FD3='with open(3, "rb") as _fd3:
    _src = _fd3.read()
exec(compile(_src, "<string>", "exec"))
'
# The readers and writers on the frontmatter gate (frontmatter.py beside this file). FM_LIB_PY, the FM_LIB_EOF here-document in fm_lib, is one
# Python program, run as fm_lib <command> <arg>...; it loads the module by path. A file outside the written form is never read: a reader prints nothing for it and names it on stderr,
# `<script>: <path>:<line>: <rule>: <the written form>; unread`, and returns as it would for a file without the key; a writer's guard
# (fm_free) and a scan whose answer is written as a name (next_cite) refuse with `...; nothing written` and 1. A file that cannot be read
# is read as empty, silently, as before, by the scan readers (fm_value, next_order, lane_by_title); the writers' reads (get, waiting,
# thread, claim) refuse on one, `<script>: <path>: cannot be read; nothing written`, and the lints' (board-facts, stamps, ask-of) name it
# `...; unread` and decide nothing from it.
fm_lib() {   # no frontmatter.py beside lib.sh (a partial install): one line, 2; a writer refuses on it (fm_free || exit 1)
  [ -f "$LIB_DIR/frontmatter.py" ] || { printf '%s: no frontmatter.py beside lib.sh in %s: install the lanework skills together\n' "$(basename "$0")" "$LIB_DIR" >&2; return 2; }
  python3 -I -B -c "$PY_FD3" "$LIB_DIR/frontmatter.py" "$(basename "$0")" "$@" 3<<'FM_LIB_EOF'
import importlib.util, math, os, re, sys
spec = importlib.util.spec_from_file_location("frontmatter", sys.argv[1]); fm = importlib.util.module_from_spec(spec); spec.loader.exec_module(fm)
script, cmd, args = sys.argv[2], sys.argv[3], sys.argv[4:]
ONE_LINE = str.maketrans({"\t": " ", "\n": " ", "\r": " ", "\x85": " ", " ": " ", " ": " "})   # scalar_text's: a title stays one line
def out(text):   # a lone surrogate (an escape the reader decoded) as its escape, never a raw byte
    sys.stdout.buffer.write(text.encode("utf-8", "backslashreplace"))
def say(path, refusal, tail):
    sys.stderr.buffer.write(("%s: %s; %s\n" % (script, fm.refusal_line(path, refusal), tail)).encode("utf-8", "surrogateescape"))
def read(path):
    try:
        with open(path, "rb") as handle:
            data = handle.read()
    except OSError:
        return None, None, None
    refusal, spans = fm.gate(data)
    return data, refusal, spans
def doc(path):
    """(text, spans, values) of a file in the written form; None for one that cannot be read, or, named unread on stderr, a refused one."""
    data, refusal, spans = read(path)
    if data is None:
        return None
    if refusal:
        say(path, refusal, "unread")
        return None
    text = data.decode("utf-8")
    return text, spans, fm.parse_document(text)
def unmarked(path, tail):
    """doc() read through a byte-order mark (the lease and the waiting mark): None when unreadable, False when refused, named with the tail."""
    data = read(path)[0]
    if data is None:
        return None
    if data.startswith(b"\xef\xbb\xbf"):
        data = data[3:]
    refusal, spans = fm.gate(data)
    if refusal:
        say(path, refusal, tail)
        return False
    text = data.decode("utf-8")
    return text, spans, fm.parse_document(text)
def raw_value(d, key):
    """fm_value: the value as written on the key's line; a scalar folded onto the lines below, its reading, quoted (scalar_text decodes it)."""
    text, spans, values = d
    span = next((s for s in spans if s[0] == key), None)
    if span is None:
        return ""
    raw = text.split("\n")[span[1] - 1].rstrip("\r")[len(key) + 1:].strip(" \t")
    if span[2] > span[1] and raw and raw[0] not in "[{":
        v = values.get(key)
        return fm.quote(v) if isinstance(v, str) else fm.emit_scalar(v)
    return raw
def title_of(d):
    v = d[2].get("title")
    return v.translate(ONE_LINE) if isinstance(v, str) else raw_value(d, "title")
def kind_of(values):
    """Who wrote a file: human (no created.by, or its kind human), agent, or other."""
    created = values.get("created")
    if isinstance(created, dict) and "by" in created:
        k = created["by"].get("kind") if isinstance(created["by"], dict) else None
        k = k.strip().lower() if isinstance(k, str) else ""
        return k if k in ("agent", "human") else "other"
    return "human"
def cannot(path, code):   # a writer's read that failed: never the answer of a missing key or a missing comment
    sys.stderr.buffer.write(("%s: %s: cannot be read; nothing written\n" % (script, path)).encode("utf-8", "surrogateescape"))
    sys.exit(code)
def number(v):
    return v if isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v) else None
def show(s):   # lib.sh show_name: a name or a line kept to one tab-separated field
    return s.replace("\\", "\\\\").replace("\t", "\\t").replace("\n", "\\n").replace("\r", "\\r").replace("\x01", "\\001")
def text_of(v):   # a value as text: a string as read, a number or boolean as the validator's emitter writes it; a map, list or null: nothing
    if isinstance(v, str):
        return v
    return "" if v is None or isinstance(v, (dict, list)) else fm.emit_scalar(v)
def first_line(text, spans):   # the first body line holding more than blanks, its line end and a leading byte-order mark dropped
    body = text.split("\n")[(spans[-1][2] if spans else 1) + 1:]
    return next((l for l in (l.rstrip("\r").lstrip("﻿") for l in body) if l.strip(" \t")), "")
STAMP_Z = re.compile(r"([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2})(\.[0-9]+)?Z")
def facts_of(text, spans, values, click):
    """What the lints and is_context_click read from a comment, as the validator reads it: created.at as a UTC second (fractional seconds
    dropped; anything else ""), the author's kind (kind_of), in-reply-to, the ask key, created.by's session and name, quoting (a `>` line
    with text and a `**Given**:` line, outside a code fence), the body exactly the click body, the first body line."""
    created = values.get("created")
    created = created if isinstance(created, dict) else {}
    by = created.get("by") if isinstance(created.get("by"), dict) else {}
    m = STAMP_Z.fullmatch(text_of(created.get("at")))
    lines = [l[:-1] if l.endswith("\r") else l for l in text.split("\n")[(spans[-1][2] if spans else 1) + 1:]]
    quote = given = fence = False
    for l in lines:
        if re.match(r"[ \t]*(```|~~~)", l):
            fence = not fence
        elif not fence:
            quote = quote or bool(re.match(r">[ \t]*[^ \t]", l))
            given = given or l.startswith("**Given**:")
    return {"at": m.group(1) + "Z" if m else "", "kind": kind_of(values), "irt": text_of(values.get("in-reply-to")), "ask": "ask" in values,
            "session": text_of(by.get("session")), "name": text_of(by.get("name")), "quote": quote and given,
            "click": "\n".join(lines).replace("﻿", "").strip(" \t\n") == click, "first": first_line(text, spans)}
def click_of(f, sibling):
    """lib.sh is_context_click: a person's comment whose body is exactly the click body, in reply to a sibling comment (sibling(name): its
    facts, or None) by an agent that carries no ask key."""
    irt = f["irt"]
    if f["kind"] != "human" or not f["click"] or not irt or "/" in irt or irt.startswith("."):
        return False
    s = sibling(irt)
    return bool(s) and s["kind"] == "agent" and not s["ask"]
def by_work(f):   # a session's work: an agent's comment with a session, not the app's (board, healer, shortcuts) nor the merge skill's
    return f["kind"] == "agent" and f["session"] != "" and f["name"].lower() not in ("board", "healer", "shortcuts") and f["session"] != "merge"
def unread_line(path):   # a file a read-only script could not read (gone or denied): named, never read as absent
    sys.stderr.buffer.write(("%s: %s: cannot be read; unread\n" % (script, path)).encode("utf-8", "surrogateescape"))
def listed(path):   # the NUL-separated paths of a lib.sh board_index_files list
    with open(path, "rb") as handle:
        return [os.fsdecode(p) for p in handle.read().split(b"\0") if p]
def raw(s):   # a name's bytes as on disk (surrogateescape); a surrogate no byte stands for, as its escape
    try:
        return s.encode("utf-8", "surrogateescape")
    except UnicodeEncodeError:
        return s.encode("utf-8", "backslashreplace")
def record(*fields):   # one tab-separated line of fields already through show
    sys.stdout.buffer.write(b"\t".join(raw(str(f)) for f in fields) + b"\n")
COMMANDS = None
def call(c, a):
    """One command of this program run in this start as a start of its own runs it: (exit code, stdout as a shell's $(...) keeps it,
    NUL bytes and trailing newlines dropped); its stderr lines written as they come. The composite commands (lease-list, free-claim) run
    their steps through it, so one start reads what several did, each step as it was. The commands are this program's text from the
    `# the commands` line on (_src: the text PY_FD3 read), compiled once, at their own line numbers."""
    global cmd, args, COMMANDS
    import io
    if COMMANDS is None:
        at = _src.index(b"\n# the commands\n")
        COMMANDS = compile(b"\n" * _src.count(b"\n", 0, at) + _src[at:], "<string>", "exec")
    saved, buf = (cmd, args, sys.stdout), io.BytesIO()
    cmd, args, sys.stdout = c, list(a), io.TextIOWrapper(buf, encoding="utf-8", errors="backslashreplace")
    try:
        exec(COMMANDS, globals())
        code = 0
    except SystemExit as e:
        code = 0 if e.code is None else e.code
        if not isinstance(code, int):
            sys.stderr.write("%s\n" % code); code = 1
    finally:
        sys.stdout.flush(); text = buf.getvalue().replace(b"\0", b"").rstrip(b"\n"); cmd, args, sys.stdout = saved
    return code, text
# the commands
if cmd in ("value", "last"):   # fm_value: a line when the key is there; fm_last: always a line (the old awk's print and END print)
    d = doc(args[0])
    if d and any(s[0] == args[1] for s in d[1]):
        out(raw_value(d, args[1]) + "\n")
    elif cmd == "last":
        out("\n")
elif cmd == "text":
    s = args[0]
    if s[:1] in "\"'":
        try:
            v, end = fm.read_quoted_scalar(s, 0)
            if s[end:].strip(" \t\r") and not re.match(r"[ \t]+#", s[end:]):   # a comment after the closing quote is no text
                raise fm.YAMLError("text after the closing quote")
            v = v.encode("utf-16-le", "surrogatepass").decode("utf-16-le", "surrogatepass")   # an escaped surrogate pair: one character
        except fm.YAMLError:
            v = s.rstrip(" \t\r")
            v = v[1:] if v.startswith('"') else v
            v = v[:-1] if v.endswith('"') else v
    else:
        v = re.sub(r"(?:\A|[ \t])#.*\Z", "", s, flags=re.S).rstrip(" \t\r")
    out(v.replace("\r\n", " ").translate(ONE_LINE))
elif cmd == "textof":   # fm_text: the value as the validator reads it, on one line
    d = doc(args[0])
    if d and any(s[0] == args[1] for s in d[1]):
        v = d[2].get(args[1])
        out((v.translate(ONE_LINE) if isinstance(v, str) else raw_value(d, args[1])) + "\n")
elif cmd == "title":
    d = doc(args[0])
    if d and "title" in d[2]:
        v = d[2]["title"]
        out(" ".join((v if isinstance(v, str) else raw_value(d, "title")).split()))
elif cmd == "facts":
    d = doc(args[0])
    if not d:
        sys.exit(0)
    text, spans, values = d
    kind = kind_of(values)
    irt = values.get("in-reply-to")
    irt = "-" if irt is None or irt == "" else str(irt)
    close = spans[-1][2] if spans else 1
    body = "\n".join(l[:-1] if l.endswith("\r") else l for l in text.split("\n")[close + 1:]).replace("﻿", "").strip(" \t\n")
    out("%s\t%d\t%s\t%d\n" % (kind, "ask" in values, irt, body == args[1]))
elif cmd == "next-order":
    best = None
    import glob   # here, not at the top: most commands read no folder
    for f in sorted(glob.glob(glob.escape(args[0]) + "/*/index.md")):
        d = doc(f) if os.path.isfile(f) else None
        v = number(d[2].get("order")) if d else None
        if v is not None and (best is None or v > best):
            best = v
    r = 1024 if best is None else best + 1024
    out((str(int(r)) if float(r).is_integer() and abs(r) < 1e15 else "%.6g" % r) + "\n")
elif cmd == "lane":
    board, want = args
    for name in sorted(os.listdir(board)):
        path = board + "/" + name
        if name.startswith(".") or not os.path.isfile(path + "/index.md"):
            continue
        d = doc(path + "/index.md")
        if d and d[2].get("kind") == "lane" and title_of(d) == want:
            out(path)
            sys.exit(0)
    sys.exit(1)
elif cmd == "next-cite":
    board, prefix = args
    import glob   # here, not at the top: most commands read no folder
    files = [p for g in ("/*/*/index.md", "/.trash/*/index.md", "/.trash/*/*/index.md") for p in sorted(glob.glob(glob.escape(board) + g))]
    top = 0
    for f in files:
        data, refusal, _ = read(f) if os.path.isfile(f) else (None, None, None)
        if data is None:
            continue
        if refusal:
            say(f, refusal, "nothing written")
            sys.exit(1)
        d = doc(f)
        c = d[2].get("cite-as")
        m = re.fullmatch(re.escape(prefix.upper()) + "([0-9]+)", str(c).strip().upper()) if c is not None else None
        t = re.match(re.escape(prefix) + "([0-9]+): ", title_of(d))
        for hit in (m, t):
            if hit:
                top = max(top, int(hit.group(1)))
    out("%s%d" % (prefix, top + 1))
elif cmd == "claim":   # a lease's read: nothing for a card with no claimed key, else session, name, until, then the key's lines
    d = unmarked(args[0], args[1])
    if d is None:   # gone or unreadable: 3, never the answer of a card with no claim
        if args[1] == "unread":   # a scan: the file it skips is named
            sys.stderr.buffer.write(("%s: %s: cannot be read; unread\n" % (script, args[0])).encode("utf-8", "surrogateescape"))
        sys.exit(3)
    if d is False:
        sys.exit(1)
    span = next((s for s in d[1] if s[0] == "claimed"), None)
    if span:
        c = d[2].get("claimed")
        c = c if isinstance(c, dict) else {}
        by = c.get("by") if isinstance(c.get("by"), dict) else c
        for v in (by.get("session"), by.get("name"), c.get("until")):
            out(("" if v is None else str(v)).translate(ONE_LINE) + "\n")
        out("".join(l.rstrip("\r") + "\n" for l in d[0].split("\n")[span[1] - 1:span[2]]))
elif cmd == "comments":   # one `created.at<TAB>first body line` per comment of the card dir; a refused one is named unread and left out
    import glob   # here, not at the top: most commands read no folder
    for f in sorted(glob.glob(glob.escape(args[0]) + "/comments/*/index.md")):
        d = unmarked(f, "unread")
        if d is None and not os.path.exists(f):   # moved while the thread was read: 3, never a shorter thread
            sys.exit(3)
        if not d:
            continue
        created = d[2].get("created")
        at = str(created.get("at") or "") if isinstance(created, dict) else ""
        body = d[0].split("\n")[(d[1][-1][2] if d[1] else 1) + 1:]
        out("%s\t%s\n" % (at.translate(ONE_LINE), next((l.rstrip("\r") for l in body if l.strip()), "")))
    if not os.path.isfile(args[0] + "/index.md"):   # the card gone: 3, never a card with no comments
        sys.exit(3)
elif cmd == "waiting":   # <card index.md>: nothing for a card with no waiting key, else `waiting` and its comment id (empty when none)
    data, refusal, _ = read(args[0])
    if data is None:
        cannot(args[0], 3)
    if refusal:
        say(args[0], refusal, "nothing written")
        sys.exit(1)
    values = fm.parse_document(data.decode("utf-8"))
    if "waiting" in values:
        w = values["waiting"]
        c = str(w.get("comment") or "") if isinstance(w, dict) else ""
        out("waiting\n%s\n" % (c if re.fullmatch("[0-9A-Fa-f-]+", c) else ""))
elif cmd == "thread":   # a writer's read of a card's comments, one line each: <folder> <agent|human|other> <ask 1/0> <Recap 1/0> <created.at>
    # <first body line, through show>
    card, rows = args[0], []
    try:
        names = sorted(os.listdir(card + "/comments"))
    except FileNotFoundError:
        names = []
    except OSError:
        cannot(card + "/comments", 3)
    for name in names:
        if name.startswith("."):
            continue
        folder = card + "/comments/" + name
        data, refusal, spans = read(folder + "/index.md")
        if data is None:
            try:
                os.stat(folder + "/index.md")
            except (FileNotFoundError, NotADirectoryError):
                if os.path.lexists(folder):   # a stray file, or a folder with no index.md: no comment
                    continue
            except OSError:
                pass
            cannot(folder + "/index.md", 3)
        if refusal:
            say(folder + "/index.md", refusal, "nothing written")
            sys.exit(1)
        text = data.decode("utf-8")
        values = fm.parse_document(text)
        created = values.get("created")
        at = str(created.get("at") or "") if isinstance(created, dict) else ""
        first = first_line(text, spans)
        rows.append("%s\t%s\t%d\t%d\t%s\t%s\n" % (name.translate(ONE_LINE), kind_of(values), "ask" in values,
                                                  first.lstrip(" \t").startswith("Recap:"), at.translate(ONE_LINE), show(first)))
    if not os.path.isfile(card + "/index.md"):   # the card gone: never a card with no comments
        cannot(card + "/index.md", 3)
    out("".join(rows))
elif cmd == "get":   # a writer's read of one key: <file> <key or dotted path>, its text as the validator reads it, on one line; nothing
    data, refusal, _ = read(args[0])   # when absent. Refused: 1; unreadable or gone: 3 (`cannot be read`), never the answer of no key
    if data is None:
        cannot(args[0], 3)
    if refusal:
        say(args[0], refusal, "nothing written")
        sys.exit(1)
    v = fm.parse_document(data.decode("utf-8"))
    for k in args[1].split("."):
        v = v.get(k) if isinstance(v, dict) else None
    if v is not None:
        out(text_of(v).translate(ONE_LINE) + "\n")
elif cmd == "board-facts":   # <list> <board> <shown as> <click body> [<named list>]: the lints' read of a board (the leases and waiting-clears
    # lints). From a board_index_files list (each file in it passed the gate when listed) and its named list (the files it left out and
    # named: refused or unreadable when listed). One line per lane and per card and comment it decides,
    # names through show, the lane or card as <shown as>/<lane>[/<card>]:
    #   L <lane> <kind> <title>
    #   K <card> <kind> <claimed 1/0> <claimed.until> <waiting 1/0>
    #   C <card> <comment> <created.at UTC second or ""> <agent|human|other> <in-reply-to> <ask 1/0> <session> <work 1/0> <quoting 1/0>
    #     <Add Context click 1/0> <first body line>
    # A card is decided whole or not at all: its index.md gone since the listing, or its index.md or any comment folder's index.md it
    # cannot read now (gone or denied since the listing: named `cannot be read; unread`; refused: named unread; one the listing named is
    # not named again, one new since it is), and nothing is printed for the card. Exit 2 when anything was left unread, else 0.
    paths, board, shown, click = listed(args[0]), args[1], args[2], args[3]
    have, named, bad, done = set(paths), set(listed(args[4]) if len(args) > 4 and os.path.exists(args[4]) else []), 0, set()
    def load(p, name_it):   # (text, spans, values), or None: named when name_it (any file but one the listing named)
        data, refusal, spans = read(p)
        if data is None or refusal:
            if name_it:
                (say(p, refusal, "unread") if refusal else unread_line(p))
            return None
        text = data.decode("utf-8")
        return text, spans, fm.parse_document(text)
    def parts(p):
        return p[len(board):].lstrip("/").split("/") if p.startswith(board) else []
    listed_comments = {}   # card folder -> the comment index.md files the listing holds for it
    for p in paths:
        r = parts(p)
        if len(r) == 5 and r[2] == "comments" and r[4] == "index.md":
            listed_comments.setdefault(os.path.dirname(os.path.dirname(os.path.dirname(p))), []).append(p)
    for p in paths:
        r = parts(p)
        if len(r) == 2 and r[1] == "index.md":   # a lane
            d = load(p, True)
            if d is None:
                bad = 1
            else:
                record("L", show(shown) + "/" + show(r[0]), show(text_of(d[2].get("kind"))), show(title_of(d)))
            continue
        if not ((len(r) == 3 and r[2] == "index.md") or (len(r) == 5 and r[2] == "comments" and r[4] == "index.md")):
            continue
        cdir = p
        for _ in range(len(r) - 2):
            cdir = os.path.dirname(cdir)
        if cdir in done:
            continue
        done.add(cdir)
        name = show(shown) + "/" + show(r[0]) + "/" + show(r[1])
        lines, ok = [], True
        ci = cdir + "/index.md"
        if os.path.lexists(ci):
            d = load(ci, ci not in named)   # one the listing left out was named there; one new since it is read, or named here
            if d is None:
                bad = 1; continue
            v = d[2]
            c = v.get("claimed")
            lines.append(("K", name, show(text_of(v.get("kind"))), "1" if "claimed" in v else "0",
                          show(text_of(c.get("until")) if isinstance(c, dict) else ""), "1" if "waiting" in v else "0"))
        elif ci in have:   # listed, then gone before the read (the card moved, or was deleted): named, never a card with nothing to say
            unread_line(ci); bad = 1; continue
        try:
            names = sorted(os.listdir(cdir + "/comments"))
        except FileNotFoundError:
            names = []
        except OSError:   # a comments folder that cannot be listed: named by the listing
            bad = 1; continue
        rows, seen = {}, set()
        for n in names:
            if n.startswith(".") or n == "attachments":
                continue
            f = cdir + "/comments/" + n + "/index.md"
            if not os.path.lexists(f):   # a folder with no index.md, or a stray file: no comment
                continue
            seen.add(f)
            d = load(f, f not in named)
            if d is None:
                ok = False; break
            rows[n] = facts_of(d[0], d[1], d[2], click)
        gone = [q for q in listed_comments.get(cdir, []) if q not in seen] if ok else []
        for q in gone:   # listed, then gone before the read: the card moved, or the comment did
            unread_line(q)
        if not ok or gone:
            bad = 1; continue
        for n, f in rows.items():
            lines.append(("C", name, show(n), f["at"], f["kind"], show(f["irt"]), "1" if f["ask"] else "0", show(f["session"]),
                          "1" if by_work(f) else "0", "1" if f["quote"] else "0", "1" if click_of(f, rows.get) else "0", show(f["first"])))
        for l in lines:
            record(*l)
    sys.exit(2 if bad else 0)
elif cmd == "stamps":   # <list> <limit>: the stamps lint's read. For each listed file, `<path>\t<field>\t<value>\001` for each of created.at,
    # modified.at and waiting.since that is a UTC second after <limit>, as the validator reads it; `<path>\tmark\t\001` first for a file
    # that starts with a byte-order mark (its stamps read through it). Refused: named unread; gone or denied: `cannot be read; unread`. Exit 2
    # when any was, else 0
    limit, bad = args[1], 0
    for p in listed(args[0]):
        data = read(p)[0]
        if data is None:
            unread_line(p); bad = 1; continue
        if data.startswith(b"\xef\xbb\xbf"):
            sys.stdout.buffer.write(raw(show(p)) + b"\tmark\t\x01"); data = data[3:]
        refusal, spans = fm.gate(data)
        if refusal:
            say(p, refusal, "unread"); bad = 1; continue
        values = fm.parse_document(data.decode("utf-8"))
        for key, sub in (("created", "at"), ("modified", "at"), ("waiting", "since")):
            m = values.get(key)
            v = text_of(m.get(sub)) if isinstance(m, dict) else ""
            if re.fullmatch("[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z", v) and v > limit:
                sys.stdout.buffer.write(raw(show(p)) + ("\t%s.%s\t%s\x01" % (key, sub, v)).encode())
    sys.exit(2 if bad else 0)
elif cmd in ("ask-of", "body", "ask-board"):   # the ask lint's read, through a leading byte-order mark. A file whose line 1 is not `---`
    # (its blanks aside) has no frontmatter: no key, the whole file its body. Else the gate: refused, named unread; accepted: `key` for a
    # top-level ask, `none` without one, the body the lines after the closing ---. Gone or denied: named. ask-of <file>: `key` or `none`,
    # 1 when unread. body <file>: the body, 1 when unread. ask-board <list>: lint-ask.sh --board's read of the comments of a
    # NUL-separated list, one start for the board: per file `<path>\0<key|none|unread>\0<body>\0`, in the list's order, the body only
    # for `none` and as a shell's $(...) keeps it (NUL bytes and trailing newlines dropped)
    def ask_read(path):
        data = read(path)[0]
        if data is None:
            unread_line(path); return None
        if data.startswith(b"\xef\xbb\xbf"):
            data = data[3:]
        if data.split(b"\n", 1)[0].rstrip(b" \t\r") != b"---":
            return "none", data
        refusal, spans = fm.gate(data)
        if refusal:
            say(path, refusal, "unread"); return None
        return ("key" if "ask" in fm.parse_document(data.decode("utf-8")) else "none",
                b"\n".join(data.split(b"\n")[(spans[-1][2] if spans else 1) + 1:]))
    if cmd == "ask-board":
        for p in listed(args[0]):
            r = ask_read(p)
            body = r[1].replace(b"\0", b"").rstrip(b"\n") if r and r[0] == "none" else b""
            sys.stdout.buffer.write(raw(p) + b"\0" + (r[0] if r else "unread").encode() + b"\0" + body + b"\0")
        sys.exit(0)
    r = ask_read(args[0])
    if r is None:
        sys.exit(1)
    sys.stdout.buffer.write((r[0] + "\n").encode() if cmd == "ask-of" else r[1])
elif cmd == "click":   # <comment index.md> <click body>: 0 when the comment is an Add Context click (click_of), else 1
    def facts(p):
        d = doc(p) if os.path.isfile(p) else None
        return facts_of(d[0], d[1], d[2], args[1]) if d else None
    f = facts(args[0])
    sys.exit(0 if f and click_of(f, lambda n: facts(os.path.dirname(os.path.dirname(args[0])) + "/" + n + "/index.md")) else 1)
elif cmd == "has":   # 0 when the key holds something: a value on its line, or lines below it
    d = unmarked(args[0], "unread")
    if d is None:
        sys.stderr.buffer.write(("%s: %s: cannot be read; unread\n" % (script, args[0])).encode("utf-8", "surrogateescape"))
    span = next((s for s in d[1] if s[0] == args[1]), None) if d else None
    sys.exit(0 if span and (span[2] > span[1] or raw_value(d, args[1])) else 1)
elif cmd == "splice":   # <file> then <key> <its new lines, or empty to drop it> pairs, written over the file
    try:
        fm.splice_file(args[0], {k: v.split("\n") if v else None for k, v in zip(args[1::2], args[2::2])})
    except fm.Refused as error:
        say(args[0], (error.rule, error.line), "nothing written")
        sys.exit(1)
elif cmd == "free":
    for f in args:
        data, refusal, _ = read(f)
        if refusal:
            say(f, refusal, "nothing written")
            sys.exit(1)
elif cmd == "index-gate":   # <list> [<named list>]: the refused files left out of the list, named, and appended to the named list
    with open(args[0], "rb") as handle:
        paths = [p for p in handle.read().split(b"\0") if p]
    kept, left, bad = [], [], 0
    for p in paths:
        data, refusal, _ = read(p)
        if refusal:
            say(os.fsdecode(p), refusal, "unread"); bad = 1; left.append(p)
        else:
            kept.append(p)
    with open(args[0], "wb") as handle:
        handle.write(b"".join(p + b"\0" for p in kept))
    if len(args) > 1:
        with open(args[1], "ab") as handle:
            handle.write(b"".join(p + b"\0" for p in left))
    sys.exit(2 if bad else 0)
elif cmd == "input":
    # the input gate: --file <path>... (a body file read whole) or <label> <value> pairs (an argument); the first that is not UTF-8 is refused
    if args[:1] == ["--file"]:
        files, rest = [], args[1:]
        while rest:   # `--as <name>` after a file: the name its message gives (a body read once into a staged copy names the caller's path)
            if rest[0] == "--as" and files and len(rest) > 1:
                files[-1][1] = rest[1]; rest = rest[2:]
            else:
                files.append([rest[0], rest[0]]); rest = rest[1:]
        for f, shown in files:
            try:
                with open(f, "rb") as handle:
                    data = handle.read()
                data.decode("utf-8")
            except OSError:
                continue
            except UnicodeDecodeError as error:
                say(shown, ("not-utf8", data[:error.start].count(b"\n") + 1), "nothing written")
                sys.exit(1)
    else:
        for label, value in zip(args[0::2], args[1::2]):
            try:
                os.fsencode(value).decode("utf-8")
            except UnicodeDecodeError:
                sys.stderr.buffer.write(("%s: %s: not-utf8: %s; nothing written\n" % (script, label, fm.WRITTEN["not-utf8"])).encode())
                sys.exit(1)
elif cmd == "lease-list":
    # <index.md>...: the lease list's read (lease.sh list), one start for the board. Per file, as fm_value kind, read_claim <file> unread
    # and fm_title read it one start each: a card whose claim reads and is there prints 5 lines, its place in the arguments (from 1),
    # claimed.by.session, claimed.by.name, claimed.until and its title; any other file, nothing
    def lease_rows(files):
        for i, f in enumerate(files, 1):
            if call("value", [f, "kind"])[1] != b"card":
                continue
            rc, o = call("claim", [f, "unread"])
            if rc != 0 or not o:
                continue
            lines = o.split(b"\n")
            if len(lines) < 4:   # read_claim: the key's lines (its fourth line on) are CL_TEXT; none, no claim
                continue
            sys.stdout.buffer.write(b"%d\n" % i + b"\n".join(lines[:3]) + b"\n" + call("title", [f])[1] + b"\n")
    lease_rows(args)
elif cmd == "free-claim":
    # <file> <copy> <tail>: a lease write's read (lease.sh write_card) and the first read of a lease write's main, in one start: fm_free
    # <file>, then the copy's first line (ending in CR: 4, for lease.sh's CRLF note), then fm_lib claim <copy> <tail>. Prints the free
    # step's exit code, then the claim's, then the claim's output
    def free_claim(f, copy, tail):
        rc = call("free", [f])[0]
        if rc != 0:
            return sys.stdout.buffer.write(b"%d\n" % rc)
        try:
            with open(copy, "rb") as handle:
                first = handle.readline()
        except OSError:
            first = b""
        if first.rstrip(b"\n").replace(b"\0", b"").endswith(b"\r"):
            return sys.stdout.buffer.write(b"0\n4\n")
        rc, o = call("claim", [copy, tail])
        sys.stdout.buffer.write(b"0\n%d\n" % rc + o)
    free_claim(*args)
else:
    sys.exit("lib.sh: fm_lib: no command %s" % cmd)
FM_LIB_EOF
}

# thread_of_card <board> <card-uuid>: a writer's read of the card's thread (fm_lib thread), the card found again when it moved lanes while
# it was read, as lease.sh card_thread does: the card looked up fresh each try (exactly one <lane>/<uuid>/index.md), up to 10 more tries
# 0.05 s apart. Sets TH_CARD (the card folder read) and TH_ROWS (fm_lib thread's rows); call it as a command, not in $(...). 0 read.
# 1: a comment outside the written form, or the thread still unreadable after the tries (fm_lib thread's line on stderr). 2: the card
# gone from the board or on it more than once (`<n> cards <uuid> on the board; need exactly one`), lease.sh's exit for not exactly one card.
thread_of_card() {
  local m n=0 rc=0 i=0 err
  TH_CARD=""; TH_ROWS=""
  err=$(mktemp "${TMPDIR:-/tmp}/lw-thread.XXXXXX") || return 1
  while :; do
    m=$(ls "$1"/*/"$2"/index.md 2>/dev/null || true); n=$(printf '%s' "$m" | grep -c . || true)
    if [ "$n" -eq 1 ]; then
      TH_CARD=$(dirname "$m"); rc=0; TH_ROWS=$(fm_lib thread "$TH_CARD" 2>"$err") || rc=$?
      [ "$rc" = 3 ] || break   # 3: gone or unreadable as read, the card moved meanwhile: find it again
    fi
    i=$((i + 1)); [ "$i" -le 10 ] || break
    sleep 0.05
  done
  if [ "$n" -ne 1 ]; then
    rm -f "$err"; printf '%s: %s cards %s on the board; need exactly one\n' "$(basename "$0")" "$n" "$2" >&2; return 2
  fi
  cat "$err" >&2; rm -f "$err"
  [ "$rc" = 0 ] || return 1
}

# fm_value <file> <key>: a top-level key's value as written on its line (trailing blanks dropped); a scalar folded onto the lines below
# it, the validator's reading of it, double-quoted (scalar_text decodes it); '' for a key with no value on its line (a block) or no such
# key. A refused file: nothing, and it is named unread. Returns 0.
fm_value() { fm_lib value "$1" "$2" || true; }

# fm_text <file> <key>: a top-level key's value as the validator reads it, on one line (a line break or tab a space): quotes and escapes
# decoded. For ids, citations and relation targets, which a script compares as written text. A refused file: as fm_value.
fm_text() { fm_lib textof "$1" "$2" || true; }

# fm_last <file> <key>: fm_value. A key written twice is refused (repeated-key), so the first line is the last; kept for its callers
# (arm-pass.sh's `order`, cite_of, next_cite).
fm_last() { fm_lib last "$1" "$2" || true; }

# scalar_text <raw>: the text of a scalar as fm_value returns it, decoded by the validator's reader (frontmatter.py read_quoted_scalar):
# double-quoted escapes and single-quoted '' decoded, a quoted scalar folded across lines read as YAML folds it. Plain: trailing blanks
# (and a ` # comment`, which the gate refuses in a file anyway) dropped. A decoded line break or tab -> one space: a title stays one line.
# A quote never closed: as written, less trailing blanks and one " at each end. A surrogate escape, paired or not, is refused by the reader and stays as written.
# Fast path, no process: "<text with no \ or ">", or a plain value with no quote, no # and no trailing blank. Else one Python run.
scalar_text() {
  local s="$1" in
  case "$s" in
    \"*\") in="${s:1:${#s}-2}"; case "$in" in *[\\\"]*) ;; *) printf '%s' "$in"; return 0 ;; esac ;;
    \'*) ;;
    *) case "$s" in *[\"\'#]*|*[[:space:]]) ;; *) printf '%s' "$s"; return 0 ;; esac ;;
  esac
  fm_lib text "$s"
}

# lane_by_title <board> <title>: path of the lane with that title (its title as the validator reads it, a line break or tab a space). A
# refused lane is skipped and named unread (fm_lib). Exit 1 when none.
lane_by_title() { fm_lib lane "$1" "$2"; }

# WORKING_LANES: the titles of the lanes a card enters as a session starts building it, one per line (references/board-kinds.md:
# pipeline Active, also a datapoint board's optional task lane; plan Working, claim-ticket.sh's). Exact title, as lane_by_title. Nothing
# else is one: work in another agent lane (Shaping, Mockups, Drafting) is not started by a move. The note in work/scripts/move-card.sh,
# the missing-lease finding in work/scripts/lint-leases.sh and watch/scripts/arm-pass.sh, and work/scripts/start-card.sh read it.
WORKING_LANES=$'Active\nWorking'
# is_working_lane <title>: 0 when the title is one of WORKING_LANES
is_working_lane() { case $'\n'"$WORKING_LANES"$'\n' in *$'\n'"$1"$'\n'*) [ -n "$1" ] ;; *) return 1 ;; esac; }
# working_lane <board>: path of the board's working lane, the first of WORKING_LANES it has; exit 1 when none
working_lane() { local t; while IFS= read -r t; do lane_by_title "$1" "$t" && return 0; done <<<"$WORKING_LANES"; return 1; }
# START_ERE, SHAPE_ERE: a START record (work/references/writing.md § START) is a comment whose first non-blank body line matches START_ERE,
# and a shaping start one whose first line, lowercased, also matches SHAPE_ERE (a handoff, not a builder). Extended regexes for bash =~ and awk.
START_ERE='^(\*\*)?START'
SHAPE_ERE='^(\*\*)?start( \(shaping\)|:[[:blank:]]*shaping)'

# next_order <lane>: bottom of the lane (max order + 1024, or 1024 when empty): each card's `order` as the validator reads it, a number
# only. A refused card is skipped and named unread (fm_lib): a scanned sibling never blocks the write (the frontmatter-reader card, call 2).
next_order() { fm_lib next-order "$1"; }

# owner_handle <board>: from the guide's "human answers to `@handle`" line; empty + exit 1 if none.
owner_handle() {
  local h=""
  local f; for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do   # the app writes both, byte-identical
    [ -r "$f" ] || continue
    h=$(grep -o 'human answers to `@[^`]*`' "$f" | head -1 | sed 's/.*`@\([^`]*\)`/\1/'); [ -n "$h" ] && break
  done
  printf '%s' "$h"; [ -n "$h" ]
}

# guide_version <board>: N from the `lanework-agent-guide vN` stamp on line 1 of the board's CLAUDE.md; empty + exit 1 if none.
guide_version() {
  local v=""
  local f; for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do   # the app writes both, byte-identical
    [ -r "$f" ] || continue
    v=$(head -1 "$f" 2>/dev/null | grep -o -E 'lanework-agent-guide v[0-9]+' | grep -o -E '[0-9]+$' || true); [ -n "$v" ] && break
  done
  printf '%s' "$v"; [ -n "$v" ]
}

# guide_absent <board>: true when neither guide file (CLAUDE.md, AGENTS.md) exists, a dangling link counting as one that exists.
guide_absent() { local f; for f in "$1/CLAUDE.md" "$1/AGENTS.md"; do [ ! -e "$f" ] && [ ! -L "$f" ] || return 1; done; }

# GUIDE_FLOOR: the oldest guide line the scripts work (the first with the `ask` key). The one place the number lives.
GUIDE_FLOOR=130
# guide_floor <board>: 0 when guide_version is GUIDE_FLOOR or more. Else one line on stderr (the guide's number, `missing`, or no readable
# number; the way up: the current app installs the guide, then the heal skill, then migrate) and 1. Every board script calls it right after
# its not-a-board check, exiting with that check's code; heal, migrate, merge and the founding scripts never do.
guide_floor() {
  local v w; v=$(guide_version "$1" || true); case "$v" in *[!0-9]*) v="" ;; esac   # a line stamped twice has no one number
  if [ -n "$v" ] && [ "$v" -ge "$GUIDE_FLOOR" ]; then return 0; fi
  if [ -n "$v" ]; then w="guide line is $v"; elif guide_absent "$1"; then w="guide is missing"; else w="guide has no readable version number"; fi
  printf '%s: %s: the board'"'"'s %s, below %s: open it once in the current Lanework app, then run the heal skill, then migrate, to bring it up; nothing written\n' \
    "$(basename "$0")" "$1" "$w" "$GUIDE_FLOOR" >&2
  return 1
}

# relation_file <card dir> <rel> <to> <at> <by>: the one relation writer. Writes <card dir>/relations/<uuid>/index.md in the guide's shape (schema,
# kind, a one-line created, rel, to; no body) and prints the uuid. <by> = by_of's mapping, <to> written as given (the full link).
relation_file() {
  local id; id=$(uuid); mkdir -p "$1/relations/$id"
  printf -- '---\nschema: 1\nkind: relation\ncreated: {at: %s, by: %s}\nrel: %s\nto: %s\n---\n' "$4" "$5" "$2" "$3" > "$1/relations/$id/index.md"
  printf '%s\n' "$id"
}

# relation_canon <rel>: a rel as the app compares it: lower case, each `_` or space a `-` (`Depends_On`, `depends on` -> depends-on).
relation_canon() { printf '%s' "$1" | tr 'A-Z_ ' 'a-z--'; }

# relation_targets <card dir> <rel>: the `to` of each live relation on the card whose rel matches (relation_canon both sides), one per line, read
# as the validator reads them (fm_text: quotes and escapes decoded). relations/.trash and every dot folder are skipped; a relation with no `to` prints nothing.
relation_targets() {
  local f r to want; want=$(relation_canon "$2")
  for f in "$1"/relations/*/index.md; do
    [ -f "$f" ] || continue
    r=$(fm_text "$f" rel)
    [ "$(relation_canon "$r")" = "$want" ] || continue
    to=$(fm_text "$f" to)
    [ -z "$to" ] || printf '%s\n' "$to"
  done
}

# fm_title <file>: a title as one line, for a listing or link text: the validator's reading of `title`, every whitespace run one space
# (Python's str.split set: tab, LF, VT, FF, CR, U+001C..U+001F, space, U+0085, U+00A0, U+1680, U+2000..U+200A, U+2028, U+2029, U+202F,
# U+205F, U+3000), ends trimmed; the controls among them only as escapes, a raw one being refused (raw-character). No title: nothing.
# A refused file: nothing, named unread (fm_lib).
fm_title() { fm_lib title "$1" || true; }

# cite_of <index.md>: the card's `cite-as` as the validator reads it (fm_text); empty when it has none.
cite_of() { fm_text "$1" cite-as; }

# card_ref <index.md>: what to write between the brackets of a link to the card: its citation, else its title (fm_title), escaped as link text.
card_ref() {
  local c; c=$(cite_of "$1"); [ -n "$c" ] || c=$(fm_title "$1")
  printf '%s' "$c" | perl -pe 's/([\\\[\]])/\\$1/g'
}

# next_cite <board> <prefix>: the next citation for a prefix (`Q`, `T`, `ADR`, `PDR`): the highest trailing number over every card, `.trash/`
# flat and in trashed lanes included, plus one. Counts a card's `cite-as: <prefix><n>` (any case) and a legacy `<prefix><n>: ` title prefix,
# as the validator reads them. Its answer is written as a name, so a refused card anywhere it scans refuses it: the card named
# (`...; nothing written`) and exit 1 (the frontmatter-reader card, call 2). Call it as late as possible.
next_cite() { fm_lib next-cite "$1" "$2"; }

# stamp_cite <staged frontmatter> <board> <prefix>: a gated filing script renders `cite-as: CITEPENDING`; this scans (next_cite) and fills it in,
# so the scan runs after everything slow and just before the card is written. Prints the citation.
stamp_cite() {   # dies if the prefix gave no citation (next_cite names a refused card itself) or the placeholder survived
  local c; [ -n "$3" ] || { echo "stamp_cite: no citation for prefix ''" >&2; return 1; }
  c=$(next_cite "$2" "$3") || return 1
  perl -pi -e "s/^cite-as: CITEPENDING\$/cite-as: $c/" "$1"
  if grep -qx 'cite-as: CITEPENDING' "$1" || ! grep -qxF "cite-as: $c" "$1"; then echo "stamp_cite: $c not stamped into $1" >&2; return 1; fi
  printf '%s' "$c"
}

# yaml_scalar <v>: a stamp value, bare where it reads back as itself, else quoted; yaml_quote <v>: always double-quoted. Both are
# frontmatter.py's quote, the one quoting function (its bare rule: letters, digits and `._-` with a letter, not null/true/false/yes/no/on/off
# in any case, not number-shaped; or a timestamp). merge/scripts/lanework-merge.py signer() and heal/scripts/heal-descriptors.py scalar()
# copy that bare rule. A value that is not UTF-8 prints nothing and returns 1 (stamp_args_ok refuses one first).
yaml_quote() { python3 -I -B "$LIB_DIR/frontmatter.py" quote "$1"; }
yaml_scalar() { python3 -I -B "$LIB_DIR/frontmatter.py" quote --plain "$1"; }

# by_of <name> <model> [session]: the stamp's `by` mapping. The one writer: name and model through yaml_scalar, session always yaml_quote'd.
# One start: frontmatter.py's quote command's reading of its arguments, name and model as `quote --plain` takes them together (one not
# UTF-8: its line, nothing printed, 1), the session as `quote` alone (not UTF-8: its line, and the session empty).
by_of() {
  python3 -I -B -c 'import importlib.util, os, sys
spec = importlib.util.spec_from_file_location("frontmatter", sys.argv[1]); fm = importlib.util.module_from_spec(spec); spec.loader.exec_module(fm)
def utf8(texts):
    try:
        return [os.fsencode(t).decode("utf-8") for t in texts]
    except UnicodeDecodeError:
        fm.emit("frontmatter.py: quote: not-utf8: %s" % fm.WRITTEN["not-utf8"], sys.stderr); sys.stderr.flush()
texts = utf8(sys.argv[2:4])
if texts is None:
    sys.exit(1)
n, m = (fm.quote(t, True) for t in texts)
if len(sys.argv) > 4:
    s = utf8(sys.argv[4:])
    out = "{name: %s, kind: agent, model: %s, session: %s}" % (n, m, fm.quote(s[0]) if s else "")
else:
    out = "{name: %s, kind: agent, model: %s}" % (n, m)
sys.stdout.buffer.write(out.encode("utf-8", "surrogateescape"))' "$LIB_DIR/frontmatter.py" "$1" "$2" ${3:+"$3"}
}

# deprecated_new <before> <after>: the DEPRECATED lines of the validator output <after> that <before> lacks, whole, one per line (empty when
# none). A line is compared from its "deprecated at" on (its path, a lane move, is left out) with the numbers in its pointers read as N, and as
# a multiset: a retired key the card already carried, or an entry that shifted position, is not new. A write script fails only on these.
deprecated_new() {
  LW_B="$1" LW_A="$2" awk '
    function key(l,   i) { i = index(l, ": deprecated at "); l = substr(l, i + 2); gsub(/\/[0-9]+/, "/N", l); return l }
    BEGIN {
      n = split(ENVIRON["LW_B"], b, "\n"); for (i = 1; i <= n; i++) if (b[i] ~ /^DEPRECATED /) have[key(b[i])]++
      n = split(ENVIRON["LW_A"], a, "\n")
      for (i = 1; i <= n; i++) if (a[i] ~ /^DEPRECATED /) { k = key(a[i]); if (have[k] > 0) have[k]--; else print a[i] }
    }' </dev/null
}

# stamp_args_ok <name> <model> [session]: call right after require_model. The exit-2 causes every stamping script shares, listed here only,
# each "nothing written": a value that is not UTF-8 (input_free's line); an empty --name or --model; a control character (newline, tab, a C1 control) in any value, which no quoting carries;
# a name with leading or trailing whitespace (refused, never trimmed: a stamp is written as given); a name the guide reserves
# (RESERVED_NAMES, any case; heal-board.py and heal/scripts/heal-descriptors.py hold the same set).
RESERVED_NAMES='anyone board healer shortcuts tracker'
stamp_args_ok() {
  local w v i=0 LC_ALL=C   # bytes: a C1 control (U+0080-U+009F, UTF-8 C2 80-9F) is caught like the ASCII ones
  input_free --name "$1" --model "$2" ${3:+--session "$3"} || exit 2   # the input gate: a value that is not UTF-8
  for w in name model session; do
    i=$((i + 1)); [ $i -le $# ] || break; v=${!i}
    if [ -z "$v" ] && [ "$w" != session ]; then printf '%s: empty --%s; nothing written\n' "$(basename "$0")" "$w" >&2; exit 2; fi
    if [ "$i" = 3 ] && [ -z "$v" ]; then continue; fi
    case "$v" in *[[:cntrl:]]*|*$'\xc2'[$'\x80'-$'\x9f']*) printf '%s: control character in the stamp %s; nothing written\n' "$(basename "$0")" "$w" >&2; exit 2 ;; esac
  done
  # padded: ASCII space, or a Unicode space Python's str.strip() removes (heal-board.py canon()) that the control check misses, as UTF-8:
  # U+00A0 C2 A0, U+1680 E1 9A 80, U+2000-200A E2 80 80-8A, U+2028/2029/202F E2 80 A8/A9/AF, U+205F E2 81 9F, U+3000 E3 80 80
  local u2=$'\xc2\xa0' u3=$'\xe1\x9a\x80' u4=$'\xe2\x81\x9f' u5=$'\xe3\x80\x80' e=$'\xe2\x80'
  case "$1" in [[:space:]]*|*[[:space:]]|"$u2"*|*"$u2"|"$u3"*|*"$u3"|"$u4"*|*"$u4"|"$u5"*|*"$u5"|"$e"[$'\x80'-$'\x8a'$'\xa8'$'\xa9'$'\xaf']*|*"$e"[$'\x80'-$'\x8a'$'\xa8'$'\xa9'$'\xaf']) printf "%s: '%s' has leading or trailing whitespace; sign as yourself; nothing written\n" "$(basename "$0")" "$1" >&2; exit 2 ;; esac
  local r l; l=$(printf '%s' "$1" | tr 'A-Z' 'a-z')
  for r in $RESERVED_NAMES; do
    [ "$l" != "$r" ] || { printf '%s: %s is a reserved name; sign as yourself; nothing written\n' "$(basename "$0")" "$1" >&2; exit 2; }
  done
}

# LEASE_LOST_PREFIX: the fixed opening of the "Lease lost" record. lease.sh writes it; a lint that counts losses greps for it.
LEASE_LOST_PREFIX='**Lease lost**:'

# sign_board <board>: the plugin's signature in the board (sign-board.py, references/writes.md § Signature). Call once, after the
# landing write, on the success path only. Never fails its caller, prints nothing (LANEWORK_SIGNATURE_DEBUG=1: the writer's reason
# on stderr). No .gitignore on the board: returned before Python starts, as the writer would write nothing there.
sign_board() {
  [ -f "$1/.gitignore" ] || return 0
  if [ "${LANEWORK_SIGNATURE_DEBUG:-}" = 1 ]; then python3 -I "$LIB_DIR/sign-board.py" "$1" >/dev/null || true
  else python3 -I "$LIB_DIR/sign-board.py" "$1" >/dev/null 2>&1 || true; fi
}

# side_note <text>: a stderr write the script carries on from; never changes the exit or stdout, in the main body or an EXIT trap.
# exec 1>&2 || exit 0 keeps the text off stdout (stderr closed: nothing written; a broken pipe: bash 3.2 keeps a failed write buffered
# and flushes it to the subshell's stdout, here that same pipe); || true keeps the exit; trap '' PIPE only makes both SIGPIPE settings
# take one path. A `{ ...; } 2>/dev/null` around it would send the note to /dev/null.
side_note() { ( trap '' PIPE; exec 1>&2 || exit 0; echo "$1" ) || true; }

uuid() { uuidgen | tr 'A-Z' 'a-z'; }
now_utc() { date -u ${1:+-v+${1}S} +%FT%TZ; }   # now_utc [seconds-ahead]

# render <template> key value ...: print the template with every {{key}} filled.
# Dies on a {{key}} left unfilled.
render() {
  perl -e '
    my $f = shift; my %v; while (@ARGV) { my $k = shift; $v{$k} = shift; }
    open my $fh, "<", $f or die "render: $f: $!\n"; local $/; my $t = <$fh>;
    $t =~ s/\{\{(\w+)\}\}/exists $v{$1} ? $v{$1} : die "render: {{$1}} unfilled in $f\n"/ge;
    print $t;
  ' "$@"
}

# frontmatter_of <file>: the frontmatter block, both --- lines included.
frontmatter_of() { LC_ALL=C awk "$BOM_AWK"'NR==1 && $0=="---" {print; fm=1; next} fm {print} fm && $0=="---" {exit}' "$1"; }

# FM_HB_PY: the head of the Python of compact_fm, union_labels and union_lane_defaults: frontmatter.py as `fm` and heal-board.py as `hb`, both
# loaded by path (LW_FM, LW_HB), and hb.emit_str replaced by fm.quote (fm.key_text for a key), so every string the heal's emitter writes goes
# through the one quoting function. refused_line(path, refusal): the writers' refusal line. The file each writes is gated first and written by fm.splice and
# fm.replace_file: every other line byte for byte, the result back through the gate before the rename.
IFS= read -r -d '' FM_HB_PY <<'FM_HB_EOF' || true
import importlib.util, json, os, sys
def _load(name, path):
    spec = importlib.util.spec_from_file_location(name, path); mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod); return mod
fm, hb = _load("frontmatter", os.environ["LW_FM"]), _load("heal_board", os.environ["LW_HB"])
hb.emit_str = lambda s, plain_ok=False: fm.key_text(s) if plain_ok else fm.quote(s)   # the heal's emitter asks plain_ok for keys alone
def refused_line(path, refusal):
    return "%s: %s; nothing written" % (os.environ.get("LW_SCRIPT", "lib.sh"), fm.refusal_line(path, refusal))
FM_HB_EOF
# fm_hb_py <python program> <arg>...: FM_HB_PY, then the program; `-` for the program on fd 3 (PY_FD3)
fm_hb_py() { local p=$1; shift; [ "$p" != - ] || p=$PY_FD3; LW_FM="$LIB_DIR/frontmatter.py" LW_HB="$LIB_DIR/heal-board.py" LW_SCRIPT="$(basename "$0")" python3 -I -B -c "$FM_HB_PY$p" "$@"; }   # -B: no __pycache__ in the skill tree

# compact_fm <file>: rewrite a staged file's frontmatter collections in the writer's compact form (guide § Frontmatter):
# one flow line while it fits 120 characters, else a block whose entries stay on one line where theirs fit.
# heal-board.py's compact-collection pass (H17), so a script's write is never a heal's next repair. Lines already compact stay.
# A file outside the written form is refused (refused_line on stderr, exit 1, nothing written); the writing scripts refuse the card before
# they stage it (fm_free), so this is the last guard. A key whose new lines the validator would read differently from its old ones (a value
# the heal's reader takes otherwise) is left as written; every other line is kept byte for byte (fm.splice).
compact_fm() {
  fm_hb_py '
path = sys.argv[1]
with open(path, "rb") as handle:
    data = handle.read()
refusal, _ = fm.gate(data)
if refusal:
    sys.exit(refused_line(path, refusal))
doc = hb.Doc(path)
was = {key: list(lines) for key, lines in doc.spans if key is not None}
if not hb.Heal(".", {}).heal_layout(doc):
    sys.exit(0)
same = lambda a, b: json.dumps(a, ensure_ascii=True) == json.dumps(b, ensure_ascii=True)
before = fm.parse_document(data.decode("utf-8"))
edits = {}
for key, lines in doc.spans:
    if key is None or lines == was.get(key):
        continue
    try:
        after = fm.parse_document(fm.splice(data, {key: lines}).decode("utf-8"))
    except (fm.Refused, fm.FrontmatterFailure):
        continue
    if same(after.get(key), before.get(key)):
        edits[key] = lines
if edits:
    fm.replace_file(path, fm.splice(data, edits))
' "$1"
}

# union_labels [--strict] [--json] [--card <path>] <staged-fm> <board> <entry>...: the one label model. Rewrites the staged file's `labels` as the app's setLabelEntries
# does: each readable entry of the card re-stamped from the board's current config.labels (heal-board.py flattened), then each <entry> it lacks, stamped
# the same way, entries of one kind and text (case-insensitive) folded to the first; an entry the reader cannot read (no `kind`, a bare string) keeps its
# value and its place among such entries, at the tail (guide § Frontmatter, labels: re-stamp the whole list on a labels write). Not byte for byte: keys in
# order, a block entry folded to one line, strings through frontmatter.py's quote, a number in its plain form (007 -> 7). The staged file and the
# board's index.md are gated first: one outside the written form is its refusal line (`union_labels: <path>:<line>: <rule>: <the written form>;
# nothing written`) and exit 1. Only the `labels` lines change (frontmatter.py splice), and the result is gated again before it replaces the
# staged file. An extra value of a `single` kind already on the card
# stays (trimming it is the heal's H14). An entry is `Text` (a free label) or
# `Text:kind` (the part after the last colon names the kind; `Text:text` for a free label whose text holds a colon); with --json each is one JSON value:
# a string (a free label as is) or a label map. An entry is dropped when the card has the same text and kind (case-insensitive), or its own value of a
# `single` kind; several of one `single` kind keep one (lowest rank, a ranked entry before an unranked, else the first). An undefined kind stays as
# written, in a map. Nothing to add: the file is left untouched, nothing re-stamped (never on a read). --strict (a caller's own labels, not a lane's defaults): an undefined kind, a value a
# closed kind does not list, a different value of a `single` kind the card holds (or another entry names), or an <entry> the card holds only in a spelling
# that reads after normalizing (the app draws none: the line names it and heal-board.py; a readable entry of that text and kind beside it: a no-op) is
# stderr and exit 1, nothing written, the owner's value never overwritten. Without --strict that match is a silent skip. The heal's label model, loaded
# by path. The filing scripts run compact_fm after it (run it first); label-card.sh runs no compact_fm: it relays out no other key.
# --card <path> (label-card.sh): the name the messages give the card, in place of the staged file. With it, a card that cannot be read (the
# document, or its `labels`) or the staged file that cannot be written is one stderr line, `<path>: unreadable card: <reason>` or
# `<path>: cannot write the card: <reason>`, and exit 1. Without it those failures are Python's traceback (the filing scripts).
union_labels() {
  local flags="" card=""
  while [ $# -gt 0 ]; do case "$1" in --strict) flags="${flags}s"; shift ;; --json) flags="${flags}j"; shift ;; --card) card="$2"; shift 2 ;; *) break ;; esac; done
  fm_hb_py - "$flags" "$card" "$@" 3<<'UNION_LABELS_EOF'
flags, card, staged, board, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:]
strict, asjson = "s" in flags, "j" in flags
def die(msg):
    print("union_labels: " + msg, file=sys.stderr); sys.exit(1)
card_errors = (OSError, hb.ParseError, ValueError) if card else ()
def card_die(what, e):   # an OSError's own text names the staged copy: its reason alone
    die("%s: %s: %s" % (card, what, getattr(e, "strerror", None) or e))
def gated(path, name):   # the file's bytes; a file outside the written form: its refusal line, exit 1, nothing written
    with open(path, "rb") as handle:
        data = handle.read()
    refusal, _ = fm.gate(data)
    if refusal:
        die(fm.refusal_line(name, refusal) + "; nothing written")
    return data
try:
    bpath = os.path.join(board, "index.md"); gated(bpath, bpath)
    cfg = hb.Doc(bpath).get("config")
except (OSError, hb.ParseError, UnicodeDecodeError) as e:
    die("%s: unreadable board: %s" % (board, e))
if isinstance(cfg, dict) and cfg.get("labels") is not None and not isinstance(cfg["labels"], list):
    die("%s: config.labels is not a list" % board)
defs = hb.definitions_of([hb.normalize_definition(e)[0] for e in cfg["labels"]] if isinstance(cfg, dict) and isinstance(cfg.get("labels"), list) else [])   # the same read, comments out
raw = []
for a in args:
    if asjson:
        raw.append(json.loads(a)); continue
    text, kind = a, "text"
    if ":" in a:
        text, kind = a.rsplit(":", 1)
    if not text.strip() or not kind.strip():
        die("not a label: %r (Text or Text:kind)" % a)
    t = hb.canon(kind)
    if t != "text" and t not in defs:
        die("%s: undefined kind %r on this board" % (a, kind.strip()))
    raw.append({"text": text.strip(), "kind": {"type": defs[t]["type"] if t in defs else "text"}})
try:
    data = gated(staged, card or staged)
    doc = hb.Doc(staged)
except card_errors as e:
    card_die("unreadable card", e)
span = doc.raw_lines("labels") or []
try:
    own = hb.block([l for l in span if l.strip()], 0, 0)[0]["labels"] if span else []
except card_errors as e:
    card_die("unreadable card", e)
if own is None:
    own = []
if not isinstance(own, list):
    die("%s: labels is not a list" % (card or staged))
def key(e):
    return (hb.canon(e["text"]), hb.canon(e["kind"]["type"]))
have, single_have, readable, hidden = set(), {}, set(), {}   # hidden: reads only after normalizing, so the app draws none
for item in own:
    n = hb.normalize_entry(item)[0]
    if hb.entry_of(n):
        have.add(key(n))
        if hb.entry_of(item):
            readable.add(key(item))
        else:
            hidden.setdefault(key(n), n["text"])
        d = defs.get(hb.canon(n["kind"]["type"]))
        if d and d["single"]:
            single_have[hb.canon(n["kind"]["type"])] = n["text"]
cands, seen, best, named = [], set(), {}, {}
for item in raw:
    n = hb.normalize_entry(item)[0]
    if not hb.entry_of(n):   # only a lane's --json item can be unreadable: a spec always builds text and kind
        continue
    k, t = key(n), hb.canon(n["kind"]["type"])
    d = defs.get(t)
    if strict and d and d["closed"] and hb.matched(n, d) is None:
        die("%s is not a value of the closed kind %s" % (n["text"], d["type"]))
    if strict and k in hidden and k not in readable:
        die("the card holds %s in a spelling the app does not read; nothing added; heal it with lanework/scripts/heal-board.py" % json.dumps(hidden[k], ensure_ascii=False))
    if k in have or k in seen:
        continue
    if d and d["single"] and t in single_have:
        if strict:
            die("the card already has %s of the single kind %s; %s not added" % (single_have[t], t, n["text"]))
        continue
    if strict and d and d["single"] and t in named:
        die("two values of the single kind %s: %s and %s" % (t, named[t], n["text"]))
    seen.add(k)
    if d and d["single"]:
        named[t] = n["text"]
    f = hb.flattened(n, defs)
    cands.append((t, f, bool(d and d["single"])))
    if d and d["single"]:
        cur = best.get(t)
        r = hb.numeric_rank(f.get("rank")); cr = hb.numeric_rank(cur.get("rank")) if cur else None
        if cur is None or (r is not None and (cr is None or r < cr)):
            best[t] = f
added = [f for t, f, single in cands if not single or best[t] is f]
if not added:
    sys.exit(0)
# the app's setLabelEntries: readable entries re-stamped, then the new ones, kind+text folded (first kept); unreadable ones as written, at the tail
out, keys = [], set()
for f in [hb.flattened(item, defs) for item in own if hb.entry_of(item)] + added:
    if key(f) not in keys:
        keys.add(key(f)); out.append(f)
out += [item for item in own if not hb.entry_of(item)]
try:
    fm.replace_file(staged, fm.splice(data, {"labels": hb.emit_key("labels", out)}))
except fm.Refused as r:
    die(fm.refusal_line(card or staged, (r.rule, r.line)) + "; nothing written")
except card_errors as e:
    card_die("cannot write the card", e)
UNION_LABELS_EOF
}

# union_lane_defaults <lane> <board> <staged-fm>: a card born by file into <lane> starts with the lane's card-defaults.labels (guide § Frontmatter, lanes).
# Reads the lane's labels and hands them to union_labels (the merge: own entries first, kinded ones stamped, `single` kinds resolved). No card-defaults or
# no labels in it: the file is left untouched. A card-defaults that is not a mapping, or labels that are neither a list nor one name: message on stderr,
# exit 1, nothing written, by this card's ruling (the app would ignore the value and still make the card). A lane index.md outside the written form:
# its refusal line and exit 1. A bare number or boolean is the label's text as typed. Unreadable single items are skipped. Run it after `render`,
# before compact_fm; never on a move.
# lane_defaults_labels <lane>: union_lane_defaults' read of the lane, one JSON value per label (a function of its own: a here-document
# inside $(...) is misparsed by bash 3.2)
lane_defaults_labels() {
  fm_hb_py - "$1" 3<<'UNION_LANE_DEFAULTS_EOF'
lane = sys.argv[1]
def die(msg):
    print("union_lane_defaults: " + msg, file=sys.stderr); sys.exit(1)
lpath = os.path.join(lane, "index.md")
try:
    with open(lpath, "rb") as handle:
        refusal, _ = fm.gate(handle.read())
except OSError as e:
    die("%s: unreadable lane: %s" % (lane, e))
if refusal:
    die(fm.refusal_line(lpath, refusal) + "; nothing written")
def read_lane(typed):
    # Depends on heal-board.py's `scalar` (it coerces a bare 1.10 to 1.1 and true to True, losing the text) and `Plain`: the lane is read twice,
    # once as the parser gives it, once with `scalar` keeping a bare number or boolean as its text, and only label NAME positions take the second.
    orig = hb.scalar
    if typed:
        hb.scalar = lambda t: hb.Plain(t.strip()) if isinstance(orig(t), (bool, int, float)) else orig(t)
    try:
        return hb.Doc(lpath).get("card-defaults")
    finally:
        hb.scalar = orig
def named(n, t):   # the entry as parsed, with its text and kind.type/kind.text taken from the typed read
    if not (isinstance(n, dict) and isinstance(t, dict)):
        return t if isinstance(n, (bool, int, float)) else n
    out = dict(n)
    if "text" in t: out["text"] = t["text"]
    if isinstance(n.get("kind"), dict) and isinstance(t.get("kind"), dict):
        out["kind"] = dict(n["kind"], **{k: t["kind"][k] for k in ("type", "text") if k in t["kind"]})
    return out
try:
    cd, td = read_lane(False), read_lane(True)
except (OSError, hb.ParseError, UnicodeDecodeError) as e:
    die("%s: unreadable lane: %s" % (lane, e))
if isinstance(cd, dict) and isinstance(td, dict) and cd.get("labels") is not None:
    nl, tl = cd["labels"], td.get("labels")
    if isinstance(nl, list) and isinstance(tl, list) and len(nl) == len(tl):
        cd = dict(cd, labels=[named(n, t) for n, t in zip(nl, tl)])
    elif isinstance(nl, (bool, int, float)):
        cd = dict(cd, labels=tl)
if cd is None:
    sys.exit(0)
if not isinstance(cd, dict):
    die("%s: card-defaults is not a mapping" % lane)
raw = cd.get("labels")
if raw is None:
    sys.exit(0)
if hb.is_text(raw):
    raw = [raw]
if not isinstance(raw, list):
    die("%s: card-defaults.labels is neither a list nor one name" % lane)
for item in raw:
    print(json.dumps(item, default=str))
UNION_LANE_DEFAULTS_EOF
}
union_lane_defaults() {
  local out line items=()
  out=$(lane_defaults_labels "$1") || return 1
  [ -n "$out" ] || return 0
  while IFS= read -r line; do items+=("$line"); done <<<"$out"
  union_labels --json "$3" "$2" "${items[@]}"
}

# stamp_lines_ok <file> <key>...: the guard for the stamp lines a script wrote. Reads the front matter only (line 2 to the closing ---, trailing
# blanks allowed), keeps each top-level line whose key is listed plus its indented continuation lines, and returns 1 if the kept lines hold `}}}`
# or unequal counts of `{` and `}` outside double-quoted strings (the last guard: by_of quotes what it must). Copied lines and the body legitimately end in `}}}` (a label whose
# kind carries an icon, a JSON example), so never test a whole file.
stamp_lines_ok() {
  local f=$1 keys; shift
  keys=$(IFS='|'; echo "$*")
  awk -v k="$keys" 'NR == 1 { next } /^---[ \t]*$/ { exit }
    /^[^ \t]/ { w = ($0 ~ ("^(" k "):")) }
    w { q = $0; gsub(/"([^"\\]|\\.)*"/, "", q)   # double-quoted values (by_of quotes a value that needs it) may hold any brace
        if (q ~ /[}][}][}]/) bad = 1; o += gsub(/[{]/, "{", q); c += gsub(/[}]/, "}", q) }
    END { exit (bad || o != c) }' "$f"
}

# comment_file <path> <created-at> <by> [in-reply-to] [ask block file] < body: write a comment index.md. The ask block (work/scripts/ask-key.py
# emit's lines) goes in whole after `modified`.
comment_file() {
  {
    printf '%s\n' '---' 'schema: 1' 'kind: comment'
    [ -n "${4:-}" ] && printf 'in-reply-to: %s\n' "$4"
    printf 'created:  {at: %s, by: %s}\n' "$2" "$3"
    printf 'modified: {at: %s, by: %s}\n' "$2" "$3"
    [ -z "${5:-}" ] || cat "$5"
    printf '%s\n' '---'
    cat
  } > "$1"
}

# CONTEXT_CLICK_BODY: the body the app's Add Context action writes (work/references/writing.md § Context). Matched whole: surrounding blank
# space and a byte-order mark ignored, one extra word and it is an ordinary comment.
CONTEXT_CLICK_BODY='Context: Add the context this record leaves out'

# comment_facts <comment index.md>: one tab-separated line `<kind> <ask key 1/0> <in-reply-to or -> <body is CONTEXT_CLICK_BODY 1/0>`, read as
# the validator reads the comment (fm_lib). kind = human (no `created.by`, or its kind human), agent, or other. The `ask` key: a top-level
# `ask`. A refused comment: nothing, named unread (an author is never read from a stamp the scripts refuse).
comment_facts() { fm_lib facts "$1" "$CONTEXT_CLICK_BODY" || true; }

# is_context_click <comment index.md>: exit 0 when the comment is an Add Context click: `created.by` human or absent, the body exactly
# CONTEXT_CLICK_BODY, and `in-reply-to` a sibling comment by an agent that carries no `ask` key. Anything else (the same body in reply to
# an ask, to a human comment, to nothing, or a comment that is not there) is an ordinary comment. The one rule: FM_LIB_PY click_of, read as
# the validator reads both comments (a refused one is named unread and is no click). arm-pass.sh and settle-question.sh call this;
# lint-waiting-clears.sh reads the same rule through fm_lib board-facts.
is_context_click() {
  [ -f "$1" ] || return 1
  grep -qF -- "$CONTEXT_CLICK_BODY" "$1" 2>/dev/null || return 1   # cheap pre-filter: most comments end here
  fm_lib click "$1" "$CONTEXT_CLICK_BODY"
}

# unreadable_files: paths on stdin, one per line. Each that passes [ -r ] prints on stdout; each that fails -> "<script>: could not read <path>"
# on stderr. Returns 2 if any failed.
unreadable_files() {
  local p rc=0
  while IFS= read -r p; do
    if [ -r "$p" ]; then printf '%s\n' "$p"; elif [ ! -e "$p" ]; then :   # moved since find listed it
    else printf '%s: could not read %s\n' "$(basename "$0")" "$p" >&2; rc=2; fi
  done
  return "$rc"
}

# show_name <text>: prints a path, card name or comment id for a one-line finding: tab -> \t, newline -> \n, carriage return -> \r, byte \001 -> \001,
# backslash -> \\ (so a name holding the two characters \t is not read as a tab). Any other name prints as it is. The lints use it on
# everything they print; SHOW_NAME_AWK is the same rule as an awk function (show_name(s)) to splice in front of an awk program.
show_name() {
  local s=$1 b='\'
  s=${s//"$b"/"$b$b"}; s=${s//$'\t'/"${b}t"}; s=${s//$'\n'/"${b}n"}; s=${s//$'\r'/"${b}r"}; s=${s//$'\001'/"${b}001"}
  printf '%s' "$s"
}
SHOW_NAME_AWK='function show_name(s,   o, i, c) {
  o = ""
  for (i = 1; i <= length(s); i++) { c = substr(s, i, 1); o = o (c == "\\" ? "\\\\" : c == "\t" ? "\\t" : c == "\n" ? "\\n" : c == "\r" ? "\\r" : c == "\001" ? "\\001" : c) }
  return o
}
'
# KEY_TOK, KEY_END: the key rule, written once and spliced as regex text into by_kind and by_read: a key is a quoted string or a run of
# non-blank characters (KEY_TOK), then a colon, then a blank or the end (KEY_END). So `kind:human` holds no key and `x:y` stays in a value.
KEY_TOK='("[^"]*"|\x27[^\x27]*\x27|[^ \t]+)'
KEY_END=':([ \t]|$)'
# BY_KIND_AWK: function by_kind(blk), spliced in front of an awk program run under LC_ALL=C (bytes, alike in every caller locale). blk = a
# `created` block, its lines joined by blanks (by_read's by_rest). The key rule (KEY_TOK, KEY_END) finds `kind` and ends a bare value.
# Prints the value of the first `kind` key (bare or in either quote; at the start, or after a blank, `{` or `,`: not `subkind`), "" with
# none: quoted -> up to the closing quote; bare -> cut at `,` or `}`, then at a blank before `#` (a YAML comment; `human#me` stays), then
# at a blank before the next key. Two `kind` keys in one map: the first is read; the app does not load such a file, and the validator
# fails it. Trimmed of space, tab and Unicode White_Space (U+0085 U+00A0 U+1680 U+2000-200A U+2028 U+2029 U+202F U+205F U+3000) as whole UTF-8
# sequences (a lead byte never continues another: half a space is never cut), then lowercased. The app's isHuman reading; one list, here.
BY_KIND_AWK='function by_kind(blk,   k, ws) {
  if (!match(blk, /(^|[ \t{,])("kind"|\x27kind\x27|kind)'"$KEY_END"'/)) return ""
  k = substr(blk, RSTART + index(substr(blk, RSTART, RLENGTH), ":"))   # from the blank after the colon
  if (k ~ /^[ \t]*"/) { sub(/^[ \t]*"/, "", k); sub(/".*/, "", k) }
  else if (k ~ /^[ \t]*\x27/) { sub(/^[ \t]*\x27/, "", k); sub(/\x27.*/, "", k) }
  else { sub(/[,}].*/, "", k); sub(/[ \t]#.*/, "", k); sub(/[ \t]+'"$KEY_TOK$KEY_END"'.*/, "", k) }
  ws = "([ \t]|\302\205|\302\240|\341\232\200|\342\200\200|\342\200\201|\342\200\202|\342\200\203|\342\200\204|\342\200\205|\342\200\206|\342\200\207|\342\200\210|\342\200\211|\342\200\212|\342\200\250|\342\200\251|\342\200\257|\342\201\237|\343\200\200)"
  sub("^" ws "+", "", k); sub(ws "+$", "", k)
  return tolower(k)
}
'

# BY_KIND_AWK and BY_READ_AWK are arm-pass.sh's until the watch batch of the frontmatter-reader card moves it onto FM_LIB_PY (facts_of,
# by_work), which the work skill's lints read already.
# BY_READ_AWK: function by_read(blk), spliced like BY_KIND_AWK (after it, LC_ALL=C). blk = a comment's `created` block, its lines joined
# by line ends (the `created:` line first; a leading line end allowed). The awk reader of `created.by.session` and `created.by.name`,
# as YAML reads the map: it walks `created`, then `by`, entry by entry, flow and block form, finding keys by KEY_TOK, KEY_END. Only
# entries of `by` count: a `session` beside `by`, in a map under `by`, or under a `by` written as a bare name is no value. Limits, not a
# YAML parser: an anchor or tag before a map reads as a scalar (`created: &a {...}`: no `by` map, no session; `by: &b {...}`: a bare
# value holding a key end, garbled); a block scalar's indicator is its value (`session: >-` then `merge` reads `>-`). No writer makes
# either. Sets:
#   by_ses, by_nm  the value; "" = no value (no entry, `~`, `null`, `""`, a list, a map). Quoted: to the closing quote, `\\` `\"` (double)
#                  and `''` (single) decoded, any other escape as written, a line end folded to a blank (a blank line to a line end). Bare:
#                  trimmed, cut at a blank then `#`, in flow form at `,` or `}`, and at the line end (a bare value over two lines: its first).
#   by_bad         1 = garbled, judged on every entry of `created` and of `by`: a bare value holding a key end (`fix: a`), a bare block
#                  value followed by a deeper line that starts with a key, a quote never closed, a key written twice, text after a closing
#                  quote other than a blank, a comment, `,`, `}` or the line end. Then the walk is not trusted: by_ses and by_nm hold the
#                  text as written (a key written twice: each, joined by a line end); a session the walk lost is the line of the first
#                  `session` key (the key rule) from the key on, never empty; by_rest is the whole block, nothing cut.
#   by_rest        blk without by's session and name entries, line ends turned to blanks: what by_kind reads.
# by_app(): 1 when the comment is the app's (name board, healer or shortcuts, any case) or the merge skill's (session exactly `merge`),
# from clean values only: a garbled map is never either. Callers escape by_ses for their own records.
# by_work(): the one verdict, a session's work. Clean: by_kind agent, a session, not by_app. Garbled: a session key written, and by_kind
# of the whole block not human.
BY_READ_AWK='
function br_ln(   e) { e = index(substr(br_s, br_p), "\n"); return e ? substr(br_s, br_p, e - 1) : substr(br_s, br_p) }
function br_nl(   e) { e = index(substr(br_s, br_p), "\n"); br_p = e ? br_p + e : br_n + 1 }   # the start of the next line
function br_ind(q,   i) { i = q; while (i <= br_n && substr(br_s, i, 1) ~ /[ \t]/) i++; return i - q }
function br_sp(   c) {   # flow form: blanks, line ends and comments
  while (br_p <= br_n) { c = substr(br_s, br_p, 1)
    if (c == " " || c == "\t" || c == "\n") br_p++
    else if (c == "#" && (br_p == 1 || substr(br_s, br_p - 1, 1) ~ /[ \t\n]/)) br_nl()
    else break }
}
function br_key(   l, k) {   # a key at br_p (the key rule): its text, one pair of quotes dropped, br_p past the colon; "\001" = none
  l = br_ln(); if (!match(l, /^'"$KEY_TOK$KEY_END"'/)) return "\001"
  k = substr(l, 1, RLENGTH); sub(/[ \t]$/, "", k); k = substr(k, 1, length(k) - 1); br_p += length(k) + 1
  if (k ~ /^".*"$/ || k ~ /^\x27.*\x27$/) k = substr(k, 2, length(k) - 2)
  return k
}
function br_skip(stop,   d, c, q) {   # past a flow collection (stop 0, at its opening bracket), or to the next , or } of this map (stop 1)
  d = 0
  while (br_p <= br_n) { c = substr(br_s, br_p, 1)
    if (c == "\"" || c == "\x27") { q = c; br_p++
      while (br_p <= br_n && substr(br_s, br_p, 1) != q) { if (q == "\"" && substr(br_s, br_p, 1) == "\\") br_p++; br_p++ } }
    else if (c == "{" || c == "[") d++
    else if (c == "}" || c == "]") { if (stop && !d) return; d--; if (!stop && !d) { br_p++; return } }
    else if (c == "," && stop && !d) return
    br_p++ }
}
function br_scalar(flow,   st, c, q, v, i, k, e) {   # sets br_v (the value), br_raw (as written), br_g (garbled)
  st = br_p; c = substr(br_s, br_p, 1)
  if (c == "\"" || c == "\x27") {
    br_q = 1; q = c; v = ""; i = br_p + 1
    while (i <= br_n) { c = substr(br_s, i, 1)
      if (q == "\"" && c == "\\" && i < br_n) { c = substr(br_s, i + 1, 1); v = v ((c == "\\" || c == "\"") ? c : "\\" c); i += 2; continue }
      if (c == q) { if (q == "\x27" && substr(br_s, i + 1, 1) == q) { v = v q; i += 2; continue } break }
      if (c == "\n") { sub(/[ \t]+$/, "", v); k = 0
        while (i <= br_n && substr(br_s, i, 1) == "\n") { k++; i++; while (i <= br_n && substr(br_s, i, 1) ~ /[ \t]/) i++ }
        if (k == 1) v = v " "; else while (--k) v = v "\n"
        continue }
      v = v c; i++ }
    if (i > br_n) { br_raw = br_ln(); sub(/[ \t]+$/, "", br_raw); br_v = br_raw; br_g = 1; br_nl(); br_p--; return }   # never closed
    br_p = i + 1; br_v = v; e = br_p
    while (e <= br_n && substr(br_s, e, 1) ~ /[ \t]/) e++
    c = substr(br_s, e, 1)
    if (c == "" || c == "\n" || c == "," || c == "}" || (c == "#" && e > br_p)) { br_raw = substr(br_s, st, br_p - st); return }
    while (e <= br_n && substr(br_s, e, 1) !~ (flow ? "[,}\n]" : "\n")) e++   # text after the closing quote: garbled
    br_raw = substr(br_s, st, e - st); sub(/[ \t]+$/, "", br_raw); br_v = br_raw; br_g = 1; br_p = e; return
  }
  br_q = 0; e = br_p
  while (e <= br_n) { c = substr(br_s, e, 1)
    if (c == "\n" || (flow && (c == "," || c == "}")) || (c == "#" && e > br_p && substr(br_s, e - 1, 1) ~ /[ \t]/)) break
    e++ }
  v = substr(br_s, br_p, e - br_p); sub(/[ \t]+$/, "", v); br_p = e
  if (v ~ /'"$KEY_END"'/) br_g = 1
  if (v ~ /^(~|null|Null|NULL)$/) v = ""
  br_v = br_raw = v
}
function br_val(nl, flow, ind,   c, q, s) {   # the value at br_p, after a colon: "scalar", "fmap", "bmap", "seq" or "none"
  br_v = br_raw = ""; br_g = 0
  while (br_p <= br_n && substr(br_s, br_p, 1) ~ /[ \t]/) br_p++
  if (flow) br_sp()
  c = substr(br_s, br_p, 1)
  if (!flow && (c == "" || c == "\n" || c == "#")) {   # on the lines below, deeper than the key
    br_nl(); q = br_p
    while (q <= br_n) { s = q + br_ind(q); c = substr(br_s, s, 1)
      if (c == "\n") { q = s + 1; continue }
      if (c == "#") { br_p = s; br_nl(); q = br_p; continue }
      break }
    br_p = q
    if (q > br_n || s - q <= ind) return "none"
    br_p = s; if (br_key() == "\001" && c != "-") { br_scalar(0); return "scalar" }
    br_p = q; br_bmap(nl, s - q); return "bmap"
  }
  if (flow && (c == "" || c == "," || c == "}")) return "none"
  if (c == "{") { br_p++; br_fmap(nl); return "fmap" }
  if (c == "[") { br_skip(0); return "seq" }
  br_scalar(flow); return "scalar"
}
function br_entry(k, t, es, ee) {   # an entry of by
  if (t == "scalar" && br_g) by_bad = 1
  if (k != "session" && k != "name") return
  br_cut = br_cut es " " ee " "
  if (t != "scalar") br_v = br_raw = ""
  if (k == "session") { if (br_ns++) { by_bad = 1; br_sr = br_sr "\n" br_raw } else { br_sv = br_v; br_sr = br_raw } }
  else { if (br_nn++) { by_bad = 1; br_nr = br_nr "\n" br_raw } else { br_nv = br_v; br_nr = br_raw } }
}
function br_judge(lvl, k, t) {   # the garbled list, on every entry of created and by: a garbled value, a key written twice
  if (lvl < 0 || lvl > 1) return
  if (t == "scalar" && br_g) by_bad = 1
  if ((br_id, lvl, k) in br_seen) by_bad = 1
  br_seen[br_id, lvl, k] = 1
}
function br_lvl(lvl, k) { return (lvl < 0 && k == "created") ? 0 : (lvl == 0 && k == "by") ? 1 : 9 }
function br_fmap(lvl,   c, k, es, t) {   # a flow map, br_p past its {
  while (1) {
    br_sp(); if (br_p > br_n) return
    c = substr(br_s, br_p, 1)
    if (c == "}") { br_p++; return }
    if (c == ",") { br_p++; continue }
    es = br_p; k = br_key()
    if (k == "\001") { br_skip(1); continue }
    t = br_val(br_lvl(lvl, k), 1, 0)
    br_judge(lvl, k, t); if (lvl == 1) br_entry(k, t, es, br_p)
    br_sp(); c = substr(br_s, br_p, 1); if (br_p <= br_n && c != "," && c != "}") br_skip(1)
  }
}
function br_bmap(lvl, ind,   ls, i, c, k, nl, t, sc, e) {   # a block map whose entries sit at indent ind, br_p at a line start
  while (br_p <= br_n) {
    ls = br_p; i = br_ind(ls); c = substr(br_s, ls + i, 1)
    if (c == "\n" || c == "#" || c == "") { br_nl(); continue }
    if (i < ind) return
    if (i > ind) { br_nl(); continue }
    br_p = ls + i; k = br_key()
    if (k == "\001") { br_nl(); continue }
    nl = br_lvl(lvl, k); t = br_val(nl, 0, ind)
    if (t != "bmap" && t != "none") br_nl()
    br_judge(lvl, k, t); sc = (t == "scalar" && !br_q)
    while (br_p <= br_n) { i = br_ind(br_p); c = substr(br_s, br_p + i, 1); if (c != "\n" && c != "" && i <= ind) break   # deeper lines belong to the entry
      if (sc && c != "\n" && c != "#" && lvl >= 0 && lvl <= 1) { e = br_p; br_p += i; if (br_key() != "\001") by_bad = 1; br_p = e }   # a bare value, then a deeper key
      br_nl() }
    if (lvl == 1) br_entry(k, t, ls, br_p)
    if (nl == 0) return   # the created entry read: done
  }
}
function by_read(blk,   a, n, i, p, o) {
  br_id++
  br_s = blk; br_n = length(blk); br_p = 1; br_cut = ""; br_ns = br_nn = 0; br_sv = br_sr = br_nv = br_nr = ""; by_bad = 0
  while (br_p <= br_n && substr(br_s, br_p, 1) == "\n") br_p++
  br_bmap(-1, 0)
  by_ses = by_bad ? br_sr : br_sv; by_nm = by_bad ? br_nr : br_nv
  if (by_bad) {   # garbled: the block as written decides; nothing cut, the session never empty when a session key is written
    by_rest = blk; gsub(/\n/, " ", by_rest)
    if (by_ses == "" && match(blk, /(^|[ \t{,\n])("session"|\x27session\x27|session)'"$KEY_END"'/)) {
      o = substr(blk, RSTART); sub(/^[ \t{,\n]/, "", o); sub(/\n.*/, "", o); sub(/[ \t]+$/, "", o); by_ses = o }
    return }
  n = split(br_cut, a, " "); o = ""; p = 1
  for (i = 1; i < n; i += 2) { o = o substr(blk, p, a[i] - p); p = a[i + 1] }
  o = o substr(blk, p); gsub(/\n/, " ", o); by_rest = o
}
function by_app() { return !by_bad && (tolower(by_nm) ~ /^(board|healer|shortcuts)$/ || by_ses == "merge") }
function by_work(   k) {   # the one verdict: this comment is a session s work
  k = by_kind(by_rest)
  if (by_bad) return by_ses != "" && k != "human"
  return k == "agent" && by_ses != "" && !by_app()
}
'

# board_index_files <dir> <outfile>: writes every readable index.md under <dir> (not .dot or attachments folders), NUL-separated, to <outfile>
# (a shell variable cannot hold NULs, and a name may hold a newline). Symlinked folders, lanes and cards included, are followed (find -L; a symlink loop is skipped by find without a message, exit 0), spelled as
# the caller wrote <dir>. A card reachable under two spellings (a lane that is a symlink to a sibling lane) is listed once, under the first spelling
# in sort order; checked only when the board holds a symlink. Anything it could not read (a folder find cannot enter, an index.md that fails [ -r ]) ->
# "<script>: could not read <path>" on stderr and return 2; the readable paths are still written. A file outside the written form (frontmatter.py)
# is left out too, named `<script>: <path>:<line>: <rule>: <the written form>; unread`, and is return 2. The lints finish their findings, then exit 2 on that.
# With <named>, the index.md files left out and named here (unreadable or refused) are written to it, NUL-separated: fm_lib board-facts
# names a file the list lacks only when it is not one of them (new since the listing).
board_index_files() {
  local err rc=0 l p pre=""
  local d=$1 o=$2 nf=${3:-}; case "$d" in -*) d=./$d; pre=./ ;; esac   # find reads a leading - as an option; the prefix is stripped from every path printed
  err=$(mktemp "${TMPDIR:-/tmp}/lw-find.XXXXXX") || return 2
  : > "$o"; [ -z "$nf" ] || : > "$nf"
  find -L "$d" -mindepth 1 \( -name '.*' -o -name attachments \) -prune -o -type f -name index.md -print0 2>"$err" \
    | while IFS= read -r -d '' p; do
        if [ -r "$p" ]; then printf '%s\0' "${p#"$pre"}" >> "$o"
        elif [ -e "$p" ]; then printf '%s: could not read %s\n' "$(basename "$0")" "${p#"$pre"}" >&2; echo x >> "$err.bad"
          [ -z "$nf" ] || printf '%s\0' "${p#"$pre"}" >> "$nf"
        fi   # else: moved since find listed it
      done
  [ ! -e "$err.bad" ] || { rm -f "$err.bad"; rc=2; }
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    l=${l#find: }; l=${l%: *}; l=${l#"$pre"}
    printf '%s: could not read %s\n' "$(basename "$0")" "$l" >&2; rc=2
  done < "$err"
  rm -f "$err"
  if [ -s "$o" ] && [ -n "$(find -H "$d" -mindepth 1 -type l -print -quit 2>/dev/null)" ]; then   # a symlink somewhere: keep one spelling per physical folder
    local q f n1 n2 tmp="$o.dedupe"
    sort -z "$o" > "$tmp.s"
    while IFS= read -r -d '' q; do printf '%s\0' "${pre}${q%/*}"; done < "$tmp.s" | xargs -0 realpath 2>/dev/null | awk '{ print (seen[$0]++) ? 0 : 1 }' > "$tmp.f"   # one pass; 1 = first of its real folder
    n1=$(tr -cd '\0' < "$tmp.s" | wc -c); n2=$(wc -l < "$tmp.f")
    if [ "$n1" -eq "$n2" ] && [ "$(tr -cd '\n' < "$tmp.s" | wc -c)" -eq 0 ]; then
      while IFS= read -r -d '' q <&3 && IFS= read -r f <&4; do [ "$f" = 1 ] && printf '%s\0' "$q"; done 3< "$tmp.s" 4< "$tmp.f" > "$tmp"
    else   # a newline in any name (it shifts realpath's lines, and a vanished path could cancel that out in the count) or a path that vanished: one folder at a time
      local seen=$'\n' ph
      while IFS= read -r -d '' q; do
        ph=$(cd -- "${pre}${q%/*}" >/dev/null 2>&1 && pwd -P; echo x); ph=$(show_name "${ph%x}")
        case "$seen" in *$'\n'"$ph"$'\n'*) continue ;; esac
        seen="$seen$ph"$'\n'; printf '%s\0' "$q"
      done < "$tmp.s" > "$tmp"
    fi
    mv "$tmp" "$o"; rm -f "$tmp.s" "$tmp.f"
  fi
  [ ! -s "$o" ] || fm_lib index-gate "$o" ${nf:+"$nf"} || rc=2   # a file outside the written form: left out, named unread
  return "$rc"
}

# priorities_of <card index.md>...: one Python start for any number of cards. For each card with a `priority` label entry prints
# `<path>\t<text>\t<rank>`: the entry of the lowest rank (guide § Frontmatter, labels); `-` as the rank when no priority entry has a
# readable rank (the first entry's text). A card with no priority entry, or unreadable labels, prints nothing; a card outside the written form
# (frontmatter.py) prints nothing and is named `<script>: <path>:<line>: <rule>: <the written form>; unread` on stderr. Reads the block form
# scripts write and the one-line flow form the app writes, through heal-board.py's parser (loaded by path). Read-only.
priorities_of() {
  [ $# -gt 0 ] || return 0
  LW_FM="$LIB_DIR/frontmatter.py" LW_SCRIPT="$(basename "$0")" python3 -I -B - "$LIB_DIR/heal-board.py" "$@" <<'EOF2'   # -B: no __pycache__ in the skill tree
import importlib.util, math, os, sys
spec = importlib.util.spec_from_file_location("heal_board", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
spec = importlib.util.spec_from_file_location("frontmatter", os.environ["LW_FM"]); fm = importlib.util.module_from_spec(spec); spec.loader.exec_module(fm)
def one(path):
    try:
        with open(path, "rb") as handle:
            refusal, _ = fm.gate(handle.read())
    except OSError:
        return
    if refusal:   # outside the written form: never read, named unread
        sys.stderr.buffer.write(("%s: %s; unread\n" % (os.environ["LW_SCRIPT"], fm.refusal_line(path, refusal))).encode("utf-8", "surrogateescape"))
        return
    try:
        doc = hb.Doc(path)
        items = doc.get("labels") if doc.has("labels") else None
    except Exception:
        return
    if isinstance(items, (str, dict)):
        items = [items]
    if not isinstance(items, list):
        return
    best = None
    first = None
    for item in items:
        try:
            e = hb.normalize_entry(item)[0]
        except Exception:
            continue
        if not hb.entry_of(e) or hb.canon(e["kind"]["type"]) != "priority":
            continue
        r = hb.numeric_rank(e.get("rank"))
        if r is not None and not math.isfinite(r):
            r = None   # "1e400" overflows to inf: no readable rank
        if first is None:
            first = e
        if r is not None and (best is None or r < best[0]):
            best = (r, e)
    if first is None:
        return
    text = " ".join(str(first["text"] if best is None else best[1]["text"]).split()).replace("\t", " ")
    if best is None:
        print("%s\t%s\t-" % (path, text))
    else:
        r = best[0]
        print("%s\t%s\t%s" % (path, text, int(r) if r == int(r) and abs(r) < 1e15 else repr(r)))
for path in sys.argv[2:]:
    try:
        one(path)
    except Exception:
        pass   # one bad card never stops the others
EOF2
}

# priority_of <card index.md>: `<text>\t<rank>` for the card's priority (see priorities_of); nothing when it has none. One card at a time:
# for a board, call priorities_of once with every card.
priority_of() { priorities_of "$1" | cut -f2-; }

# The frontmatter gate, frontmatter.py beside this file: the written form, or one refusal `<path>:<line>: <rule>: <the written form>`.
# fm_gate <file>...: nothing and 0 when every file is in the written
# form, a refusal line per refused file and 1, 2 when a file cannot be read. fm_spans <file>: `<key>\t<first line>\t<last line>` per
# top-level key. fm_json <file>: the frontmatter as JSON, read as the board validator reads it. A refused file: its line and 1.
fm_gate() { python3 -I -B "$LIB_DIR/frontmatter.py" check "$@"; }
fm_spans() { python3 -I -B "$LIB_DIR/frontmatter.py" spans "$1"; }
fm_json() { python3 -I -B "$LIB_DIR/frontmatter.py" values "$1"; }
