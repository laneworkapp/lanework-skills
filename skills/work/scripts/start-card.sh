#!/bin/bash
# start-card.sh: start a work order in one call: stake the card's lease, move it into the board's working lane, post its START.
# usage: start-card.sh <board> <card-uuid> --comment F --model m [--name n] [--session s]
# F = the START record (references/writing.md § START), a bare body: its first non-blank line opens with START
# (lanework/scripts/lib.sh START_ERE), not a shaping start. F is read once, into a temp copy (start-card-comment.*, removed on
# every exit; a SIGKILL leaves it), so a pipe or /dev/stdin lands whole. The working lane: the first of lib.sh WORKING_LANES the board has (Active).
# The source lane: on a board with an Approved lane, the card must be in Approved, or already in the working lane (a re-start); a
# board with no Approved lane: any lane, unchecked (a board that renames its queue loses this gate). Steps, each by the existing
# script: lanework/scripts/lease.sh stake (lanework/references/lease.md); move-card.sh into the working lane (none on a
# re-start); then post-comment.sh --body F, after the move, as plan/scripts/claim-ticket.sh posts its record. The holder is
# CLAUDE_CODE_SESSION_ID, never --session (a stamp label). Prints "started <id8> in <lane>" and the card's lanework:// link; a
# takeover's `prior:` line first.
# Exit 2, nothing written: usage (a missing positional, flag or flag value, no --comment, an unknown flag), no model (--model, else
# CLAUDE_MODEL), a stamp value lib.sh stamp_args_ok refuses.
# Exit 1, nothing written: not a board, a guide below the floor (lib.sh guide_floor), not a lowercase card uuid, no such card or several, a card that starts with a UTF-8 byte-order mark (lib.sh bom_free),
# the card's lane index.md, the card or a comment on it outside the written form or that cannot be read (the file named; lib.sh fm_lib get, fm_free, thread_of_card;
# a card that moves lanes while they are read is found again and read there, up to 10 times), an unreadable --comment or one that is
# no start record, no working lane, a plan board (a Frontier lane: plan/scripts/claim-ticket.sh takes its tickets), the card in a lane
# other than Approved or the working lane (the lane named), no CLAUDE_CODE_SESSION_ID or no CLAUDE_PID (no session, no lease), no
# lanework/scripts/lease.sh beside work; the stake refused (another session holds the card; lease.sh names it on stderr; a takeover
# notice it posted stays).
# Exit 3: this session's lease on the card is lost (lease.sh stake, move-card.sh or post-comment.sh said so; the Lease lost record is on the card).
# Exit 1 after the stake: the move or the record failed (that script's message on stderr). A signal (INT, TERM, HUP): the signal's
# code, stdout empty, the stderr line says whether the card started. The EXIT trap (also on a signal; a SIGKILL skips it) ignores
# further INT, TERM and HUP, so an undo once begun finishes; it waits out the step then running, then reads the board, never a
# flag. A comment new since the call began that opens with F's first line = the start landed (a signal while post-comment.sh
# ran): card and lease kept, nothing undone; a thread it cannot read then (lib.sh thread_of_card) is no answer either way: nothing undone,
# the line says so. Else undone, best effort: a card this call moved goes back to its source lane at its old order (move-card.sh --order), then a lease
# this call staked is released; one this session held before the call is kept, and so is this call's when the move back fails
# (the session that tidies the card holds it). One stderr line, each clause read from the board then: started or not, the card's
# lane, the lease, the START. So a failed start leaves no START without a lease and no lease of its own without a START, except a
# failed move back: the card in the working lane under this call's lease, no START.
# A stake over a lapsed lease waits for the takeover notice (2 min): give the call a timeout over that.
set -euo pipefail
HERE="$(dirname "${BASH_SOURCE[0]}")"
. "$HERE/../../lanework/scripts/lib.sh"
USAGE='start-card.sh <board> <card-uuid> --comment F --model m [--name n] [--session s]'
[ $# -ge 2 ] || { echo "usage: $USAGE" >&2; exit 2; }
BOARD="$1"; CID="$2"; shift 2
MODEL=""; NAME="claude"; SESSION=""; COMMENT=""
while [ $# -gt 0 ]; do
  case "$1" in
    --comment) need_value "$@"; COMMENT="$2"; shift 2 ;;
    --model)   need_value "$@"; MODEL="$2"; shift 2 ;;
    --name)    [ $# -ge 2 ] || need_value "$@"; NAME="$2"; shift 2 ;;
    --session) need_value "$@"; SESSION="$2"; shift 2 ;;
    *) echo "start-card.sh: unknown argument: $1" >&2; echo "usage: $USAGE" >&2; exit 2 ;;
  esac
