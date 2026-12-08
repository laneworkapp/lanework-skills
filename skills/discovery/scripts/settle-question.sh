#!/bin/bash
# settle-question.sh: record a ruling on a question card and move it.
# usage: settle-question.sh <board> <card-uuid> --ruling F [--to settled|parked] \
#          [--record F [--reply <ask-uuid>]] --model m [--name n] [--session s]
# Appends `## Ruling` + the --ruling text (templates/ruling.md), drops `waiting`, restamps,
# posts --record (a `>` quote line and a `**Given**` line, else exit 2) as a comment (in reply to --reply, default the card's
# `waiting.comment`, or its newest ask when `waiting` is gone), moves the card to the bottom of Settled or Parked. --ruling and --record are written with LF line ends.
# Each is read once, into the stage (a pipe or /dev/stdin lands whole); every check reads that copy, and a refusal names the argument as given.
# `waiting` set, or cleared with a `Recap:` click on the card (and the lint present): the staged card and its comments are run through work/scripts/lint-waiting-clears.sh first; a NO-QUOTE
# (no owner comment answers the newest ask, and no record in reply to it) = exit 1, nothing written. So a click that left `waiting` cleared still needs --record or a real answer.
# An Add Context click (lib.sh is_context_click) is no owner answer either: it stays out of the lint's copy and counts as a click that cleared `waiting`.
# A `Recap:` click (a human comment whose first body line starts `Recap:`, a UTF-8 BOM before that line ignored; any size) is not an owner answer: it stays out of the lint's copy.
# Exit 2, nothing written: usage (a missing positional, flag or flag value, an unknown flag, an unreadable --ruling or --record, a --record without its quote and Given lines, a bad --to, no model (--model, else CLAUDE_MODEL)).
# Exit 1, nothing written: a guide below the floor (lib.sh guide_floor), no such lane or card, a card that starts with a UTF-8 byte-order mark (lib.sh bom_free) or holds a carriage return (lib.sh cr_free), a card, a comment on it or the board index.md outside the written form (a comment starting with that mark included; lib.sh fm_free), a card, comment or comments folder that cannot be read, a NO-QUOTE, the lint missing or failing, the card moved during the settle, a brace in the stamp values.
# Staged outside the board; the card path is re-resolved just before landing.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
LINT_CLEARS="$LIB_DIR/../../work/scripts/lint-waiting-clears.sh"

USAGE='settle-question.sh <board> <card-uuid> --ruling F [--to settled|parked] [--record F [--reply <ask-uuid>]] --model m [--name n] [--session s]'
[ $# -ge 2 ] || { echo "usage: $USAGE" >&2; exit 2; }
BOARD="$1"; CID="$2"
shift 2
TO="settled"; REPLY=""; RULING=""; RECORD=""
MODEL=""; NAME="claude"; SESSION=""
while [ $# -gt 0 ]; do
  case "$1" in
    --to)      need_value "$@"; TO="$2"; shift 2 ;;
    --reply)   need_value "$@"; REPLY="$2"; shift 2 ;;
    --ruling)  need_value "$@"; RULING="$2"; shift 2 ;;
    --record)  need_value "$@"; RECORD="$2"; shift 2 ;;
    --model)   need_value "$@"; MODEL="$2"; shift 2 ;;
    --name)    [ $# -ge 2 ] || need_value "$@"; NAME="$2"; shift 2 ;;
    --session) need_value "$@"; SESSION="$2"; shift 2 ;;
    *) echo "settle-question.sh: unknown argument: $1" >&2; echo "usage: $USAGE" >&2; exit 2 ;;
  esac
done
require_model settle-question.sh "settle-question.sh <board> <card-uuid> --ruling F --model m [...]"
stamp_args_ok "$NAME" "$MODEL" "$SESSION"
[ -r "${RULING:-}" ] || { echo "settle-question.sh: --ruling must name a readable file" >&2; exit 2; }
[ -z "$RECORD" ] || [ -r "$RECORD" ] || { echo "settle-question.sh: --record must name a readable file" >&2; exit 2; }
# the one read of --ruling and --record: a pipe or /dev/stdin is drained by it, so every later reader reads the stage's copy
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/discovery-settle.XXXXXX"); trap 'rm -rf "$STAGE"' EXIT
cat -- "$RULING" > "$STAGE/ruling.in" 2>/dev/null || { echo "settle-question.sh: --ruling must name a readable file" >&2; exit 2; }
if [ -n "$RECORD" ]; then
  cat -- "$RECORD" > "$STAGE/record.in" 2>/dev/null || { echo "settle-question.sh: --record must name a readable file" >&2; exit 2; }
  grep -q '^>' "$STAGE/record.in" && grep -q '\*\*Given\*\*' "$STAGE/record.in" || { echo "settle-question.sh: --record needs a '>' quote line and a '**Given**: <where>, <date>' line (templates/ruling.md)" >&2; exit 2; }
