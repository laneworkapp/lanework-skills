#!/bin/bash
# post-ask.sh: post one question and set the card's `waiting` to it, in one step.
# usage: post-ask.sh <board> <card-uuid> --body F --model m --for <handle|anyone> [--for <handle>]... [--option "<Label>: <text>"]... [--name n] [--session s] [--in-reply-to u]
# F = the question's body, prose (work/templates/ask.md): no handle, no option lines. The script writes the `ask` key itself
# (ask-key.py emit, the writer form of the app's ASK.md): `for` from --for (required, no default: `anyone`, or one or more people's handles,
# never both; `anyone` is written in lower case whatever case was typed, a person's handle as typed), `options` from --option in order, split at the first colon, the label as given and the text with its leading spaces dropped.
# With options, the standing `Recap: Explain this in plain terms first` is added last unless the last --option is already it. One
# --option is refused (one option is not a choice), and so is any option the key's rules refuse (ask-key.py prints the reason codes).
# A body that opens with a handle or carries an options block is refused (lint-ask.sh --writing names --for and --option).
# Every refusal comes before anything is written. Then the whole comment is linted (lint-ask.sh: the key, and the body's prose; its
# warnings are printed and post anyway), the clock waits until it is at least one second past the card's newest comment (a record
# posted just before), the comment is posted through post-comment.sh --ask (clock stamp, same-second refusal), and the card's
# frontmatter is rewritten: `waiting: {for: <handle or [list]>, since: <the ask's created.at>, comment: <the ask's uuid>}` (replacing
# any earlier `waiting`) and `modified` whole with the caller's `by`, through lanework/scripts/frontmatter.py's splice (every other line byte
# for byte). Staged outside the board, then `mv`. Prints the ask's uuid.
# A repeated --for handle counts once (case ignored, the first spelling kept): `--for kim --for Kim` is one handle for the `anyone` rule and the written list.
# Exit 2, nothing written: no model (--model, else CLAUDE_MODEL), no --body, no --for, a bad flag or handle, `anyone` beside a handle, no card or several
# (also the card gone from the board while the clock wait reads its thread, lease.sh's exit for it).
# Exit 1, nothing written: not a board, a guide below the floor (lib.sh guide_floor), not a lowercase uuid, a card that starts with a UTF-8 byte-order mark (lib.sh bom_free; a marked comment is read through), a card with a carriage return anywhere,
# body included (lib.sh cr_free), a card that is not valid UTF-8 anywhere, body included (lib.sh utf8_free), a card whose first line is not exactly `---` (no frontmatter), a card whose closing fence (the first later
# line that starts with `---`) is missing or not exactly `---`, a --body that is not UTF-8 (lib.sh input_free, naming --body as given), the key refused (reason codes on stdout) or the comment failing lint-ask.sh,
# a comment on the card outside the written form or that cannot be read while the clock wait reads the comments (lib.sh thread_of_card
# names it; a card that moved lanes meanwhile is found again and read there), the newest comment over 30 s ahead of the clock,
# post-comment.sh refused. Exit 3, nothing
# written but the Lease lost record: post-comment.sh found this session's lease on the card lost
# (lanework/references/lease.md); `waiting` untouched. Exit 1 after the ask landed: the card
# could not be restamped, the restamp program included failing (set `waiting` by hand).
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
HERE="$(dirname "${BASH_SOURCE[0]}")"
USAGE="post-ask.sh <board> <card-uuid> --body F --model m --for <handle|anyone> [--for <handle>]... [--option \"<Label>: <text>\"]... [--name n] [--session s] [--in-reply-to u]"
[ $# -ge 2 ] || { echo "usage: $USAGE" >&2; exit 2; }
BOARD="$1"; CID="$2"; shift 2
MODEL=""; NAME="claude"; SESSION=""; BODY=""; REPLY=""; FORS=(); OPTS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --body)        need_value "$@"; BODY="$2"; shift 2 ;;
    --model)       need_value "$@"; MODEL="$2"; shift 2 ;;
    --for)         need_value "$@"; FORS+=("$2"); shift 2 ;;
    --option)      [ $# -ge 2 ] || need_value "$@"; OPTS+=("$2"); shift 2 ;;
    --name)        need_value "$@"; NAME="$2"; shift 2 ;;
    --session)     need_value "$@"; SESSION="$2"; shift 2 ;;
    --in-reply-to) need_value "$@"; REPLY="$2"; shift 2 ;;
    *) echo "post-ask.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done
