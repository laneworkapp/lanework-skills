#!/bin/bash
# Lint a comment before it lands, or the questions already on a board.
# Usage: lint-ask.sh [--writing] <file> [<board>] | lint-ask.sh --board <board>
#   <file>     a comment index.md (frontmatter + body) or a bare body file (no frontmatter: no `ask` key)
#   <board>    the board it lands on (its handles; a guide below the floor, lib.sh guide_floor: exit 2)
#   --writing  a writer is about to post this question (post-ask.sh, post-comment.sh --ask, discovery's file-question.sh): the two body
#              shapes below are refused (`body-shape:` lines, exit 1) instead of warned
#   --board    the sweep's check (work/references/sweep.md): every live comment (<lane>/<card>/comments/<uuid>/index.md, dot folders skipped).
#              One line per finding, the path relative to the board; prose rules are not applied:
#                malformed <path>: <line>     a comment with a top-level `ask` key that breaks ASK.md, or whose frontmatter cannot be read
#                look-alike <path>: <why>     no key, a body that reads like a question (below)
#              A key-less comment is never `malformed`. Exit 1 when any line printed, 0 when none, 2 when <board> is no folder or below the floor.
#              A comment opening with a UTF-8 byte-order mark is read through it: a keyed one prints its `byte-order mark` line and then the
#              key's own faults; a key-less one is judged on its body.
# Which reading applies:
#   a top-level `ask` key (frontmatter opened and closed by a line that is `---` once trailing whitespace is dropped, as the app reads it):
#     a question. ask-key.py check, every rule of the app's Schema/1/ASK.md, `options` and `parts`, one line per fault: `ask-<code> at <locator>: <why>`
#     (the 23 codes). Then the body's prose by the skills' rules: under 80 words, one `?`, no em-dash or semicolon, no hedging, a blank line after any
#     list, every bare eight-hex card id linked. Body shapes (warnings; refused under --writing):
#       an opening handle: the first non-blank body line starts (after spaces and `*`/`_` emphasis) with `@anyone`, a handle the key's
#       own ask.for names, or the board's owner handle, case-insensitive, then any non-handle character; or with any other
#       `@<handle>` then a colon, a comma, whitespace or the end, unless the next word ends in a colon (`@Observable models:`, `@2x
#       assets:` are prose)                                                                        -> name people with --for
#       a byte-order mark (U+FEFF) opening the body                                              -> write the body without it
#       an options block: a line that is `Options:` (spaces around allowed), then, after blank lines, a list line (`- `, `* `, `+ `, `1.`,
#       `1)`); or a line that is exactly `- Recap: Explain this in plain terms first`           -> give options with --option
#     An ordinary bullet list in the prose, `- Label: text` lines included, is neither. Warning only: options that do not end with the
#     standing `{label: Recap, text: "Explain this in plain terms first"}`.
#   no key: an ordinary comment, nothing checked; a look-alike (a leading handle, or two or more
#     `- Label: text` lines under a `?` on line 1 or an `Options:` line) prints one `warning: look-alike` line (post-comment.sh refuses it).
# A file opening with a UTF-8 byte-order mark: one `byte-order mark` line, exit 1 (the validator fails the file). A keyed frontmatter that cannot
# be read: one `unreadable frontmatter` line, exit 1.
# Exit 0: clean, warnings allowed. Exit 1: a fault or a violation. Exit 2 (message on stderr): no argument, <file> unreadable, a <board> that
# is no folder or below the floor, or ask-key.py could not run.
set -u
HERE="$(dirname "$0")"
. "$HERE/../../lanework/scripts/lib.sh"
USAGE="usage: lint-ask.sh [--writing] <file> [<board>] | lint-ask.sh --board <board>"
# has_ask_line <file>: a top-level `ask` key line inside the frontmatter (line 1 `---` once trailing whitespace is dropped), any quoting
has_ask_line() { LC_ALL=C awk 'NR == 1 { sub(/^\xEF\xBB\xBF/, ""); if ($0 !~ /^---[ \t\r]*$/) exit 1; fm = 1; next }
  fm && /^---[ \t\r]*$/ { exit !f } fm && /^["\x27]?ask["\x27]?[ \t]*:/ { f = 1 } END { exit !f }' "$1"; }
# body_of <file>: the body as the app splits it (the frontmatter delimiters read with trailing whitespace dropped); a file with none is all body
body_of() { awk 'NR==1 && $0 ~ /^---[ \t\r]*$/ {fm=1; next} fm && $0 ~ /^---[ \t\r]*$/ {fm=0; next} !fm' "$1"; }
optline='^[[:space:]]*- [A-Za-z][^:]*: '
# lookalike <body>: the look-alike line for a key-less body, or nothing
lookalike() {
  local b="$1" first n
  first=$(printf '%s\n' "$b" | grep -v '^[[:space:]]*$' | head -1)
  n=$(printf '%s\n' "$b" | grep -c -E "$optline" || true)
  if printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]'; then
    echo "warning: look-alike: the body opens with a handle but the comment has no ask key; post a question with post-ask.sh"
  elif [ "$n" -ge 2 ] && { printf '%s\n' "$first" | grep -q '?' || printf '%s\n' "$b" | grep -q -x -E '[[:space:]]*Options:[[:space:]]*'; }; then
    echo "warning: look-alike: the body reads like a question with options but the comment has no ask key; post a question with post-ask.sh"
  fi
}
if [ "${1:-}" = --board ]; then
  [ $# -eq 2 ] && [ -d "$2" ] || { echo "$USAGE" >&2; exit 2; }
  guide_floor "$2" || exit 2
  hit=0; bt=$(mktemp "${TMPDIR:-/tmp}/lw-ask.XXXXXX") || exit 2; trap 'rm -f "$bt"' EXIT
  for c in "$2"/*/*/comments/*/index.md; do
    [ -f "$c" ] || continue
    rel=${c#"$2"/}
    src=$c; if has_bom "$c"; then nobom "$c" > "$bt"; src=$bt; fi   # a comment already on the board: read through its mark (lib.sh nobom)
    if has_ask_line "$c"; then
      o=$(bash "$0" "$c") || true
      [ "$src" = "$c" ] || o="$o"$'\n'"$(bash "$0" "$src" || true)"   # the mark's own line, then the key's faults as if unmarked
      while IFS= read -r l; do
        case "$l" in ask-*|"unreadable frontmatter"*|"byte-order mark"*) printf 'malformed %s: %s\n' "$rel" "$l"; hit=1 ;; esac
      done <<<"$o"
    else
      l=$(lookalike "$(body_of "$src")")
      [ -z "$l" ] || { printf 'look-alike %s: %s\n' "$rel" "${l#warning: look-alike: }"; hit=1; }
    fi
  done
  exit $hit
fi
writing=0
case "${1:-}" in --writing) writing=1; shift ;; esac
[ $# -eq 1 ] || [ $# -eq 2 ] || { echo "$USAGE" >&2; exit 2; }; f=$1; board=${2:-}
[ -z "$board" ] || [ -d "$board" ] || { echo "lint-ask.sh: not a board folder: $board" >&2; exit 2; }
[ -z "$board" ] || guide_floor "$board" || exit 2
[ -r "$f" ] && [ -f "$f" ] || { echo "lint-ask.sh: no such file: $f" >&2; exit 2; }

if [ "$(head -c 3 "$f" | od -An -tx1 | tr -d ' \n')" = efbbbf ]; then
  echo "byte-order mark: the file opens with a UTF-8 byte-order mark; the validator fails it (byte-order-mark): write it without one"; exit 1
fi
krc=3; keyout=""
if has_ask_line "$f"; then   # the reader decides; a line the awk test took for the key that the reader does not (a continuation line) is no key
  keyout=$(python3 -I -B "$HERE/ask-key.py" check "$f"); krc=$?
  case $krc in 0|1|3|4) ;; *) echo "lint-ask.sh: ask-key.py could not run (exit $krc)" >&2; exit 2 ;; esac
  if [ "$krc" = 4 ]; then printf '%s\n' "$keyout" | awk -F'\t' '{ print "unreadable frontmatter (" $2 "): " $3 }'; exit 1; fi
fi
[ "$krc" != 3 ] || { lookalike "$(body_of "$f")"; exit 0; }
body=$(body_of "$f")
first=$(printf '%s\n' "$body" | grep -v '^[[:space:]]*$' | head -1)
v=0; say() { echo "$1"; v=1; }
[ -z "$keyout" ] || while IFS=$'\t' read -r code inst msg; do say "$code at $inst: $msg"; done <<<"$keyout"
# body shapes: warned, refused under --writing
shape() { if [ "$writing" = 1 ]; then say "body-shape: $1"; else echo "warning: $1"; fi; }
if printf '%s\n' "$first" | LC_ALL=C grep -q '^'$'\xef\xbb\xbf'; then
  shape "the body opens with a byte-order mark (U+FEFF); write it without one"
fi
# the handles this question asks: anyone, the key's own ask.for, and the board's owner handle
known="anyone"
for h in $(python3 -I -B "$HERE/ask-key.py" for "$f" 2>/dev/null) ${board:+$(owner_handle "$board" 2>/dev/null || true)}; do known="$known|$h"; done
if printf '%s\n' "$first" | grep -q -i -E "^[[:space:]]*[*_]*@($known)([^[:alnum:]_-]|\$)" \
   || { printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]+([:,]|[[:space:]]|$)' && ! printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]+[[:space:]]+[^[:space:]:]+:'; }; then
  shape "the body opens with a handle; name who is asked with --for (ask.for), never in the body"
fi
if printf '%s\n' "$body" | awk '{ sub(/\r$/, "") }
    /^[ \t]*Options:[ \t]*$/ { o = 1; next }
    o && /^[ \t]*$/ { next }
    o && /^[ \t]*([-*+]|[0-9]+[.)])[ \t]/ { hit = 1 }
    { o = 0 }
    $0 == "- Recap: Explain this in plain terms first" { hit = 1 }
    END { exit !hit }'; then
  shape "an options block in the body (an Options: line and a list, or the Recap line); give each option with --option (ask.options), the body is never parsed"
fi
[ "$krc" != 0 ] || python3 -I -B "$HERE/ask-key.py" recap "$f" || echo "warning: the options do not end with the standing {label: Recap, text: \"Explain this in plain terms first\"} (post-ask.sh adds it)"
# the body: prose by the skills' rules
words=$(printf '%s\n' "$body" | LC_ALL=C tr -d '\r' | wc -w | tr -d ' ')
[ "$words" -lt 80 ] || say "$words words; a question's body stays under 80"
q=$(printf '%s\n' "$body" | grep -o '?' | wc -l | tr -d ' ')
[ "$q" -le 1 ] || say "$q question marks; two asks are two comments"
printf '%s\n' "$body" | grep -q -E '—|;' && say "a dash- or semicolon-chained sentence; one clause per sentence"
printf '%s\n' "$body" | grep -q -i -E 'worth (a|an|the|trying|checking|seeing)|might be (good|worth|nice)|a note (here )?on whether|if you get a chance|perhaps|maybe|would be (good|nice|great) to' && say "a hedged ask; say what you need"
printf '%s\n' "$body" | awk 'prev && $0 !~ /^[[:space:]]*$/ && $0 !~ /^[[:space:]]*- / && $0 !~ /^[[:space:]]/ {hit=1} {prev = ($0 ~ /^[[:space:]]*- /)} END {exit !hit}' && say "a list runs straight into the next line; leave a blank line after the list"
for id in $(printf '%s\n' "$body" | grep -o -E '(^|[^0-9a-f-])[0-9a-f]{8}([^0-9a-f-]|$)' | grep -o -E '[0-9a-f]{8}' | grep '[a-f]' | sort -u); do
  printf '%s\n' "$body" | grep -q -E "lanework://[0-9a-f-]{36}/$id" || say "card $id named without a lanework:// link"
done
exit $v
