#!/bin/bash
# Lint a comment before it lands, or the questions already on a board.   Usage: lint-ask.sh <file> [<board>] | lint-ask.sh --board <board>
#   <file>   a comment index.md (frontmatter + body) or a bare body file (no frontmatter: no `ask` key)
#   <board>  the board it lands on: below lanework/scripts/lib.sh ASK_KEY_ONLY_GUIDE a comment with no key whose line 1 opens with a handle
#            is an old-form question there (writers write that form below the gate): linted as a question's prose (a `- Recap: ` line left out
#            of the word count), never a look-alike. No <board>, or a board at the gate: no such reading.
#   --board  the sweep's check (work/references/sweep.md): every live comment (<lane>/<card>/comments/<uuid>/index.md, dot folders skipped),
#            the key only, no prose rules, read against that board. One line per finding, the path relative to the board:
#              malformed <path>: <code> at <instance>: <why>     a key that breaks ASK.md (also `unreadable frontmatter` for a keyed file)
#              look-alike <path>: <why>                         no key, the body reads like a question (migrate/ converts these)
#            Exit 1 when any line printed, 0 when none, 2 when <board> is no folder.
# A comment is a question if and only if its frontmatter carries `ask` (the app's Schema/1/ASK.md; references/writing.md § The ask).
# A question: the key is checked by ask-key.py check, every rule of ASK.md, one line per fault, the line opening with its reason code:
#   ask-<code> at <instance locator>: <why>            (the fixed list of 14 codes; a malformed key is never rescued by the body)
# then the body, prose, by the skills' own rules: under 80 words, one `?`, one clause per sentence (no em-dash, no semicolon), no hedging,
# a blank line after any list, every card it names linked (`lanework://<board-id>/<card-id>` somewhere for each bare eight-hex id).
# One line per violation. Skills-only WARNINGS (printed, never fail): option-shaped lines (`- Label: text`, `Options:`) or an opening
# handle left in the body of a question; options that do not end with the standing `{label: Recap, text: "Explain this in plain terms first"}`.
# No key: an ordinary comment, nothing checked; a body that reads like a question by the old body rules (a leading `@handle`, or two or more
# `- Label: text` lines with a `?` on line 1 or an `Options:` line) prints one `warning: look-alike` line (post-comment.sh refuses it).
# A frontmatter that cannot be read: one `unreadable` line, exit 1.
# Exit 0: clean, warnings allowed. Exit 1: a fault or a violation. Exit 2 (message on stderr): no argument, <file> unreadable, or no python3.
set -u
HERE="$(dirname "$0")"
if [ "${1:-}" = --board ]; then
  [ $# -eq 2 ] && [ -d "$2" ] || { echo "usage: lint-ask.sh <file> [<board>] | lint-ask.sh --board <board>" >&2; exit 2; }
  hit=0
  for c in "$2"/*/*/comments/*/index.md; do
    [ -f "$c" ] || continue
    rel=${c#"$2"/}
    o=$(bash "$0" "$c" "$2") || true
    while IFS= read -r l; do
      case "$l" in
        ask-*|unreadable*) printf 'malformed %s: %s\n' "$rel" "$l"; hit=1 ;;
        "warning: look-alike: "*) printf 'look-alike %s: %s\n' "$rel" "${l#warning: look-alike: }"; hit=1 ;;
      esac
    done <<<"$o"
  done
  exit $hit
fi
[ $# -eq 1 ] || [ $# -eq 2 ] || { echo "usage: lint-ask.sh <file> [<board>] | lint-ask.sh --board <board>" >&2; exit 2; }; f=$1; board=${2:-}
[ -z "$board" ] || [ -d "$board" ] || { echo "lint-ask.sh: not a board folder: $board" >&2; exit 2; }
. "$HERE/../../lanework/scripts/lib.sh"
old=0   # 1: a key-less handle-led question on a board below the gate (the old form)
[ -r "$f" ] && [ -f "$f" ] || { echo "lint-ask.sh: no such file: $f" >&2; exit 2; }
body=$(LC_ALL=C perl -pe 's/^\xEF\xBB\xBF// if $. == 1' < "$f" | awk 'NR==1 && $0 ~ /^---[ \t\r]*$/ {fm=1; next} fm && $0 ~ /^---[ \t\r]*$/ {fm=0; next} !fm')
first=$(printf '%s\n' "$body" | grep -v '^[[:space:]]*$' | head -1)
optline='^[[:space:]]*- [A-Za-z][^:]*: '
if [ "$(head -1 "$f" | tr -d '\r')" = "---" ]; then
  keyout=$(python3 -I "$HERE/ask-key.py" check "$f"); krc=$?
else keyout=""; krc=3; fi
case $krc in 0|1|3|4) ;; *) echo "lint-ask.sh: ask-key.py could not run (exit $krc)" >&2; exit 2 ;; esac
if [ "$krc" = 4 ]; then printf '%s\n' "$keyout" | awk -F'\t' '{ print "unreadable frontmatter (" $2 "): " $3 }'; exit 1; fi
if [ "$krc" = 3 ] && [ -n "$board" ] && ! key_only_asks "$board" && printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]'; then old=1
elif [ "$krc" = 3 ]; then   # no key: an ordinary comment
  n=$(printf '%s\n' "$body" | grep -c -E "$optline" || true)
  if printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]'; then
    echo "warning: look-alike: the body opens with a handle but the comment has no ask key; post a question with post-ask.sh"
  elif [ "$n" -ge 2 ] && { printf '%s\n' "$first" | grep -q '?' || printf '%s\n' "$body" | grep -q -x -E '[[:space:]]*Options:[[:space:]]*'; }; then
    echo "warning: look-alike: the body reads like a question with options but the comment has no ask key; post a question with post-ask.sh"
  fi
  exit 0
fi
v=0; say() { echo "$1"; v=1; }
[ -z "$keyout" ] || while IFS=$'\t' read -r code inst msg; do say "$code at $inst: $msg"; done <<<"$keyout"
# skills-only warnings on a question's body and options
if [ "$old" = 0 ]; then
  if printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]'; then echo "warning: the body opens with a handle; ask.for names who is asked, the body is prose"; fi
  if printf '%s\n' "$body" | grep -q -E "$optline|^[[:space:]]*Options:[[:space:]]*$"; then echo "warning: option-shaped lines in the body; options live in ask.options, the body is never parsed"; fi
fi
[ "$krc" != 0 ] || python3 -I "$HERE/ask-key.py" recap "$f" || echo "warning: the options do not end with the standing {label: Recap, text: \"Explain this in plain terms first\"} (post-ask.sh adds it)"
# the body: prose by the skills' rules
words=$(printf '%s\n' "$body" | LC_ALL=C tr -d '\r' | grep -v -x -F -e '- Recap: Explain this in plain terms first' | wc -w | tr -d ' ')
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