require_model post-ask.sh "$USAGE"
stamp_args_ok "$NAME" "$MODEL" "$SESSION"
[ -n "$BODY" ] || { echo "post-ask.sh: no --body" >&2; echo "usage: $USAGE" >&2; exit 2; }
[ "${#FORS[@]}" -gt 0 ] || { echo "post-ask.sh: no --for: name who is asked (anyone, or a person's handle)" >&2; echo "usage: $USAGE" >&2; exit 2; }
ANY=""; for i in "${!FORS[@]}"; do h="${FORS[$i]}"
  [[ "$h" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "post-ask.sh: --for is one handle, no @: $h" >&2; exit 2; }
  [ "$(printf '%s' "$h" | tr 'A-Z' 'a-z')" != anyone ] || { ANY=1; FORS[$i]=anyone; }
done
# a repeated handle counts once (case ignored, first spelling kept): one for the anyone rule and the written list
U=(); for h in "${FORS[@]}"; do d=""; for u in ${U[@]+"${U[@]}"}; do [ "$(printf '%s' "$u" | tr 'A-Z' 'a-z')" != "$(printf '%s' "$h" | tr 'A-Z' 'a-z')" ] || d=1; done; [ -n "$d" ] || U+=("$h"); done; FORS=("${U[@]}")
[ -z "$ANY" ] || [ "${#FORS[@]}" -eq 1 ] || { echo "post-ask.sh: --for anyone asks every human: give it alone" >&2; exit 2; }
UUID_RE='^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
[ -f "$BOARD/index.md" ] || { echo "post-ask.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1
[[ "$CID" =~ $UUID_RE ]] || { echo "post-ask.sh: not a lowercase card uuid: $CID" >&2; exit 1; }
[ -r "$BODY" ] || { echo "post-ask.sh: cannot read --body $BODY" >&2; exit 1; }
card() {
  local m n; m=$(ls "$BOARD"/*/"$CID"/index.md 2>/dev/null || true); n=$(printf '%s' "$m" | grep -c . || true)
  [ "$n" -eq 1 ] || { echo "post-ask.sh: $n cards $CID on the board; need exactly one" >&2; exit 2; }
  dirname "$m"
}
CARD=$(card)
bom_free "$CARD/index.md" || exit 1   # `waiting` is written to the card: a marked card is refused before anything lands (lib.sh bom_free)
# nor may a card the restamp cannot rewrite get an ask: a CR anywhere (lib.sh cr_free), line 1 not `---`, then the closing fence, which is
# the first later line that starts with `---`, whatever follows, and must be exactly `---`: the restamp ends the frontmatter at no other
cr_free "$CARD/index.md" || exit 1
utf8_free "$CARD/index.md" || exit 1   # a card that is not UTF-8: refused whole, before the key, the lint, the clock wait and the post (lib.sh utf8_free)
[ "$(head -1 "$CARD/index.md")" = "---" ] || { echo "post-ask.sh: $CARD/index.md has no frontmatter; nothing written" >&2; exit 1; }
LC_ALL=C awk 'NR > 1 && /^---/ { ok = ($0 == "---"); exit } END { exit !ok }' "$CARD/index.md" || { echo "post-ask.sh: $CARD/index.md: the closing frontmatter fence is missing or not exactly ---; nothing written" >&2; exit 1; }
fm_free "$CARD/index.md" || exit 1   # a card outside the written form: refused whole, the same way (lib.sh fm_free)

KA=(); for h in "${FORS[@]}"; do KA+=(--for "$h"); done
for o in ${OPTS[@]+"${OPTS[@]}"}; do KA+=(--option "$o"); done
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/work-ask.XXXXXX"); trap 'rm -rf "$STAGE"' EXIT
python3 -I -B "$HERE/ask-key.py" emit "${KA[@]}" --recap > "$STAGE/ask.yml" || { cat "$STAGE/ask.yml"; echo "post-ask.sh: the ask key is refused (reason codes above); nothing written" >&2; exit 1; }
KEYF="$STAGE/ask.yml"; cp "$BODY" "$STAGE/body.md"
input_free --file "$STAGE/body.md" --as "$BODY" || exit 1   # the input gate on the one copy, named as given, before the lint reads it (lib.sh input_free)
# the whole comment as it will land, linted before the clock wait: a refusal writes nothing
comment_file "$STAGE/lint.md" "$(now_utc)" "$(by_of "$NAME" "$MODEL" "$SESSION")" "$REPLY" "$KEYF" < "$STAGE/body.md"
LO=$("$HERE/lint-ask.sh" --writing "$STAGE/lint.md" "$BOARD") || { printf '%s\n' "$LO"; echo "post-ask.sh: the question fails lint-ask.sh; nothing written" >&2; exit 1; }

# newest: the latest created.at second among the card's comments, as epoch; 0 when none. Read as the validator reads them (lib.sh
# thread_of_card, fractional seconds dropped; a card that moved lanes is found again): a comment outside the written form or that cannot be
# read refuses the ask (exit 1), the card gone from the board too (exit 2)
newest() {
  local t
  thread_of_card "$BOARD" "$CID" || exit $?
  t=$(awk -F'\t' '{ a = $5; sub(/\.[0-9]+Z$/, "Z", a) } a ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z$/ && a > t { t = a } END { print t }' <<<"$TH_ROWS")
  if [ -n "$t" ]; then date -j -u -f %Y-%m-%dT%H:%M:%SZ "$t" +%s 2>/dev/null || echo 0; else echo 0; fi
}
N=$(newest) || exit $?
[ $((N - $(date -u +%s))) -le 30 ] || { echo "post-ask.sh: the card's newest comment is over 30 s ahead of the clock; restamp it first" >&2; exit 1; }
while [ "$(date -u +%s)" -le "$N" ]; do sleep 0.1; done

COID=$(LW_POST_ASK=1 "$HERE/post-comment.sh" "$BOARD" "$CID" --body "$STAGE/body.md" --ask "$KEYF" --model "$MODEL" --name "$NAME" ${SESSION:+--session "$SESSION"} ${REPLY:+--in-reply-to "$REPLY"}) \
  || { rc=$?; if [ "$rc" -eq 3 ]; then echo "post-ask.sh: the lease on ${CID:0:8} is lost; nothing written, waiting untouched" >&2; exit 3; fi
       echo "post-ask.sh: post-comment.sh refused the ask; nothing written" >&2; exit 1; }

CARD=$(card); RESTAMP_FAILED=
SINCE=$(fm_lib get "$CARD/comments/$COID/index.md" created.at) || SINCE=""   # the ask's created.at, as the validator reads it
BY=$(by_of "$NAME" "$MODEL" "$SESSION"); NOW=$(now_utc)
if [ "${#FORS[@]}" -eq 1 ]; then WFOR=$(yaml_scalar "${FORS[0]}"); else WFOR="["; for h in "${FORS[@]}"; do WFOR="$WFOR$(yaml_scalar "$h"), "; done; WFOR="${WFOR%, }]"; fi
# frontmatter only, through the splice (lib.sh fm_lib splice): waiting set (an earlier one and its block lines replaced; a new one goes in
# above the stamps) and modified rewritten whole; every other line byte for byte
{ cat "$CARD/index.md" > "$STAGE/index.md" && fm_lib splice "$STAGE/index.md" waiting "waiting: {for: $WFOR, since: $SINCE, comment: $COID}" modified "modified: {at: $NOW, by: $BY}"; } || RESTAMP_FAILED=1
if [ -n "$RESTAMP_FAILED" ] || [ -z "$SINCE" ] || ! stamp_lines_ok "$STAGE/index.md" waiting modified || [ "$(head -1 "$STAGE/index.md")" != "---" ]; then
  echo "post-ask.sh: ask $COID landed, but the card could not be restamped; set waiting by hand" >&2; exit 1
fi
mv "$STAGE/index.md" "$(card)/index.md"
sign_board "$BOARD"
printf '%s\n' "$COID"
