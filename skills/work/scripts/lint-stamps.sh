#!/bin/bash
# Lint a board's stamps for the future.   Usage: lint-stamps.sh <board dir | index.md> [--slack <seconds>]
# Reads each index.md frontmatter (board, lanes, cards, comments) as the validator reads it (lanework/scripts/frontmatter.py, through
# lib.sh fm_lib stamps) and compares every `created.at`, `modified.at` and `waiting.since` to the clock. A stamp more than <slack> seconds
# ahead (default 60, so the ask's deliberate one-second offset stays legal) is one line on stdout and exit 1:
#   <path>: <field> <value> is <n>s ahead
# So is an index.md named alone that starts with a UTF-8 byte-order mark, which the validator fails (its stamps are still read,
# through the mark; in a board such a file is outside the written form, below). Fix = heal the board, or where the heal leaves the file,
# save it as UTF-8 without the mark:
#   <path>: starts with a UTF-8 byte-order mark
# Silent exit 0 when clean; exit 2 (message on stderr) on a missing path, a bad flag, no argument or a path it could not read
# (`lint-stamps.sh: could not read <path>` on stderr, before the findings; what was read still prints), a file outside the written form
# (named unread, lib.sh board_index_files) or one gone since the listing (`cannot be read; unread`). A symlinked board, lane or card is
# followed. Only `...Z` stamps are compared, quoted or not, flow or block form, CRLF files included; an offset stamp is
# skipped. Skips .trash, .log, .schema and attachments. Fix = restamp from the clock.
set -u
. "$(dirname "$0")/../../lanework/scripts/lib.sh"
USAGE="usage: lint-stamps.sh <board dir | index.md> [--slack <seconds>]"
[ $# -ge 1 ] || { echo "$USAGE" >&2; exit 2; }
target=$1; shift
slack=60
while [ $# -gt 0 ]; do
  case "$1" in
    --slack) [ $# -ge 2 ] || { echo "lint-stamps.sh: --slack needs a value" >&2; exit 2; }; slack=$2; shift 2 ;;
    *) echo "lint-stamps.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done
case "$slack" in ''|*[!0-9]*) echo "lint-stamps.sh: --slack needs whole seconds" >&2; exit 2 ;; esac
[ -e "$target" ] || { echo "no such path: $target" >&2; exit 2; }
limit=$(now_utc "$slack"); nowe=$(date -u +%s); v=0
unread=0
LIST=$(mktemp "${TMPDIR:-/tmp}/lw-st.XXXXXX") || exit 2; trap 'rm -f "$LIST" "$LIST.out"' EXIT
if [ -d "$target" ]; then
  board_index_files "$target" "$LIST" || unread=1
else
  one=$(printf '%s\n' "$target" | unreadable_files) || unread=1   # a named file: one path, taken as a line
  [ -z "$one" ] || printf '%s\0' "$one" > "$LIST"
fi
epoch() { date -j -u -f %Y-%m-%dT%H:%M:%SZ "$1" +%s 2>/dev/null; }
# each stamp as the validator reads it (lib.sh fm_lib stamps); a file it could not read (outside the written form, gone or denied since
# the listing): named on stderr, and the exit is 2
fm_lib stamps "$LIST" "$limit" > "$LIST.out" || unread=1
while IFS=$'\t' read -r -d $'\001' f field val; do
  [ -n "$f" ] || continue
  if [ "$field" = mark ]; then echo "$f: starts with a UTF-8 byte-order mark"; v=1; continue; fi
  e=$(epoch "$val") || e=$nowe
  echo "$f: $field $val is $((e - nowe))s ahead"; v=1
done < "$LIST.out"
[ "$unread" -eq 0 ] || exit 2
exit $v
