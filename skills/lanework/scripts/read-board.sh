#!/bin/bash
# read-board.sh: print a board in reading order: lanes by `order`, cards by `order` within each.
# usage: read-board.sh "<path>/<Name>.lanework"
# Missing or non-numeric `order` sorts last; ties go by folder name (references/reading.md § Order). `order` and the board `id` print as
# written, a missing `order` as 999999999. A card id prints as its first 8 characters. Dot-folders (.schema, .log, .trash) are skipped.
# Titles and ids only, a card's `cite-as` before its title as `<citation>: <title>`; read the bodies next (references/reading.md).
# Titles and `cite-as` print on one line, as the validator reads them (a folded one whole, escapes decoded), every whitespace run (a tab, a
# line break) as one space.
# A card with a `priority` label ends its line with `  priority: <text> (<rank>)` (its lowest rank; `(-)` = no readable rank); a card with none
# prints as before. Cards still print by `order`, never re-sorted by priority; apply the pick order (references/reading.md) from the ranks.
# Read through the shared frontmatter reader (lib.sh fm_lib, frontmatter.py). A file outside the written form, or one that cannot be read,
# is never read: it is named on stderr (`read-board.sh: <path>:<line>: <rule>: <the written form>; unread`) and prints in its place as
# `unread (<line>: <rule>)` (`unread` alone when it cannot be read), last in its lane or board since its order is unknown; the rest prints
# and the exit stays 0. A card: `   -        unread (...)  [<id8>]`. A lane: `== unread (...) [<id8>]`, its cards still listed. The board's
# own index.md: `unread (...)  [-]` as the first line.
# One python3 start for the whole board.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# Exit: exit 0 read; exit 1 not a board, or a guide below the floor (lib.sh guide_floor); exit 2 usage or setup (no argument, an unknown argument, python3 or heal-board.py missing: one stderr line).
[ $# -eq 1 ] && [ "${1#-}" = "$1" ] || { echo "usage: read-board.sh <board>" >&2; exit 2; }
BOARD="$1"
[ -f "$BOARD/index.md" ] || { echo "read-board.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1
command -v python3 >/dev/null || { echo "read-board.sh: python3 not found" >&2; exit 2; }
[ -r "$LIB_DIR/heal-board.py" ] || { echo "read-board.sh: cannot read $LIB_DIR/heal-board.py: install the skills side by side" >&2; exit 2; }

fm_lib script "$BOARD" 4<<'EOF'
import signal
signal.signal(signal.SIGPIPE, signal.SIG_DFL)   # a closed pipe ends the read quietly
board = args[0]

def unread(why):
    return "unread (%s)" % why if why else "unread"

def entries(parent):
    """([(name, folder, document or None, why)] in reading order, an unread one last; [what could not be looked into])."""
    found, blocked = members(parent)
    rows = []
    for name, folder in found:
        d, why = looked(os.path.join(folder, "index.md"))
        rows.append((order_key(d[2]) if d else (2, 0.0), name, folder, d, why))
    rows.sort(key=lambda r: r[:2])
    return [r[1:] for r in rows], blocked

def emit(line):
    sys.stdout.buffer.write(raw(line + "\n"))

def named(path, parent):   # the folder a blocked path stands for, as an id
    return os.path.basename(path if path == parent else os.path.dirname(path))[:8]

d, why = looked(os.path.join(board, "index.md"))
emit("%s  [%s]" % (flat_value(d, "title"), raw_value(d, "id")) if d else "%s  [-]" % unread(why))
lanes, blocked = entries(board)
for name, lane, d, why in lanes:
    emit("")
    emit("== %s (order %s)" % (flat_value(d, "title"), raw_value(d, "order") or "999999999") if d else "== %s [%s]" % (unread(why), name[:8]))
    cards, hidden = entries(lane)
    for cid, folder, d, why in cards:
        if d is None:
            emit("   -        %s  [%s]" % (unread(why), cid[:8]))
            continue
        co = raw_value(d, "order") or "999999999"
        pad = " " * max(0, 8 - len(raw(co)))   # printf %-8s: bytes
        cite, title = flat_value(d, "cite-as"), flat_value(d, "title")
        p = priority(os.path.join(folder, "index.md"), d[2])
        tail = ""
        if p:
            text, rank = p
            shown = "-" if rank is None else int(rank) if rank == int(rank) and abs(rank) < 1e15 else repr(rank)
            tail = "  priority: %s (%s)" % (text, shown)
        emit("   %s%s %s  [%s]%s" % (co, pad, "%s: %s" % (cite, title) if cite else title, cid[:8], tail))
    for path in hidden:   # a card, or the lane's own listing, that could not be looked into
        emit("   -        unread  [%s]" % named(path, lane))
for path in blocked:
    emit("")
    emit("== unread [%s]" % named(path, board))
EOF
