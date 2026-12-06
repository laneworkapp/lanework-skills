#!/bin/bash
# file-question.sh: file the next question card into Asked.
# usage: file-question.sh <board> "<title, no Q-number>" --round N --body F \
#          --model m [--ask F] [--depends <link>]... [--why T] [--name n] [--session s]
# On a board whose app draws `cite-as` (lib.sh `cite_enabled`) mints `cite-as: Q<n>` (lanework/references/writes.md) and files a bare title, printing `cite Q<n>`;
# on any other board the title is `Q<n>: <title>` from the highest across all lanes, as before. Card frontmatter from templates/question-card.md,
# body from --body (read once, into the stage, so a pipe or /dev/stdin lands whole; a directory is unreadable), `## Depends on` appended from --depends; Asked's card-defaults labels are unioned in. Two comments, 1s apart: founding
# record (--why, no handle), then the ask (`waiting.comment` points at it), for the board's ask handle (lib.sh ask_handle; `human` when it
# has none), its options the `## Options` bullets of --body (`- <Label>: <text>`) then the standing Recap.
# At lib.sh ASK_KEY_ONLY_GUIDE or later: a question by its `ask` key (ask-key.py emit, which checks the options), the body prose: --ask F, else built from --body
# (first paragraph, first sentence of Recommended, matching "If no answer"). Below it, no key: the built body opens `@<handle>` and carries
# the options as an `Options:` line and bullets (--ask F is then used as written). Linted with work's lint-ask.sh (warns, never aborts).
# At the gate an --ask body that opens with a handle or carries an options block (lint-ask.sh --writing) is refused: exit 1, nothing written.
# Exit 1, nothing written, at the gate only: the key refused (ask-key.py's reason codes on stdout: one option, a bad or repeated label, an empty text).
# Exit 2, nothing written: usage (a missing positional, flag or flag value, an unknown flag, no --round, an unreadable --body or --ask, no model (--model, else CLAUDE_MODEL)).
# Exit 1, nothing written: not a board, no Asked lane, a card-defaults or config value a comment cuts short, a brace in the stamp values, work's ask-key.py missing at the gate.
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
[ -f "$BOARD/index.md" ] || { echo "file-question.sh: not a board: $BOARD" >&2; exit 1; }

ASKED=$(lane_by_title "$BOARD" Asked) || { echo "file-question.sh: no Asked lane on $BOARD" >&2; exit 1; }
BOARD_ID=$(fm_value "$BOARD/index.md" id)
HANDLE=$(ask_handle "$BOARD" || true); HANDLE="${HANDLE:-human}"

# ---- an older board: next global Q number from the title prefixes, every lane, dot-folders excluded ----
if ! cite_enabled "$BOARD"; then
  MAXQ=0
  while IFS= read -r f; do
    t=$(scalar_text "$(fm_value "$f" title)")
    if [[ "$t" =~ ^Q([0-9]+): ]] && [ "${BASH_REMATCH[1]}" -gt "$MAXQ" ]; then MAXQ="${BASH_REMATCH[1]}"; fi
  done < <(find "$BOARD" -mindepth 1 -maxdepth 1 -type d -name '.*' -prune -o -mindepth 3 -maxdepth 3 -type f -name index.md -print)
fi

section_of() {  # section_of <file> <heading>: lines under "## <heading>"
  awk -v h="## $2" '$0 == h { f=1; next } f && /^## / { exit } f' "$1"
}
joined() { awk 'NF' | tr '\n' ' ' | sed -E 's/[[:space:]]+/ /g; s/^ +//; s/ +$//'; }

build_ask() {
  local para rec def opts
  para=$(awk '/^## / { exit } 1' "$IN" | joined)
  rec=$(section_of "$IN" Recommended | joined)
  [[ "$rec" == *.* ]] && rec="${rec%%.*}."
  if [[ "$rec" =~ ^([A-Z])[.,] ]]; then def="${BASH_REMATCH[1]} stands when the round closes."
  else def="the recommendation stands when the round closes."; fi
  if [ -n "$KEYF" ]; then printf '%s\n\n' "$para"
  else   # below the gate: the old form, the handle leading line 1 and the options as lines
    printf '@%s %s\n\n' "$HANDLE" "$para"
    opts=$(section_of "$IN" Options | grep -E '^-[[:space:]]' || true)
    [ -z "$opts" ] || printf 'Options:\n%s\n- Recap: Explain this in plain terms first\n\n' "$opts"
  fi
  printf 'Recommended: %s\nIf no answer: %s\nContext: body.\n' "$rec" "$def"
}

ASK_BLOCK=""
if key_only_asks "$BOARD"; then   # the key is written only at the gate; below it the old form, linted as v0.12.0 linted it (warnings only)
  [ -f "$ASK_KEY" ] || { echo "file-question.sh: no work/scripts/ask-key.py beside discovery; nothing written" >&2; exit 1; }
  KA=(--for "$HANDLE")
  while IFS= read -r o; do [ -z "$o" ] || KA+=(--option "$(printf '%s' "$o" | sed -E 's/^-[[:space:]]+//')"); done < <(section_of "$IN" Options | tr -d '\r' | grep -E '^-[[:space:]]' || true)
  ASK_BLOCK=$(python3 -I -B "$ASK_KEY" emit "${KA[@]}" --recap) || { printf '%s\n' "$ASK_BLOCK"; echo "file-question.sh: the --body Options make a malformed ask key (reason codes above); nothing written" >&2; exit 1; }
fi

NOW=$(now_utc); BY=$(by_of "$NAME" "$MODEL" "$SESSION")
CARD_ID=$(uuid); FOUND_ID=$(uuid); ASK_ID=$(uuid)
C="$STAGE/$CARD_ID"; mkdir -p "$C/comments/$FOUND_ID" "$C/comments/$ASK_ID"

if cite_enabled "$BOARD"; then   # the citation is scanned later (stamp_cite), just before the card is written
  CITE=CITEPENDING; CARD_TITLE=$(title_str "$TITLE"); frontmatter_of "$TEMPLATES/question-card.md" > "$STAGE/fm.md"
else
  CITE="Q$((10#$MAXQ + 1))"; CARD_TITLE="$CITE: $(title_str "$TITLE")"; frontmatter_of "$TEMPLATES/question-card.md" | grep -v '^cite-as:' > "$STAGE/fm.md"
fi
printf '%s\n' "$WHY" | comment_file "$C/comments/$FOUND_ID/index.md" "$(now_utc 1)" "$BY"
KEYF=""; if key_only_asks "$BOARD"; then KEYF="$STAGE/ask.yml"; printf '%s\n' "$ASK_BLOCK" > "$KEYF"; fi
{ if [ -n "$ASK_FILE" ]; then cat "$ASK_FILE"; else build_ask; fi; } |
  comment_file "$C/comments/$ASK_ID/index.md" "$(now_utc 2)" "$BY" "" "$KEYF"

stamp_lines_ok "$C/comments/$ASK_ID/index.md" created modified || { echo "file-question.sh: a brace in the stamp (--model, --name or --session); nothing written" >&2; exit 1; }
if [ -x "$LINT_SCRIPT" ]; then
  LINT_OUT=$("$LINT_SCRIPT" ${KEYF:+--writing} "$C/comments/$ASK_ID/index.md" "$BOARD" 2>&1) || true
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
if cite_enabled "$BOARD"; then CITE=$(stamp_cite "$STAGE/fm.out" "$BOARD" Q); fi   # scanned here: nothing slow sits between it and the mv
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
if cite_enabled "$BOARD"; then printf 'cite %s\n' "$CITE"; fi
