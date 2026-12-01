#!/bin/bash
# Lint an ask comment before it lands.   Usage: lint-ask.sh [--shape] <file> [<board dir>]
#   --shape  no lint: exit 0 when the body is a handle-free ask on <board> (guide at the gate, two or more options, reads as a question), 1 when not, 2 on a usage error
#   <file>   a comment index.md (frontmatter + body) or a bare body file
#   <board>  the .lanework folder; its CLAUDE.md names the human's handle, and on a board whose guide has `@anyone`
#            `@anyone` is the human's handle too. Without it, the first @token outside code spans and URLs is taken as the handle.
# On a board whose guide has handle-free asks (lib.sh handle_free_enabled) a body is also an ask when it reads as a question by the app's rule (two or
# more option lines, and a `?` on the first non-blank line or an `Options:` line above the first option) even with no handle anywhere: it is linted by
# every check below except the handle on line 1. An ask for a named person still leads with that handle; an ask with no options is an ask only through
# a mention. Below that guide, or with no <board>, none of this applies.
# A body that mentions nobody is a record and passes untouched. A body is an ask for a handle when it names the
# human (the board's handle, or `@anyone` where the guide has it) anywhere, or starts its first line with anyone's handle; a mid-sentence
# mention of someone else stays a record. An ask must fit references/writing.md § The ask: handle on the first
# line (and every other @handle it names, outside code spans and URLs), under 80 words, one question, one clause per sentence (no em-dash, no semicolon),
# no hedging, a blank line after any list, every card it names linked (`lanework://<board-id>/<card-id>`
# somewhere in the body for each bare eight-hex id), and options the way the app draws buttons: below the first line
# up to the first `Why now:` / `If no answer:` / `Context:` line, every `- ` bullet is `- Label: text` (label starts with a
# letter, no colon, 24 characters or fewer, counted as characters), a list holds two or more, and the standing line
# `- Recap: Explain this in plain terms first` is the last option (that line is left out of the word count). Also in that span: a
# `*`, `+`, `1.` or `1)` marker followed by a space or tab is a violation (options use `- `; `-` then a tab is not an option line); two or more
# options need a question reading (a `?` on the first non-blank line, that line starting with a handle, or a line reading exactly `Options:`,
# spaces and tabs around it allowed, above the first option); a CRLF body is one violation and skips the option check. One line per violation on stdout and exit 1; silent exit 0 when clean. Exit 2 (message on stderr): no argument, or <file> unreadable.
set -u
. "$(dirname "$0")/../../lanework/scripts/lib.sh"
mode=lint; [ "${1:-}" != --shape ] || { mode=shape; shift; }   # --shape <file> <board>: exit 0 when the body is a handle-free ask here (gated board, reads as a question with options), else 1; post-ask.sh's test
[ $# -ge 1 ] || { echo "usage: lint-ask.sh [--shape] <file> [<board dir>]" >&2; exit 2; }; f=$1; board=${2:-}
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
recap='- Recap: Explain this in plain terms first'
ran=""; opts=""; shape=0; optfail=""
# the option rule is the app's (AskShape): in the span below the first line up to the first `Why now:` / `If no answer:` / `Context:` line, every
# `- ` bullet is an option line (`- Label: text`, label a letter first and second a plain character (no mark, format char, emoji modifier), no colon,
# 24 characters or fewer, text after `: `), and a list holds two or more. The handle test for the question reading is the lint's own character set.
# python counts characters (BSD awk and bash 3.2 count bytes in some locales) and trims Unicode spaces like the app; stdin is read as bytes, so an invalid byte cannot stop it.
# Accepted limit: label length is counted in code points, stricter than the app for emoji sequences.
optcheck() {
[ -z "$ran" ] || return 0; ran=1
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
    z = [l.rstrip("\r") for l in lines]   # the shape marker only: the handle-free reading still sees a CRLF ask
    nz = [l for l in z if trim(l)]
    n = sum(1 for l in z if re.match(r"[ \t]*- [A-Za-z][^:]*: ", l))
    if n >= 2 and nz and ("?" in nz[0] or any(trim(l) == "Options:" for l in nz[1:])):
        out("shape-ask")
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
if good >= 2 and (reads or "?" in first or leads):
    out("shape-ask")   # the app would draw buttons: the lint reads this as an ask even with no handle
if last is not None and last != recap:
    out("options must end with the standing line: " + recap)
out("option-check-done")   # the last line of python output; a stub or a crash cannot print it, and a body line is only ever quoted after a prefix
' "$recap" 2>/dev/null); prc=$?
if [ "$prc" -ne 0 ] || [ "$(printf '%s\n' "$opts" | tail -1)" != "option-check-done" ]; then optfail="the option check could not run (python3 exit $prc); nothing here was checked for options"; opts=""
else shape=0; printf '%s\n' "$opts" | grep -q -x 'shape-ask' && shape=1; opts=$(printf '%s\n' "$opts" | sed '$d' | grep -v -x 'shape-ask' || true); fi
}
if [ "$mode" = shape ]; then { [ -n "$board" ] && handle_free_enabled "$board"; } || exit 1; optcheck; [ "$shape" = 1 ]; exit; fi
mention="(^|[^[:alnum:]_])@$handle([^[:alnum:]_-]|$)"
free=0   # 1: a handle-free ask (gated boards only): the app's rule reads it as a question
if [ -z "$handle" ] || ! printf '%s\n' "$body" | grep -q -i -E "$mention"; then   # no mention anywhere, or only someone else's: a record unless the app reads it as an ask
  { [ -n "$board" ] && handle_free_enabled "$board"; } || exit 0
  optcheck; [ "$shape" = 1 ] || exit 0
  free=1
fi
v=0; say() {   # a handle-free body read as an ask says so before its first violation, so a record's author sees why it was linted
  if [ "$free" = 1 ] && [ "$v" = 0 ]; then echo "read as an ask: a ? on line 1 or an Options: line, with two option lines, draws buttons"; fi
  echo "$1"; v=1; }
first=$(printf '%s\n' "$body" | grep -v '^[[:space:]]*$' | head -1)
[ "$free" = 1 ] || printf '%s\n' "$first" | grep -q -i -E "$mention" || say "handle @$handle is not on the first line"
for h in $(printf '%s\n' "$body" | sed -E "$strip" | grep -o -E '(^|[^[:alnum:]_])@[[:alnum:]_-]+' | sed 's/.*@//' | sort -u -f); do   # several people: each on line 1
  [ "$(printf '%s' "$h" | tr 'A-Z' 'a-z')" = "$(printf '%s' "$handle" | tr 'A-Z' 'a-z')" ] && continue
  printf '%s\n' "$first" | grep -q -i -E "(^|[^[:alnum:]_])@$h([^[:alnum:]_-]|$)" || say "handle @$h is not on the first line"
done
optcheck
if [ -n "$optfail" ]; then say "$optfail"; fi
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