done
require_model start-card.sh "$USAGE"
stamp_args_ok "$NAME" "$MODEL" "$SESSION"
[ -n "$COMMENT" ] || { echo "start-card.sh: no --comment: the START record" >&2; echo "usage: $USAGE" >&2; exit 2; }
[ -f "$BOARD/index.md" ] || { echo "start-card.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1
[[ "$CID" =~ ^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$ ]] || { echo "start-card.sh: not a lowercase card uuid: $CID" >&2; exit 1; }
[ -r "$COMMENT" ] || { echo "start-card.sh: cannot read --comment $COMMENT" >&2; exit 1; }
# the one read of --comment: a pipe or /dev/stdin is drained by it, so the first-line test and post-comment.sh read the copy
COPY=$(mktemp "${TMPDIR:-/tmp}/start-card-comment.XXXXXX") || { echo "start-card.sh: cannot read --comment $COMMENT" >&2; exit 1; }
trap 'rm -f "$COPY"' EXIT
cat -- "$COMMENT" >"$COPY" 2>/dev/null || { echo "start-card.sh: cannot read --comment $COMMENT" >&2; exit 1; }
input_free --file "$COPY" --as "$COMMENT" || exit 1   # the input gate, before the stake (lib.sh input_free)
FIRST=$(awk 'NF { sub(/\r$/, ""); print; exit }' "$COPY")
LOWER=$(printf '%s' "$FIRST" | tr 'A-Z' 'a-z')
if ! [[ $FIRST =~ $START_ERE ]] || [[ $LOWER =~ $SHAPE_ERE ]]; then
  echo "start-card.sh: --comment is no START record (its first line opens with START:, work/references/writing.md § START); nothing written" >&2; exit 1
fi
! lane_by_title "$BOARD" Frontier >/dev/null || { echo "start-card.sh: a plan board: claim a ticket with plan/scripts/claim-ticket.sh; nothing written" >&2; exit 1; }
DEST=$(working_lane "$BOARD") || { echo "start-card.sh: no working lane ($(printf '%s' "$WORKING_LANES" | paste -sd, - | sed 's/,/, /g')) on $BOARD; nothing written" >&2; exit 1; }
LANE=$(scalar_text "$(fm_value "$DEST/index.md" title)")
# the card, its source lane and its thread, read again from the top when the card moved lanes while they were read (the thread read
# finds it elsewhere, lib.sh thread_of_card), up to 10 times
for try in 1 2 3 4 5 6 7 8 9 10 11; do
  N=$(ls "$BOARD"/*/"$CID"/index.md 2>/dev/null | grep -c . || true)
  [ "$N" = 1 ] || { echo "start-card.sh: $N cards $CID on the board; need exactly one" >&2; exit 1; }
  SRC=$(dirname "$(dirname "$(ls "$BOARD"/*/"$CID"/index.md)")")
  SRCT=$(fm_lib get "$SRC/index.md" title) || exit 1   # the source lane decides the Approved gate: refused or unreadable, named (lib.sh fm_lib get)
  bom_free "$SRC/$CID/index.md" || exit 1   # a card that starts with a byte-order mark: never staked, moved or recorded (lib.sh bom_free)
  fm_free "$SRC/$CID/index.md" || exit 1   # nor one outside the written form (lib.sh fm_free)
  thread_of_card "$BOARD" "$CID" || exit 1   # nor one whose thread the START is posted on cannot be read: a comment refused or unreadable, or the card gone (lib.sh thread_of_card)
  [ "$TH_CARD" != "$SRC/$CID" ] || break
  [ "$try" -lt 11 ] || { echo "start-card.sh: ${CID:0:8} moved lanes under each read; nothing written" >&2; exit 1; }
