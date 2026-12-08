#!/bin/bash
# file-question.sh: file the next question card into Asked.
# usage: file-question.sh <board> "<title, no Q-number>" --round N --body F \
#          --model m [--ask F] [--depends <link>]... [--why T] [--name n] [--session s]
# Mints `cite-as: Q<n>` (lanework/references/writes.md) and files a bare title, printing `cite Q<n>`. Card frontmatter from templates/question-card.md,
# body from --body (read once, into the stage, so a pipe or /dev/stdin lands whole; a directory is unreadable), `## Depends on` appended from --depends; Asked's card-defaults labels are unioned in. Two comments, 1s apart: founding
# record (--why, no handle), then the ask (`waiting.comment` points at it), for `anyone`, its options the `## Options` bullets of --body
# (`- <Label>: <text>`) then the standing Recap.
# A question by its `ask` key (ask-key.py emit, which checks the options), the body prose: --ask F (read once, into the stage, as --body), else built from --body
# (first paragraph, first sentence of Recommended, matching "If no answer"). Linted with work's lint-ask.sh (warns, never aborts).
# An --ask body that opens with a handle or carries an options block (lint-ask.sh --writing) is refused: exit 1, nothing written.
# Exit 1, nothing written: the key refused (ask-key.py's reason codes on stdout: one option, a bad or repeated label, an empty text).
# Exit 2, nothing written: usage (a missing positional, flag or flag value, an unknown flag, no --round, an unreadable --body or --ask, no model (--model, else CLAUDE_MODEL)).
# Exit 1, nothing written: not a board, a guide below the floor (lib.sh guide_floor), no Asked lane, a card-defaults or config value a comment cuts short, a brace in the stamp values, work's ask-key.py missing,
# a title, --round, --why, --depends, --body or --ask that is not UTF-8 (lib.sh input_free).
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
TEMPLATES="$(cd "$(dirname "${BASH_SOURCE[0]}")/../templates" && pwd)"
LINT_SCRIPT="$LIB_DIR/../../work/scripts/lint-ask.sh"
ASK_KEY="$LIB_DIR/../../work/scripts/ask-key.py"

USAGE='file-question.sh <board> "<title, no Q-number>" --round N --body F --model m [--ask F] [--depends <link>]... [--why T] [--name n] [--session s]'
[ $# -ge 2 ] || { echo "usage: $USAGE" >&2; exit 2; }
BOARD="$1"; TITLE="$2"
shift 2
ROUND=""; BODY_FILE=""; ASK_FILE=""; WHY="**On the frontier now.**"
MODEL=""; NAME="claude"; SESSION=""; DEPENDS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --round)   need_value "$@"; ROUND="$2"; shift 2 ;;
    --body)    need_value "$@"; BODY_FILE="$2"; shift 2 ;;
    --ask)     need_value "$@"; ASK_FILE="$2"; shift 2 ;;
    --depends) need_value "$@"; DEPENDS+=("$2"); shift 2 ;;
    --why)     need_value "$@"; WHY="$2"; shift 2 ;;
    --model)   need_value "$@"; MODEL="$2"; shift 2 ;;
    --name)    [ $# -ge 2 ] || need_value "$@"; NAME="$2"; shift 2 ;;
    --session) need_value "$@"; SESSION="$2"; shift 2 ;;
    *) echo "file-question.sh: unknown argument: $1" >&2; echo "usage: $USAGE" >&2; exit 2 ;;
  esac
