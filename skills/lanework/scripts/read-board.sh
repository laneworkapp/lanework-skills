#!/bin/bash
# read-board.sh: print a board in reading order: lanes by `order`, cards by `order` within each.
# usage: read-board.sh "<path>/<Name>.lanework"
# Missing or non-numeric `order` sorts last; ties go by folder name (references/reading.md § Order). `order` prints as written, a missing one
# as 999999999. A card id prints as its first 8 characters. Dot-folders (.schema, .log, .trash) are skipped.
# Titles and ids only, a card's `cite-as` before its title as `<citation>: <title>`; read the bodies next (references/reading.md).
# Titles and `cite-as` print on one line: read through heal-board.py's parser (a folded title whole, escapes decoded), every whitespace
# run (a tab, a line break) as one space. A file the parser can't read falls back to the `fm_value` line read, so it still prints (a title
# decoded by lib.sh scalar_text).
# A card with a `priority` label ends its line with `  priority: <text> (<rank>)` (its lowest rank; `(-)` = no readable rank); a card with none
# prints as before. Cards still print by `order`, never re-sorted by priority; apply the pick order (references/reading.md) from the ranks.
# A key written twice in one frontmatter (`title`, `cite-as`, `order`, the board `id`) reads from its last occurrence, as the app does; the
# fallback line read stays first-wins (no parse to say which is last). lib.sh reads `title`, `cite-as` and `order` last too (fm_title,
# cite_of, fm_last), and the fallback line read takes lib.sh's line and key rule (FM_KEY_AWK): a CR before a LF dropped, blanks before the
# colon, a key in one pair of quotes.
# One python3 pass for the whole board; priorities_of (lib.sh) runs once, joined by card folder name.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# Exit: exit 0 read; exit 1 not a board, or a guide below the floor (lib.sh guide_floor); exit 2 usage or setup (no argument, an unknown argument, python3 or heal-board.py missing: one stderr line).
[ $# -eq 1 ] && [ "${1#-}" = "$1" ] || { echo "usage: read-board.sh <board>" >&2; exit 2; }
BOARD="$1"
[ -f "$BOARD/index.md" ] || { echo "read-board.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1
command -v python3 >/dev/null || { echo "read-board.sh: python3 not found" >&2; exit 2; }
[ -r "$LIB_DIR/heal-board.py" ] || { echo "read-board.sh: cannot read $LIB_DIR/heal-board.py: install the skills side by side" >&2; exit 2; }

# priorities: `<card path>\t<text>\t<rank>` per card with a priority, read as a file (a board of priorities could overflow an env var)
python3 -B - "$LIB_DIR/heal-board.py" "$BOARD" <(priorities_of "$BOARD"/*/*/index.md 2>/dev/null || true) <<'EOF'
import importlib.util, math, os, signal, subprocess, sys
signal.signal(signal.SIGPIPE, signal.SIG_DFL)   # a closed pipe ends the read quietly, as the shell's printf did
spec = importlib.util.spec_from_file_location("heal_board", sys.argv[1]); hb = importlib.util.module_from_spec(spec); spec.loader.exec_module(hb)
board = sys.argv[2]
LIB = os.path.join(os.path.dirname(sys.argv[1]), "lib.sh")
BOM = b"\xef\xbb\xbf"

def dec(b):
    return b.decode("utf-8", "surrogateescape")

def fm_value(path, key):
    """lib.sh fm_value: the raw text after the colon on the first frontmatter line of that key (lib.sh FM_KEY_AWK), leading blanks dropped; '' if none."""
    try:
        with open(path, "rb") as f:
            lines = [l[:-1] if l.endswith(b"\r") else l for l in f.read().split(b"\n")]
    except OSError:
        return ""
    if lines[0].startswith(BOM):
        lines[0] = lines[0][len(BOM):]
    if lines[0] != b"---":
        return ""
    k = key.encode()
    for line in lines[1:]:
        if line == b"---":
            break
        n = line.find(b":")
        name = line[:n].rstrip(b" \t")
        if len(name) >= 2 and name[:1] in (b'"', b"'") and name.find(name[:1], 1) == len(name) - 1:
            name = name[1:-1]
        if n > 0 and name == k:
            return dec(line[n + 1:].lstrip(b" \t"))
    return ""

def doc(path):
    try:
        return hb.Doc(path)
    except Exception:
        return None

def parsed(d, key):
    """(value, True) for a key the parser reads, else (None, False)."""
    if d is None or not d.has(key):
        return None, False
    try:
        return d.last(key), True
    except Exception:
        return None, False

def raw(d, path, key):
    """The key's text as written: from the parsed file's own last line (a CRLF file too), else the fm_value line read."""
    ls = next((ls for k, ls in reversed(d.spans) if k == key), None) if d is not None else None
    if ls:
        return ls[0].split(":", 1)[1].lstrip(" \t")
    return fm_value(path, key)

def flat(s):
    return " ".join(s.split())

def title_of(d, path):
    v, ok = parsed(d, "title")
    if ok and isinstance(v, str):
        return flat(v)
    s = raw(d, path, "title")   # fallback: lib.sh scalar_text over the line read (one bash call: the decoder lives in lib.sh alone); a parsed file's last line, fm_value only for an unparsed one
    r = subprocess.run(["bash", "-c", '. "$1"; scalar_text "$2"', "_", LIB, s], stdout=subprocess.PIPE)
    return flat(dec(r.stdout) if r.returncode == 0 else s)

def cite_of(d, path):
    v, ok = parsed(d, "cite-as")
    if ok and isinstance(v, str):
        return flat(v)
    s = raw(d, path, "cite-as").rstrip()   # fallback: lib.sh cite_of, from the parsed file's last line
    if s[:1] in ("\"", "'"):
        s = s[1:]
    if s[-1:] in ("\"", "'"):
        s = s[:-1]
    return flat(s)

def order_key(d, path):
    """(0, order) for a numeric `order`, else (1, 0): sorts last."""
    v, ok = parsed(d, "order")
    if not ok:
        raw = fm_value(path, "order")
        try:
            v = hb.inline(raw) if raw else None
        except Exception:
            v = None
    v = hb.yaml_number(v)
    try:
        if v is not None and math.isfinite(float(v)):
            return (0, float(v))
    except OverflowError:
        pass
    return (1, 0.0)

def entries(parent):
    """[(sort key, name, path, doc)] for the non-dot folders holding an index.md, in reading order."""
    out = []
    try:
        names = os.listdir(parent)
    except OSError:
        return out
    for name in names:
        p = os.path.join(parent, name)
        f = os.path.join(p, "index.md")
        if name.startswith(".") or not os.path.isdir(p) or not os.path.isfile(f):
            continue
        d = doc(f)
        out.append((order_key(d, f) + (name,), name, f, d))
    out.sort(key=lambda e: e[0])
    return out

pri = {}
with open(sys.argv[3], "rb") as fh:
    for line in fh.read().split(b"\n"):
        parts = dec(line).split("\t")
        if len(parts) >= 3:
            segs = parts[0].split("/")
            if len(segs) >= 2:
                pri.setdefault(segs[-2], (parts[1], parts[2]))

out = []
bf = os.path.join(board, "index.md")
bd = doc(bf)
out.append("%s  [%s]\n" % (title_of(bd, bf), raw(bd, bf, "id")))
for _, _, lf, ld in entries(board):
    lane = os.path.dirname(lf)
    out.append("\n== %s (order %s)\n" % (title_of(ld, lf), raw(ld, lf, "order") or "999999999"))
    for _, cid, cf, cd in entries(lane):
        co = raw(cd, cf, "order") or "999999999"
        pad = " " * max(0, 8 - len(co.encode("utf-8", "surrogateescape")))   # printf %-8s: bytes
        c = cite_of(cd, cf)
        t = title_of(cd, cf)
        p = pri.get(cid)
        out.append("   %s%s %s  [%s]%s\n" % (co, pad, "%s: %s" % (c, t) if c else t, cid[:8], "  priority: %s (%s)" % p if p else ""))
sys.stdout.buffer.write("".join(out).encode("utf-8", "surrogateescape"))
EOF