done
ALREADY=""; [ "$SRC" != "$DEST" ] || ALREADY=1
if [ -z "$ALREADY" ] && lane_by_title "$BOARD" Approved >/dev/null && [ "$SRCT" != Approved ]; then
  echo "start-card.sh: ${CID:0:8} is in ${SRCT:-a lane with no title}, not Approved: a card starts from Approved (or re-starts in $LANE); nothing written" >&2; exit 1
fi

LEASE="$HERE/../../lanework/scripts/lease.sh"
[ -n "${CLAUDE_CODE_SESSION_ID:-}" ] || { echo "start-card.sh: no CLAUDE_CODE_SESSION_ID: no session id, no lease, no start (--session is only a stamp label); nothing written" >&2; exit 1; }
[ -n "${CLAUDE_PID:-}" ] || { echo "start-card.sh: no CLAUDE_PID: the lease's timer needs the session's process; nothing written" >&2; exit 1; }
[ -f "$LEASE" ] || { echo "start-card.sh: no lanework/scripts/lease.sh beside work: no lease, no start; nothing written" >&2; exit 1; }

# a lease this session held before the call (a re-start, a renewal) is never released by a failure here
HOLDER=$("$LEASE" list "$BOARD" | awk -F'\t' -v c="$CID" '$1 == c { print $2 }')
FRESH=""; STAKING=""; LANDED=""; CHILD=""
case "$HOLDER" in *"($CLAUDE_CODE_SESSION_ID)") ;; *) FRESH=1 ;; esac
ORDER=$(fm_lib get "$SRC/$CID/index.md" order) || exit 1; [[ "$ORDER" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || ORDER=""
PRE=$(ls "$SRC/$CID/comments" 2>/dev/null || true)   # the thread before this call: a START folder not in it is this call's
# card_dir: the card's folder now (empty unless exactly one); lane_now: its lane's title; lease_now: its lease from lease.sh list
card_dir() { local m; m=$(ls "$BOARD"/*/"$CID"/index.md 2>/dev/null || true); [ "$(printf '%s' "$m" | grep -c . || true)" = 1 ] && dirname "$m"; }
lane_now() { local d; d=$(card_dir) || { echo "no one card of that id"; return 0; }; scalar_text "$(fm_value "$(dirname "$d")/index.md" title)"; }
lease_now() { local h; h=$("$LEASE" list "$BOARD" 2>/dev/null | awk -F'\t' -v c="$CID" '$1 == c { print $2 }' || true)
  case "$h" in "") echo none ;; *"($CLAUDE_CODE_SESSION_ID)") echo "this session's" ;; *) echo "held by $h" ;; esac; }
# my_start: the id of a comment new since PRE whose body opens with F's first line (the START this call posted); exit 1 when none (the
# card gone from the board too), 2 when the thread cannot be read (lib.sh thread_of_card: a comment refused or unreadable; a card that moved
# lanes is found again), so nothing is decided from it
my_start() { local rc=0 id
  thread_of_card "$BOARD" "$CID" 2>/dev/null || rc=$?
  case $rc in 0) ;; 2) return 1 ;; *) return 2 ;; esac
  id=$(LW_PRE="$PRE" LW_FIRST="$(show_name "$FIRST")" awk -F'\t' 'BEGIN { n = split(ENVIRON["LW_PRE"], p, "\n"); for (i = 1; i <= n; i++) pre[p[i]] = 1 }
    $1 != "" && !($1 in pre) && $6 == ENVIRON["LW_FIRST"] { print $1; exit }' <<<"$TH_ROWS")
  [ -n "$id" ] || return 1
  printf '%s' "$id"; }
# the EXIT trap, from the board: a START of this call's = landed, nothing undone. Else the card back to its source lane at its old
# order if this call moved it, then the release of what this call staked (kept when the move back failed). A stake that never landed
# leaves nothing of this session's: release then refuses another session's lease (exit 1), a lost one (3) or a usage it shares with
# the stake (2), writing nothing, quiet
cleanup() {
  trap '' INT TERM HUP   # an undo once begun finishes: a second signal is ignored
  rm -f "${OUTF:-}"
  [ -z "$CHILD" ] || wait "$CHILD" 2>/dev/null || true   # a signal mid-step: the step finishes first, then the board is read
  rm -f "$COPY"   # after the wait: post-comment.sh may not have opened the copy yet
  [ -n "$STAKING" ] && [ -z "$LANDED" ] || return 0
  local r=0 st note="" back=1 mr=0
  st=$(my_start) || mr=$?
  if [ "$mr" = 0 ]; then
    echo "start-card.sh: ${CID:0:8} started, interrupted after the record: in $(lane_now), lease $(lease_now), START $st; nothing undone" >&2
    return 0
  fi
  if [ "$mr" = 2 ]; then   # the thread cannot be read: whether the START landed is unknown, so nothing is undone
    echo "start-card.sh: ${CID:0:8}: its thread cannot be read, so whether the START landed is unknown: in $(lane_now), lease $(lease_now); nothing undone" >&2
    return 0
  fi
  if [ -z "$ALREADY" ] && [ -f "$DEST/$CID/index.md" ]; then
    "$HERE/move-card.sh" "$BOARD" "$CID" "$SRCT" ${ORDER:+--order "$ORDER"} --model "$MODEL" --name "$NAME" ${SESSION:+--session "$SESSION"} >/dev/null 2>&1 || r=$?
    [ ! -f "$DEST/$CID/index.md" ] || { back=""; note=" (the move back failed, exit $r: this call's lease not released, for the tidy-up)"; }
  fi
  if [ -n "$FRESH" ] && [ -n "$back" ]; then
    r=0; "$LEASE" release "$BOARD" "$CID" --model "$MODEL" --name "$NAME" >/dev/null 2>&1 || r=$?
    case $r in 0|1|2|3) ;; *) note=" (the release failed, exit $r: lanework/scripts/lease.sh release by hand)" ;; esac
  fi
  echo "start-card.sh: ${CID:0:8} not started: in $(lane_now), lease $(lease_now), no START by this call$note" >&2
}
trap cleanup EXIT
# the stake, the move and the record each run as a child this shell waits on, so a signal to this shell alone lets the trap wait the
# child out and read what it left (a foreground child would run on while the trap undid around it)
OUTF=$(mktemp "${TMPDIR:-/tmp}/start-card.XXXXXX")
STAKING=1   # before the stake, so a call ended while the stake runs still releases what it left, once the stake is done
rc=0; "$LEASE" stake "$BOARD" "$CID" --model "$MODEL" --name "$NAME" >"$OUTF" & CHILD=$!
wait "$CHILD" || rc=$?; CHILD=""; OUT=$(cat "$OUTF")
case $rc in
  0) ;;
  3) echo "start-card.sh: this session's lease on ${CID:0:8} is lost; nothing else written" >&2; exit 3 ;;
  *) echo "start-card.sh: ${CID:0:8} not started: lease.sh stake exit $rc; nothing else written" >&2; exit 1 ;;
esac
grep '^prior: ' <<<"$OUT" || true   # a takeover: the thread's latest START or Lease lost record, read before working

rc=0; STEP=move
if [ -z "$ALREADY" ]; then
  "$HERE/move-card.sh" "$BOARD" "$CID" "$LANE" --model "$MODEL" --name "$NAME" ${SESSION:+--session "$SESSION"} >/dev/null & CHILD=$!
  wait "$CHILD" || rc=$?; CHILD=""
fi
if [ "$rc" -eq 0 ]; then
  STEP=record; "$HERE/post-comment.sh" "$BOARD" "$CID" --body "$COPY" --model "$MODEL" --name "$NAME" ${SESSION:+--session "$SESSION"} >/dev/null & CHILD=$!
  wait "$CHILD" || rc=$?; CHILD=""
fi
case $rc in
  0) LANDED=1 ;;
  3) echo "start-card.sh: this session's lease on ${CID:0:8} is lost" >&2; exit 3 ;;
  *) echo "start-card.sh: ${CID:0:8}: the $STEP failed (exit $rc)" >&2; exit 1 ;;
esac
sign_board "$BOARD"   # the stake, the move and the record signed already; once more after the landing write, as every writer does
printf 'started %s in %s\n' "${CID:0:8}" "$LANE"
printf 'lanework://%s/%s\n' "$(fm_text "$BOARD/index.md" id)" "$CID"