done
require_model file-question.sh "file-question.sh <board> <title> --round N --body F --model m [...]"
stamp_args_ok "$NAME" "$MODEL" "$SESSION"
[ -n "$ROUND" ] || { echo "file-question.sh: --round is required" >&2; exit 2; }
[ -n "$BODY_FILE" ] && [ -r "$BODY_FILE" ] || { echo "file-question.sh: --body must name a readable file" >&2; exit 2; }
[ -z "$ASK_FILE" ] || [ -r "$ASK_FILE" ] || { echo "file-question.sh: --ask must name a readable file" >&2; exit 2; }
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/discovery-ask.XXXXXX"); trap 'rm -rf "$STAGE"' EXIT
IN="$STAGE/body.in"   # the one read of --body: a pipe is drained by it
cat "$BODY_FILE" > "$IN" 2>/dev/null || { echo "file-question.sh: --body must name a readable file: $BODY_FILE" >&2; exit 2; }
AIN=""; [ -z "$ASK_FILE" ] || AIN="$STAGE/ask.in"   # the one read of --ask, as of --body
[ -z "$AIN" ] || cat -- "$ASK_FILE" > "$AIN" 2>/dev/null || { echo "file-question.sh: --ask must name a readable file: $ASK_FILE" >&2; exit 2; }
[ -f "$BOARD/index.md" ] || { echo "file-question.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1

ASKED=$(lane_by_title "$BOARD" Asked) || { echo "file-question.sh: no Asked lane on $BOARD" >&2; exit 1; }
input_free title "$TITLE" --round "$ROUND" --why "$WHY" || exit 1   # the input gate (lib.sh input_free)
for d_ in ${DEPENDS[@]+"${DEPENDS[@]}"}; do input_free --depends "$d_" || exit 1; done
input_free --file "$IN" --as "$BODY_FILE" ${AIN:+"$AIN" --as "$ASK_FILE"} || exit 1
fm_free "$BOARD/index.md" "$ASKED/index.md" || exit 1   # the files it decides from, outside the written form: nothing written (lib.sh fm_free)
BOARD_ID=$(fm_text "$BOARD/index.md" id)
HANDLE=anyone

section_of() {  # section_of <file> <heading>: lines under "## <heading>"
  awk -v h="## $2" '$0 == h { f=1; next } f && /^## / { exit } f' "$1"
}
joined() { awk 'NF' | tr '\n' ' ' | sed -E 's/[[:space:]]+/ /g; s/^ +//; s/ +$//'; }

build_ask() {
  local para rec def
  para=$(awk '/^## / { exit } 1' "$IN" | joined)
  rec=$(section_of "$IN" Recommended | joined)
  [[ "$rec" == *.* ]] && rec="${rec%%.*}."
  if [[ "$rec" =~ ^([A-Z])[.,] ]]; then def="${BASH_REMATCH[1]} stands when the round closes."
  else def="the recommendation stands when the round closes."; fi
  printf '%s\n\n' "$para"
  printf 'Recommended: %s\nIf no answer: %s\nContext: body.\n' "$rec" "$def"
}

[ -f "$ASK_KEY" ] || { echo "file-question.sh: no work/scripts/ask-key.py beside discovery; nothing written" >&2; exit 1; }
KA=(--for "$HANDLE")
while IFS= read -r o; do [ -z "$o" ] || KA+=(--option "$(printf '%s' "$o" | sed -E 's/^-[[:space:]]+//')"); done < <(section_of "$IN" Options | tr -d '\r' | grep -E '^-[[:space:]]' || true)
ASK_BLOCK=$(python3 -I -B "$ASK_KEY" emit "${KA[@]}" --recap) || { printf '%s\n' "$ASK_BLOCK"; echo "file-question.sh: the --body Options make a malformed ask key (reason codes above); nothing written" >&2; exit 1; }

NOW=$(now_utc); BY=$(by_of "$NAME" "$MODEL" "$SESSION")
CARD_ID=$(uuid); FOUND_ID=$(uuid); ASK_ID=$(uuid)
C="$STAGE/$CARD_ID"; mkdir -p "$C/comments/$FOUND_ID" "$C/comments/$ASK_ID"

CITE=CITEPENDING; CARD_TITLE=$(title_str "$TITLE"); frontmatter_of "$TEMPLATES/question-card.md" > "$STAGE/fm.md"   # the citation is scanned later (stamp_cite)
printf '%s\n' "$WHY" | comment_file "$C/comments/$FOUND_ID/index.md" "$(now_utc 1)" "$BY"
KEYF="$STAGE/ask.yml"; printf '%s\n' "$ASK_BLOCK" > "$KEYF"
{ if [ -n "$AIN" ]; then cat "$AIN"; else build_ask; fi; } |
  comment_file "$C/comments/$ASK_ID/index.md" "$(now_utc 2)" "$BY" "" "$KEYF"

stamp_lines_ok "$C/comments/$ASK_ID/index.md" created modified || { echo "file-question.sh: a brace in the stamp (--model, --name or --session); nothing written" >&2; exit 1; }
if [ -x "$LINT_SCRIPT" ]; then
  LINT_OUT=$("$LINT_SCRIPT" --writing "$C/comments/$ASK_ID/index.md" "$BOARD" 2>&1) || true
  if grep -q '^body-shape: ' <<<"$LINT_OUT"; then   # a keyed question whose --ask body still carries a handle or an options block
    grep '^body-shape: ' <<<"$LINT_OUT" >&2; echo "file-question.sh: the --ask body is the old form; nothing written" >&2; exit 1
  fi
  [ -z "$LINT_OUT" ] || side_note "file-question.sh: lint-ask warning:"$'\n'"$LINT_OUT"
else
  side_note "file-question.sh: warning: no lint-ask.sh at $LINT_SCRIPT"
fi

render "$STAGE/fm.md" cite "$CITE" title "$CARD_TITLE" order "$(next_order "$ASKED")" \
  round "$ROUND" handle "$HANDLE" since "$NOW" ask_id "$ASK_ID" stamp "{at: $NOW, by: $BY}" > "$STAGE/fm.out"
union_lane_defaults "$ASKED" "$BOARD" "$STAGE/fm.out"
compact_fm "$STAGE/fm.out"
CITE=$(stamp_cite "$STAGE/fm.out" "$BOARD" Q)   # scanned here: nothing slow sits between it and the mv
{
  cat "$STAGE/fm.out"
  cat "$IN"
  if [ "${#DEPENDS[@]}" -gt 0 ]; then
    printf '\n## Depends on\n\n'; printf -- '- %s\n' "${DEPENDS[@]}"
  fi
} > "$C/index.md"

mv "$C" "$ASKED/$CARD_ID"
sign_board "$BOARD"
printf 'lanework://%s/%s\nshort id %s\nask comment %s\n' "$BOARD_ID" "$CARD_ID" "${CARD_ID:0:8}" "$ASK_ID"
printf 'cite %s\n' "$CITE"