fi
case "$TO" in settled) LANE_TITLE=Settled ;; parked) LANE_TITLE=Parked ;; *) echo "settle-question.sh: --to is settled or parked" >&2; exit 2 ;; esac
guide_floor "$BOARD" || exit 1
DEST=$(lane_by_title "$BOARD" "$LANE_TITLE") || { echo "settle-question.sh: no lane titled $LANE_TITLE" >&2; exit 1; }

find_card() { ls -d "$BOARD"/*/"$CID" 2>/dev/null | head -1 || true; }
CARD=$(find_card)
[ -n "$CARD" ] && [ -f "$CARD/index.md" ] || { echo "settle-question.sh: no card $CID on the board" >&2; exit 1; }
bom_free "$CARD/index.md" || exit 1   # a card that starts with a byte-order mark: never written (lib.sh bom_free)
cr_free "$CARD/index.md" || exit 1    # nor one with a CR (lib.sh cr_free)
fm_free "$BOARD/index.md" "$CARD/index.md" "$CARD"/comments/*/index.md || exit 1   # nor one outside the written form, nor a comment or the board index it reads (lib.sh fm_free)
input_free --file "$STAGE/ruling.in" --as "$RULING" ${RECORD:+"$STAGE/record.in" --as "$RECORD"} || exit 1   # the input gate, on the copies (lib.sh input_free)

# What the settle decides from, as the validator reads it (lib.sh fm_lib waiting, thread): either one refuses a file it cannot read, by name.
WOUT=$(fm_lib waiting "$CARD/index.md") || exit 1   # nothing: no `waiting`; else `waiting`, then `waiting.comment` on its own line when it has one
THREAD=$(fm_lib thread "$CARD") || exit 1           # one line per comment: <folder> <agent|human|other> <ask 1/0> <Recap 1/0> <created.at>
WAITING=0; WCOMMENT=""
if [ -n "$WOUT" ]; then WAITING=1; WCOMMENT=${WOUT#waiting}; WCOMMENT=${WCOMMENT#$'\n'}; fi
[ -n "$REPLY" ] || REPLY="$WCOMMENT"
# is_recap_click <comment id>: exit 0 when its first non-blank body line starts `Recap:` and its author is not an agent (no `by` = human)
is_recap_click() { LW_ID="$1" awk -F'\t' '$1 == ENVIRON["LW_ID"] && $2 != "agent" && $4 == 1 { f = 1 } END { exit !f }' <<<"$THREAD"; }
# newest_ask: uuid of the card's newest agent comment that carries `ask` (the lint's ask), for a card whose `waiting` is gone
newest_ask() { awk -F'\t' '$2 == "agent" && $3 == 1 { print $5 "\t" $1 }' <<<"$THREAD" | sort | tail -1 | cut -f2; }
if [ -z "$REPLY" ] && [ "$WAITING" = 0 ]; then REPLY=$(newest_ask); fi   # waiting cleared (by the app after a click): --record answers the newest ask
LINT=$WAITING   # waiting cleared by the app after a click: the lint still runs, when it is there (a card with no waiting and no click settles as before)
if [ "$LINT" = 0 ] && [ -x "$LINT_CLEARS" ]; then
  while IFS=$'\t' read -r id _; do
    if [ -n "$id" ] && { is_recap_click "$id" || is_context_click "$CARD/comments/$id/index.md"; }; then LINT=1; break; fi
  done <<<"$THREAD"
fi
if [ "$WAITING" = 1 ] && [ ! -e "$LINT_CLEARS" ]; then echo "settle-question.sh: waiting is set and $LINT_CLEARS is missing (install work beside discovery); nothing written" >&2; exit 1; fi
if [ "$WAITING" = 1 ] && [ ! -x "$LINT_CLEARS" ]; then echo "settle-question.sh: waiting is set and $LINT_CLEARS is not executable; nothing written" >&2; exit 1; fi

NOW=$(now_utc); BY=$(by_of "$NAME" "$MODEL" "$SESSION"); ORDER=$(next_order "$DEST")

cat "$CARD/index.md" > "$STAGE/index.md"   # not cp: a card's mode stays off the staged copy
fm_lib splice "$STAGE/index.md" order "order: $ORDER" modified "modified: {at: $NOW, by: $BY}" waiting "" || exit 1   # a key's block lines go with it
if ! stamp_lines_ok "$STAGE/index.md" order modified; then echo "settle-question.sh: triple brace after restamp; aborting" >&2; exit 1; fi
{ printf '\n## Ruling\n\n'; tr -d '\r' < "$STAGE/ruling.in"; } >> "$STAGE/index.md"

COID=""
if [ -n "$RECORD" ]; then
  COID=$(uuid); mkdir -p "$STAGE/comment"
  tr -d '\r' < "$STAGE/record.in" | comment_file "$STAGE/comment/index.md" "$NOW" "$BY" "$REPLY"
fi
if [ "$LINT" = 1 ]; then   # the waiting-clear lint on the card as it will land: one lane, one card
  LC="$STAGE/lint/lane/$CID"; mkdir -p "$LC/comments"; cp "$STAGE/index.md" "$LC/index.md"
  for g_ in CLAUDE.md AGENTS.md; do   # both guide files: the lint checks the floor (lib.sh guide_floor) against them
    if [ -e "$BOARD/$g_" ] || [ -L "$BOARD/$g_" ]; then cp "$BOARD/$g_" "$STAGE/lint/" 2>/dev/null || : > "$STAGE/lint/$g_"; fi   # one that cannot be read: staged empty, still a guide file with no number
  done
  while IFS=$'\t' read -r id _; do   # the lint reads only each comment's index.md: attachments stay out
    if [ -z "$id" ] || is_recap_click "$id" || is_context_click "$CARD/comments/$id/index.md"; then continue; fi
    mkdir -p "$LC/comments/$id"
    cp "$CARD/comments/$id/index.md" "$LC/comments/$id/index.md" || { echo "settle-question.sh: comment $id moved during settle; nothing written" >&2; exit 1; }
  done <<<"$THREAD"
  [ -z "$COID" ] || cp -R "$STAGE/comment" "$LC/comments/$COID"
  LRC=0; LO=$("$LINT_CLEARS" "$STAGE/lint" 2>&1) || LRC=$?
  [ "$LRC" -lt 2 ] || { echo "settle-question.sh: lint-waiting-clears.sh failed (exit $LRC): $LO" >&2; exit 1; }
  case "$LO" in
    NO-QUOTE*) if [ -n "$RECORD" ]; then
                 NASK=$(printf '%s\n' "$LO" | awk '$1 == "NO-QUOTE" { print $3; exit }')
                 if [ -n "$NASK" ]; then echo "settle-question.sh: newest ask is $NASK and the record has no answer to it: the quote may be a bare > or sit inside a code fence, or --reply may name another ask; nothing written" >&2
                 else echo "settle-question.sh: the record does not answer the card's newest ask (--reply ${REPLY:-none}); nothing written" >&2; fi
               else echo "settle-question.sh: the card's newest ask has no owner answer (a Recap: or Add Context click is none): pass --record with the owner's words (templates/ruling.md); nothing written" >&2; fi
               exit 1 ;;
    ""|QUOTED*) ;;
    *) echo "settle-question.sh: lint-waiting-clears.sh failed: $LO" >&2; exit 1 ;;
  esac
fi

CARD=$(find_card)
[ -n "$CARD" ] && [ -f "$CARD/index.md" ] || { echo "settle-question.sh: card $CID moved during settle; nothing written" >&2; exit 1; }
bom_free "$CARD/index.md" || exit 1
cr_free "$CARD/index.md" || exit 1
fm_free "$BOARD/index.md" "$CARD/index.md" "$CARD"/comments/*/index.md || exit 1
mv "$STAGE/index.md" "$CARD/index.md"
if [ -n "$COID" ]; then mkdir -p "$CARD/comments"; mv "$STAGE/comment" "$CARD/comments/$COID"; fi
if [ "$CARD" != "$DEST/$CID" ]; then mv "$CARD" "$DEST/$CID"; fi
sign_board "$BOARD"

printf 'settled %s -> %s (order %s)\n' "${CID:0:8}" "$LANE_TITLE" "$ORDER"
if [ -n "$COID" ]; then printf 'record comment %s\n' "$COID"; fi
printf 'lanework://%s/%s\n' "$(fm_text "$BOARD/index.md" id)" "$CID"
