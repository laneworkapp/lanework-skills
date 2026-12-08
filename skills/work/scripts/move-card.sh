#!/bin/bash
# move-card.sh: move one card to another lane, stamped by the caller.
# usage: move-card.sh <board> <card-uuid-or-prefix> <lane-title> --model m [--name n] [--session s]
#          [--comment F] [--top|--bottom|--order N]
# The card is found in any lane by its uuid or a lowercase prefix of 8+ characters: exactly one match.
# Rewrites `modified` whole (`at` from the clock, `by` from the caller, any old `by` replaced; a card
# the owner filed has none) and `order`: the lane's max + 1024 (--bottom, the default), or half the
# lane's lowest with --top (lowest - 1024 when that is 0 or less; 1024 in an empty lane), or N with --order (a number: a card put back
# where it was, as start-card.sh's undo does). `waiting` is never touched. Every other line stays byte for byte, except that the indented
# continuation lines of a block-form `order` or `modified` go with their key; a missing `order` or `modified` goes in above the stamps
# (lanework/scripts/frontmatter.py's splice).
# --comment F posts F through post-comment.sh with the same `by`, only once every refusal below has passed
# (just before the first `mv`); a validator failure after the `mv` leaves it posted. Staged outside the board, then one `mv` of the
# card's folder, then the board's validator on the card (lib.sh board_tool; skipped with a note when the board
# has none), which also runs on the card as read, before anything is written. Prints the card's new path. No git, no commit.
# Exit 2, nothing written: no model (--model, else CLAUDE_MODEL), a bad flag, fewer than 3 arguments, an id that is not a lowercase uuid or a prefix of 8+ characters, no match or several. Exit 1, nothing written: not a
# board, a guide below the floor (lib.sh guide_floor), an unreadable --comment, the card's index.md starting with a UTF-8 byte-order mark (lib.sh bom_free, ahead of the lease check), a folder at the board's top level that cannot be read (a lane or not: any may hold the card), a lane holding a match whose index.md cannot be read or is outside the written form (the file named; lib.sh fm_lib get), no such lane, the card already in that lane (a reorder rewrites `order` only), a card folder of that id already in the destination, no frontmatter,
# a triple brace after the restamp, the comment refused, the validator failing on the card as read. Exit 1 after the `mv`: the validator failed on
# the card, or printed a DEPRECATED line the move introduced (lib.sh deprecated_new). A DEPRECATED line the card already carried before the move is
# left as written: one note on stderr naming lanework/scripts/heal-board.py, exit 0.
# The lease (lanework/references/lease.md), after the refusals above and before anything is
# written: with CLAUDE_CODE_SESSION_ID set (never --session), `lanework/scripts/lease.sh check`. Held or
# never held: move. Never held and the lane a working lane (lanework/scripts/lib.sh WORKING_LANES: Active, Working): one note on
# stderr, once the card is in, that it went in unstaked; the move as ever (same exit, same stdout): start a card with start-card.sh. Lost: lease.sh posts the Lease lost record; nothing moved, no --comment, exit 3
# (also exit 3 when post-comment.sh reports the lease lost for --comment).
# No session id, or no lanework/scripts/lease.sh beside work (one note on stderr): no check. Another
# check failure: exit 1, nothing written. No release here.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
USAGE="move-card.sh <board> <card-uuid-or-prefix> <lane-title> --model m [--name n] [--session s] [--comment F] [--top|--bottom|--order N]"
[ $# -ge 3 ] || { echo "usage: $USAGE" >&2; exit 2; }
BOARD="$1"; PREFIX="$2"; LANE_TITLE="$3"; shift 3
MODEL=""; NAME="claude"; SESSION=""; COMMENT=""; PLACE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --model)   need_value "$@"; MODEL="$2"; shift 2 ;;
    --name)    need_value "$@"; NAME="$2"; shift 2 ;;
    --session) need_value "$@"; SESSION="$2"; shift 2 ;;
    --comment) need_value "$@"; COMMENT="$2"; shift 2 ;;
    --top|--bottom) [ -z "$PLACE" ] || [ "$PLACE" = "$1" ] || { echo "move-card.sh: one of --top, --bottom, --order" >&2; exit 2; }; PLACE="$1"; shift ;;
    --order) need_value "$@"; [ -z "$PLACE" ] || { echo "move-card.sh: one of --top, --bottom, --order" >&2; exit 2; }
      [[ "$2" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || { echo "move-card.sh: --order wants a number, got: '$2'" >&2; exit 2; }; PLACE=--order; ORDER="$2"; shift 2 ;;
    *) echo "move-card.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done
require_model move-card.sh "$USAGE"
stamp_args_ok "$NAME" "$MODEL" "$SESSION"
[[ "$PREFIX" =~ ^[0-9a-f-]{8,36}$ ]] || { echo "move-card.sh: want a lowercase card uuid or a prefix of 8+ characters, got: '$PREFIX'" >&2; exit 2; }
[ -f "$BOARD/index.md" ] || { echo "move-card.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1
[ -z "$COMMENT" ] || [ -r "$COMMENT" ] || { echo "move-card.sh: cannot read --comment $COMMENT" >&2; exit 1; }
if [ -n "$COMMENT" ]; then   # the one read of --comment, gated before the move (lib.sh input_free); post-comment.sh posts the copy
  CCOPY=$(mktemp "${TMPDIR:-/tmp}/move-comment.XXXXXX"); trap 'rm -f "$CCOPY"' EXIT
  cat "$COMMENT" > "$CCOPY" || { echo "move-card.sh: cannot read --comment $COMMENT" >&2; exit 1; }
  input_free --file "$CCOPY" --as "$COMMENT" || exit 1
fi

# find_card: the one card folder whose name starts with the prefix, in any lane; exit 2 unless exactly one
# Any folder at the board's top level it cannot read (a lane or not: any may hold the card) refuses the move (exit 1, the folder named). A
# lane holding a match is decided from: its index.md unreadable or outside the written form refuses the move (exit 1, the file named); a
# lane with no match is never read
find_card() {
  local lane c hits=() cands n k
  for lane in "$BOARD"/*/; do
    lane="${lane%/}"
    [ -r "$lane" ] && [ -x "$lane" ] || { echo "move-card.sh: $lane: cannot be read; nothing written" >&2; exit 1; }
    [ -f "$lane/index.md" ] || continue
    cands=()
    for c in "$lane/$PREFIX"*/; do
      c="${c%/}"; [ -f "$c/index.md" ] && cands+=("$c")
    done
    [ ${#cands[@]} -gt 0 ] || continue
    k=$(fm_lib get "$lane/index.md" kind) || exit 1   # lib.sh fm_lib get: refused or unreadable, named
    [ "$k" != lane ] || hits+=("${cands[@]}")
  done
  n=${#hits[@]}
  [ "$n" -eq 1 ] || { echo "move-card.sh: $n cards match '$PREFIX' on the board; need exactly one" >&2; exit 2; }
  printf '%s' "${hits[0]}"
}
# low_order <lane>: the lowest numeric order among the lane's cards, empty when none
low_order() {
  local f o min=""
  for f in "$1"/*/index.md; do
    [ -f "$f" ] || continue
    o=$(fm_value "$f" order)
    case "$o" in ''|*[!0-9.-]*) continue ;; esac
    if [ -z "$min" ] || awk -v a="$o" -v b="$min" 'BEGIN{exit !(a<b)}'; then min="$o"; fi
  done
  printf '%s' "$min"
}

CARD=$(find_card); CID=$(basename "$CARD")
bom_free "$CARD/index.md" || exit 1   # a card that starts with a byte-order mark: never written (lib.sh bom_free)
DEST=$(lane_by_title "$BOARD" "$LANE_TITLE") || { echo "move-card.sh: no lane \"$LANE_TITLE\" on $BOARD" >&2; exit 1; }
[ "$(dirname "$CARD")" != "$DEST" ] || { echo "move-card.sh: ${CID:0:8} is already in $LANE_TITLE; a reorder rewrites order only" >&2; exit 1; }
[ ! -e "$DEST/$CID" ] || { echo "move-card.sh: $DEST/$CID already exists" >&2; exit 1; }

[ "$(head -1 "$CARD/index.md")" = "---" ] || { echo "move-card.sh: $CARD/index.md has no frontmatter; nothing written" >&2; exit 1; }   # before the validator, which would only say the delimiter is missing
fm_free "$CARD/index.md" || exit 1   # a card outside the written form: never written (lib.sh fm_free)
VAL=$(board_tool "$BOARD" lanework-validate.py); BEFORE=""
if [ -f "$VAL" ]; then   # the card as read: invalid already = refused, so a move never half-completes
  BEFORE=$(python3 -I "$VAL" "$CARD/index.md" 2>&1) || { printf '%s\n' "$BEFORE" >&2; echo "move-card.sh: the card fails the board's validator as read: $CARD; nothing moved" >&2; exit 1; }
fi

if [ "$PLACE" = --order ]; then :
elif [ "$PLACE" = --top ]; then
  LOW=$(low_order "$DEST")
  if [ -z "$LOW" ]; then ORDER=1024
  else ORDER=$(awk -v m="$LOW" 'BEGIN{ if (m > 0) printf "%.15g\n", m/2; else printf "%.15g\n", m-1024 }'); fi
else
  ORDER=$(next_order "$DEST")
fi

LEASE="$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lease.sh"; UNSTAKED=""
if [ -n "${CLAUDE_CODE_SESSION_ID:-}" ] && [ ! -f "$LEASE" ]; then
  side_note "move-card.sh: note: no lanework/scripts/lease.sh beside work; the lease is not checked"
elif [ -n "${CLAUDE_CODE_SESSION_ID:-}" ]; then
  rc=0; "$LEASE" check "$BOARD" "$CID" --model "$MODEL" --name "$NAME" >/dev/null || rc=$?
  case $rc in
    0) ;;
    4) ! is_working_lane "$LANE_TITLE" || UNSTAKED=1 ;;   # the note, once the card is in
    3) echo "move-card.sh: this session's lease on ${CID:0:8} is lost (the Lease lost record is on the card); nothing moved" >&2; exit 3 ;;
    *) echo "move-card.sh: lease.sh check failed (exit $rc); nothing moved" >&2; exit 1 ;;
  esac
fi

BY=$(by_of "$NAME" "$MODEL" "$SESSION")

NOW=$(now_utc)
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/work-move.XXXXXX"); trap 'rm -rf "$STAGE"; rm -f "${CCOPY:-}"' EXIT
CARD=$(find_card)   # fresh, in the same command as the write
bom_free "$CARD/index.md" || exit 1
fm_free "$CARD/index.md" || exit 1
# frontmatter only, through the splice (lib.sh fm_lib splice): order and modified rewritten whole (a block form's lines go with the key),
# a missing one added above the stamps; every other line byte for byte, the card's line end kept
cat "$CARD/index.md" > "$STAGE/index.md"   # not cp: a card's mode stays off the staged copy
fm_lib splice "$STAGE/index.md" order "order: $ORDER" modified "modified: {at: $NOW, by: $BY}" || exit 1
if ! stamp_lines_ok "$STAGE/index.md" order modified; then echo "move-card.sh: triple brace after the restamp; nothing written" >&2; exit 1; fi
[ "$(head -1 "$STAGE/index.md")" = "---" ] || { echo "move-card.sh: $CARD/index.md has no frontmatter; nothing written" >&2; exit 1; }

if [ -n "$COMMENT" ]; then
  rc=0; "$(dirname "${BASH_SOURCE[0]}")/post-comment.sh" "$BOARD" "$CID" --body "$CCOPY" --model "$MODEL" --name "$NAME" ${SESSION:+--session "$SESSION"} >/dev/null || rc=$?
  case $rc in
    0) ;;
    3) echo "move-card.sh: this session's lease on ${CID:0:8} is lost; nothing moved" >&2; exit 3 ;;
    *) echo "move-card.sh: the comment was refused; card not moved" >&2; exit 1 ;;
  esac
fi
mv "$STAGE/index.md" "$CARD/index.md"
mv "$CARD" "$DEST/$CID"
# side_note (lib.sh): a note that cannot be written is dropped, exit and stdout unchanged
[ -z "$UNSTAKED" ] || side_note "move-card.sh: note: ${CID:0:8} went into $LANE_TITLE unstaked: this session holds no lease on it (never-held); start a card with work/scripts/start-card.sh"
if [ -f "$VAL" ]; then
  rc=0; OUT=$(python3 -I "$VAL" "$DEST/$CID/index.md" 2>&1) || rc=$?
  NEW=$(deprecated_new "$BEFORE" "$OUT")
  if [ "$rc" -ne 0 ] || [ -n "$NEW" ]; then printf '%s\n' "$OUT" >&2; echo "move-card.sh: the card fails the board's validator: $DEST/$CID" >&2; exit 1; fi
  ! grep -q '^DEPRECATED ' <<<"$OUT" || side_note "move-card.sh: note: ${CID:0:8} carries DEPRECATED keys it already had, left as written; heal apart with lanework/scripts/heal-board.py"
else
  side_note "move-card.sh: note: no .bin/lanework-validate.py on the board; card not validated"
fi
sign_board "$BOARD"
printf '%s\n' "$DEST/$CID"
