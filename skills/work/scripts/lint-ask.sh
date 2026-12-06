#!/bin/bash
# Lint a comment before it lands, or the questions already on a board.
# Usage: lint-ask.sh [--writing] <file> [<board>] | lint-ask.sh --board <board> | lint-ask.sh --old-form <file> [<board>]
#   <file>     a comment index.md (frontmatter + body) or a bare body file (no frontmatter: no `ask` key)
#   <board>    the board it lands on (its guide line sets lanework/scripts/lib.sh ASK_KEY_ONLY_GUIDE's gate)
#   --writing  a writer is about to post this question (post-ask.sh, post-comment.sh --ask, discovery's file-question.sh): the two body
#              shapes below are refused (`body-shape:` lines, exit 1) instead of warned
#   --old-form     the v0.12.0 lint alone, whatever the key or the gate (post-ask.sh below the gate runs it on the body as v0.12.0 did)
#   --board    the sweep's check (work/references/sweep.md): every live comment (<lane>/<card>/comments/<uuid>/index.md, dot folders skipped).
#              One line per finding, the path relative to the board; prose rules are not applied:
#                malformed <path>: <line>     a comment with a top-level `ask` key that breaks ASK.md, or whose frontmatter cannot be read
#                look-alike <path>: <why>     no key, a body that reads like a question: at the gate any (below), below it one with
#                                             option lines but no leading handle (a leading handle is an old-form question there)
#              A key-less comment is never `malformed`. Exit 1 when any line printed, 0 when none, 2 when <board> is no folder.
#              A comment opening with a UTF-8 byte-order mark is read through it: a keyed one prints its `byte-order mark` line and then the
#              key's own faults; a key-less one is judged on its body.
# Which reading applies:
#   a top-level `ask` key (frontmatter opened and closed by a line that is `---` once trailing whitespace is dropped, as the app reads it):
#     a question. ask-key.py check, every rule of the app's Schema/1/ASK.md, one line per fault: `ask-<code> at <locator>: <why>` (the 14
#     codes). Then the body's prose by the skills' rules: under 80 words, one `?`, no em-dash or semicolon, no hedging, a blank line after any
#     list, every bare eight-hex card id linked. Body shapes (warnings; refused under --writing):
#       an opening handle: the first non-blank body line starts (after spaces and `*`/`_` emphasis) with `@anyone`, a handle the key's
#       own ask.for names, or the board's ask or owner handle, case-insensitive, then any non-handle character; or with any other
#       `@<handle>` then a colon, a comma, whitespace or the end, unless the next word ends in a colon (`@Observable models:`, `@2x
#       assets:` are prose)                                                                        -> name people with --for
#       a byte-order mark (U+FEFF) opening the body                                              -> write the body without it
#       an options block: a line that is `Options:` (spaces around allowed), then, after blank lines, a list line (`- `, `* `, `+ `, `1.`,
#       `1)`); or a line that is exactly `- Recap: Explain this in plain terms first`           -> give options with --option
#     An ordinary bullet list in the prose, `- Label: text` lines included, is neither. Warning only: options that do not end with the
#     standing `{label: Recap, text: "Explain this in plain terms first"}`.
#   no key, <board> given and below the gate: the v0.12.0 lint, unchanged (old-form questions: the handle on line 1, `- Label: text`
#     options, Recap last, the same prose rules; a body that mentions nobody is a record).
#   no key otherwise (no <board>, or at the gate): an ordinary comment, nothing checked; a look-alike (a leading handle, or two or more
#     `- Label: text` lines under a `?` on line 1 or an `Options:` line) prints one `warning: look-alike` line (post-comment.sh refuses it).
# A file opening with a UTF-8 byte-order mark: one `byte-order mark` line, exit 1 (the validator fails the file), except a key-less file on a
# board below the gate, which gets the v0.12.0 lint. A keyed frontmatter that cannot
# be read: one `unreadable frontmatter` line, exit 1.
# Exit 0: clean, warnings allowed. Exit 1: a fault or a violation. Exit 2 (message on stderr): no argument, <file> unreadable, a <board> that
# is no folder, or ask-key.py could not run.
set -u
HERE="$(dirname "$0")"
. "$HERE/../../lanework/scripts/lib.sh"
USAGE="usage: lint-ask.sh [--writing] <file> [<board>] | lint-ask.sh --board <board> | lint-ask.sh --old-form <file> [<board>]"
# has_ask_line <file>: a top-level `ask` key line inside the frontmatter (line 1 `---` once trailing whitespace is dropped), any quoting
has_ask_line() { LC_ALL=C awk 'NR == 1 { sub(/^\xEF\xBB\xBF/, ""); if ($0 !~ /^---[ \t\r]*$/) exit 1; fm = 1; next }
  fm && /^---[ \t\r]*$/ { exit !f } fm && /^["\x27]?ask["\x27]?[ \t]*:/ { f = 1 } END { exit !f }' "$1"; }
# body_of <file>: the body as the app splits it (the frontmatter delimiters read with trailing whitespace dropped); a file with none is all body
body_of() { awk 'NR==1 && $0 ~ /^---[ \t\r]*$/ {fm=1; next} fm && $0 ~ /^---[ \t\r]*$/ {fm=0; next} !fm' "$1"; }
optline='^[[:space:]]*- [A-Za-z][^:]*: '
# lookalike <body> <gated 0|1>: the look-alike line for a key-less body, or nothing. Below the gate a leading handle is an old-form question.
lookalike() {
  local b="$1" first n
  first=$(printf '%s\n' "$b" | grep -v '^[[:space:]]*$' | head -1)
  n=$(printf '%s\n' "$b" | grep -c -E "$optline" || true)
  if printf '%s\n' "$first" | grep -q -E '^[[:space:]]*@[[:alnum:]_-]'; then
    [ "$2" = 0 ] || echo "warning: look-alike: the body opens with a handle but the comment has no ask key; post a question with post-ask.sh"
  elif [ "$n" -ge 2 ] && { printf '%s\n' "$first" | grep -q '?' || printf '%s\n' "$b" | grep -q -x -E '[[:space:]]*Options:[[:space:]]*'; }; then
    echo "warning: look-alike: the body reads like a question with options but the comment has no ask key; post a question with post-ask.sh"
  fi
}
if [ "${1:-}" = --board ]; then
  [ $# -eq 2 ] && [ -d "$2" ] || { echo "$USAGE" >&2; exit 2; }
  gated=0; ! key_only_asks "$2" || gated=1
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
      l=$(lookalike "$(body_of "$src")" "$gated")
      [ -z "$l" ] || { printf 'look-alike %s: %s\n' "$rel" "${l#warning: look-alike: }"; hit=1; }
    fi
  done
  exit $hit
fi
writing=0; oldform=0
case "${1:-}" in --writing) writing=1; shift ;; --old-form) oldform=1; shift ;; esac
[ $# -eq 1 ] || [ $# -eq 2 ] || { echo "$USAGE" >&2; exit 2; }; f=$1; board=${2:-}
[ -z "$board" ] || [ -d "$board" ] || { echo "lint-ask.sh: not a board folder: $board" >&2; exit 2; }
[ -r "$f" ] && [ -f "$f" ] || { echo "lint-ask.sh: no such file: $f" >&2; exit 2; }

# old_lint: the v0.12.0 lint-ask.sh, unchanged from its `[ -r "$f" ]` line on (one key-less comment on a board below the gate)
old_lint() {
[ -r "$f" ] || { echo "lint-ask.sh: no such file: $f" >&2; exit 2; }
body=$(awk 'NR==1 && $0=="---" {fm=1; next} fm && $0=="---" {fm=0; next} !fm' "$f")
strip='s/`[^`]*`//g; s/\]\([^)]*\)/]/g; s#[[:alpha:]][[:alnum:]+.-]*://[^[:space:]>)]*##g'   # code spans, link targets, URLs
lead=$(printf '%s\n' "$body" | grep -v '^[[:space:]]*$' | head -1 | grep -o -E '^[[:space:]]*@[[:alnum:]_-]+' | sed 's/.*@//')   # a handle starting line 1 is an ask for that person
handle=""
[ -n "$board" ] && handle=$(owner_handle "$board" || true)
if [ -n "$board" ] && [ "$(ask_handle "$board" || true)" = anyone ] && printf '%s\n' "$body" | sed -E "$strip" | grep -q -i -E '(^|[^[:alnum:]_])@anyone([^[:alnum:]_-]|$)'; then handle=anyone; fi
# a leading handle wins: the ask is for that person (but on an older guide `@anyone` is nobody's handle)
[ -z "$lead" ] || { [ "$lead" = anyone ] && [ -n "$board" ] && [ "$(ask_handle "$board" || true)" != anyone ]; } || handle=$lead
[ -n "$handle" ] || handle=$(printf '%s\n' "$body" | sed -E "$strip" | grep -o -E '(^|[^[:alnum:]_])@[[:alnum:]_-]+' | head -1 | sed 's/.*@//')
[ -n "$handle" ] || exit 0                                   # no mention anywhere: a record
mention="(^|[^[:alnum:]_])@$handle([^[:alnum:]_-]|$)"
printf '%s\n' "$body" | grep -q -i -E "$mention" || exit 0   # mentions someone else: not the human's ask
v=0; say() { echo "$1"; v=1; }
first=$(printf '%s\n' "$body" | grep -v '^[[:space:]]*$' | head -1)
printf '%s\n' "$first" | grep -q -i -E "$mention" || say "handle @$handle is not on the first line"
for h in $(printf '%s\n' "$body" | sed -E "$strip" | grep -o -E '(^|[^[:alnum:]_])@[[:alnum:]_-]+' | sed 's/.*@//' | sort -u -f); do   # several people: each on line 1
  [ "$(printf '%s' "$h" | tr 'A-Z' 'a-z')" = "$(printf '%s' "$handle" | tr 'A-Z' 'a-z')" ] && continue
  printf '%s\n' "$first" | grep -q -i -E "(^|[^[:alnum:]_])@$h([^[:alnum:]_-]|$)" || say "handle @$h is not on the first line"
done
recap='- Recap: Explain this in plain terms first'
# the option rule is the app's (AskShape): in the span below the first line up to the first `Why now:` / `If no answer:` / `Context:` line, every
# `- ` bullet is an option line (`- Label: text`, label a letter first and second a plain character (no mark, format char, emoji modifier), no colon,
# 24 characters or fewer, text after `: `), and a list holds two or more. The handle test for the question reading is the lint's own character set.
# python counts characters (BSD awk and bash 3.2 count bytes in some locales) and trims Unicode spaces like the app; stdin is read as bytes, so an invalid byte cannot stop it.
# Accepted limit: label length is counted in code points, stricter than the app for emoji sequences.
opts=$(printf '%s\n' "$body" | python3 -I -c '
import re, sys, unicodedata
recap = sys.argv[1]
def out(s):
    sys.stdout.buffer.write((s + "\n").encode("utf-8", "surrogateescape"))
def trim(s):   # Swift .whitespaces: category Zs, tab, U+200B
    z = lambda c: c in "\t\u200b" or unicodedata.category(c) == "Zs"
    a, b = 0, len(s)
    while a < b and z(s[a]):
        a += 1
    while b > a and z(s[b - 1]):
        b -= 1
    return s[a:b]
lines = sys.stdin.buffer.read().decode("utf-8", "surrogateescape").split("\n")
if any(l.endswith("\r") for l in lines):   # CRLF: the app keeps the \r in every answer; say so, and skip the rest (no misleading Recap line)
    out("CRLF line ends; write the comment with LF line ends")
    out("option-check-done")
    sys.exit(0)
i = 0
while i < len(lines) and not trim(lines[i]):
    i += 1
first = lines[i] if i < len(lines) else ""
i += 1
bullets = good = 0
last = None
reads = False
for line in lines[i:]:
    if trim(line).startswith(("Why now:", "If no answer:", "Context:")):
        break
    rest = line.lstrip(" \t")
    if re.match(r"([*+]|[0-9]+[.)])[ \t]", rest):   # a tab after the marker is a list item too
        out("options use `- `, not this marker: " + line)
        continue
    if rest.startswith("-\t"):   # the app needs dash, then a space
        bullets += 1
        out("not an option line (`- Label: text`, label 24 characters or fewer, a letter first, no colon): " + line)
        continue
    if not rest.startswith("- "):
        if good == 0 and trim(line) == "Options:":
            reads = True
        continue
    bullets += 1
    rest = rest[2:]
    k = rest.find(": ")
    label = rest[:k] if k >= 0 else ""
    if k >= 0 and label and label[0].isascii() and label[0].isalpha() and not (len(label) > 1 and (unicodedata.category(label[1])[0] == "M" or unicodedata.category(label[1]) == "Cf" or "\U0001F3FB" <= label[1] <= "\U0001F3FF")) and ":" not in label and len(label) <= 24 and rest[k + 2:]:
        good += 1
        last = line
    else:
        out("not an option line (`- Label: text`, label 24 characters or fewer, a letter first, no colon): " + line)
if bullets and good < 2:
    out("%d option line(s); options come two or more, each `- Label: text`" % good)
h = first.lstrip(" \t")
leads = len(h) > 1 and h[0] == "@" and (h[1].isalnum() or h[1] in "_-")
if good >= 2 and not (reads or "?" in first or leads):
    out("options draw no buttons: the first line needs a `?` or to start with a handle, or a line reading exactly `Options:` must sit above the first option")
if last is not None and last != recap:
    out("options must end with the standing line: " + recap)
out("option-check-done")   # the last line of python output; a stub or a crash cannot print it, and a body line is only ever quoted after a prefix
' "$recap" 2>/dev/null); prc=$?
if [ "$prc" -ne 0 ] || [ "$(printf '%s\n' "$opts" | tail -1)" != "option-check-done" ]; then
  say "the option check could not run (python3 exit $prc); nothing here was checked for options"; opts=""
else opts=$(printf '%s\n' "$opts" | sed '$d'); fi
[ -z "$opts" ] || while IFS= read -r l; do say "$l"; done <<<"$opts"
words=$(printf '%s\n' "$body" | LC_ALL=C tr -d '\r' | grep -v -x -F -e "$recap" | wc -w | tr -d ' ')
[ "$words" -lt 80 ] || say "$words words; an ask stays under 80"
q=$(printf '%s\n' "$body" | grep -o '?' | wc -l | tr -d ' ')
[ "$q" -le 1 ] || say "$q question marks; two asks are two comments"
printf '%s\n' "$body" | grep -q -E '—|;' && say "a dash- or semicolon-chained sentence; one clause per sentence"
printf '%s\n' "$body" | grep -q -i -E 'worth (a|an|the|trying|checking|seeing)|might be (good|worth|nice)|a note (here )?on whether|if you get a chance|perhaps|maybe|would be (good|nice|great) to' && say "a hedged ask; say what you need"
printf '%s\n' "$body" | awk 'prev && $0 !~ /^[[:space:]]*$/ && $0 !~ /^[[:space:]]*- / && $0 !~ /^[[:space:]]/ {hit=1} {prev = ($0 ~ /^[[:space:]]*- /)} END {exit !hit}' && say "a list runs straight into the next line; leave a blank line after the list"
for id in $(printf '%s\n' "$body" | grep -o -E '(^|[^0-9a-f-])[0-9a-f]{8}([^0-9a-f-]|$)' | grep -o -E '[0-9a-f]{8}' | grep '[a-f]' | sort -u); do
  printf '%s\n' "$body" | grep -q -E "lanework://[0-9a-f-]{36}/$id" || say "card $id named without a lanework:// link"
done
exit $v
}

if [ "$oldform" = 1 ]; then ( old_lint ); exit $?; fi
if [ "$(head -c 3 "$f" | od -An -tx1 | tr -d ' \n')" = efbbbf ]; then   # below the gate a key-less file reads as v0.12.0 read it
  if [ -n "$board" ] && ! key_only_asks "$board" && ! has_ask_line "$f"; then ( old_lint ); exit $?; fi
  echo "byte-order mark: the file opens with a UTF-8 byte-order mark; the validator fails it (byte-order-mark): write it without one"; exit 1
fi
krc=3; keyout=""
if has_ask_line "$f"; then   # the reader decides; a line the awk test took for the key that the reader does not (a continuation line) is no key
  keyout=$(python3 -I -B "$HERE/ask-key.py" check "$f"); krc=$?
  case $krc in 0|1|3|4) ;; *) echo "lint-ask.sh: ask-key.py could not run (exit $krc)" >&2; exit 2 ;; esac
  if [ "$krc" = 4 ]; then printf '%s\n' "$keyout" | awk -F'\t' '{ print "unreadable frontmatter (" $2 "): " $3 }'; exit 1; fi
fi
if [ "$krc" != 3 ]; then :
elif [ -n "$board" ] && ! key_only_asks "$board"; then
  ( old_lint ); exit $?
else
  lookalike "$(body_of "$f")" 1; exit 0
fi
body=$(body_of "$f")
first=$(printf '%s\n' "$body" | grep -v '^[[:space:]]*$' | head -1)
v=0; say() { echo "$1"; v=1; }
[ -z "$keyout" ] || while IFS=$'\t' read -r code inst msg; do say "$code at $inst: $msg"; done <<<"$keyout"
# body shapes: warned, refused under --writing
shape() { if [ "$writing" = 1 ]; then say "body-shape: $1"; else echo "warning: $1"; fi; }
if printf '%s\n' "$first" | LC_ALL=C grep -q '^'$'\xef\xbb\xbf'; then
  shape "the body opens with a byte-order mark (U+FEFF); write it without one"
fi
# the handles this question asks: anyone, the key's own ask.for, and the board's ask and owner handles
known="anyone"
for h in $(python3 -I -B "$HERE/ask-key.py" for "$f" 2>/dev/null) ${board:+$(ask_handle "$board" 2>/dev/null || true) $(owner_handle "$board" 2>/dev/null || true)}; do known="$known|$h"; done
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
