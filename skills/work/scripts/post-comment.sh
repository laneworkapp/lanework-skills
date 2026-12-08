#!/bin/bash
# post-comment.sh: post one comment with a stamp taken from the clock.
# usage: post-comment.sh <board> <card-uuid> --body F --model m [--name n] [--session s] [--in-reply-to u] [--ahead 0-30] [--release] [--ask K] [--attach FILE]...
# F = a bare body, no frontmatter; read once, into the stage, so a pipe or /dev/stdin lands whole (a directory is unreadable). K = an `ask` block, the lines `ask-key.py emit` printed (post-ask.sh passes it; a question is posted with post-ask.sh), read once into the stage like F. Writes the comment (created, modified, by from `now_utc <ahead>`),
# staged outside the board, card found by its `<uuid>/index.md` (exactly one) just before the `mv`.
# Prints the new comment uuid (an ask's `waiting.comment` needs it). An ask goes one second after
# its record: post-ask.sh waits for the clock; by hand, --ahead 1. --ahead is capped at 30 s (under lint-stamps.sh's 60 s slack).
# Refuses (exit 1, nothing written) on a board whose guide is below the floor (lib.sh guide_floor), when a comment already on the card carries the same second (a
# check, not a lock: posters started together can still collide; each comment's created.at read as the validator reads it, lib.sh
# thread_of_card), when a comment on the card is outside the written form or cannot be read as that check reads them (named on stderr; a
# card that moved lanes meanwhile is found again and read there), the comment fails lint-ask.sh (a malformed key or a question's
# prose), or, with no --ask, the body is a look-alike (lint-ask.sh: a leading handle, or option lines that read as a question).
# Exit 2, nothing written: no model (--model, else CLAUDE_MODEL), bad flag or --ahead, no card or several with that uuid (also when the card
# leaves the board while that check reads its thread, lease.sh's exit for it).
# The lease (lanework/references/lease.md), after every refusal above, just before the `mv`: with CLAUDE_CODE_SESSION_ID
# set (never --session: that is a free stamp label), `lanework/scripts/lease.sh check`. Held (a lapsed own lease renewed) or
# never held: write. Lost: lease.sh posts the Lease lost record itself; nothing else lands, the reason on stderr, exit 3. No
# session id, or no lanework/scripts/lease.sh beside work (one note on stderr): no check, write as today. Another check
# failure: exit 1, nothing written.
# --release: after the comment lands, `lease.sh release`, only for a lease the check found held (never held: a
# note on stderr, exit 0). Exit 1 after the comment
# landed (its uuid printed): the release failed; release by hand.
# Posting never restamps the card (a check that renews a lapsed lease does, through lease.sh). A card that starts with a UTF-8 byte-order
# mark: a comment lands under it as ever; with --release, exit 1 before anything is written (lib.sh bom_free).
# --attach FILE (repeatable): copied to <comment>/attachments/<uuid>/blob[.<ext>] + index.md (title, extension, the comment's stamps),
# staged with the comment, same `mv`. A body link `](attach:<basename>)` (or `](<attach:...>)`, or a `[ref]: attach:<basename>` line;
# not in code) -> `attachments/<uuid>/blob.<ext>`. Exit 2, nothing written: --attach with --ask, a FILE missing, unreadable, empty or
# a directory, two FILEs with one basename, an `attach:` link naming no FILE. A FILE no link names is fine.
# A record (no --ask, and not called by post-ask.sh, which sets LW_POST_ASK) draws up to three warnings, one stderr line each, `post-comment.sh: warning: `, after every
# refusal and the lease check, never changing the exit or stopping the write. Fences are not read. The warnings: the first line over FIRST_LINE_WORDS words; the body over RECORD_WORDS words
# with no --attach; the first line ending in `?` (quote lines and code spans not read; trailing space, `*`, `_`, `)`, `"` ignored), numbered as in the body file.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
FIRST_LINE_WORDS=40   # a record's first line is its conclusion: warn above this many words
RECORD_WORDS=340      # a record with nothing attached: warn above this many words
USAGE="post-comment.sh <board> <card-uuid> --body F --model m [--name n] [--session s] [--in-reply-to u] [--ahead 0-30] [--release] [--ask K] [--attach FILE]..."
[ $# -ge 2 ] || { echo "usage: $USAGE" >&2; exit 2; }
BOARD="$1"; CID="$2"; shift 2
MODEL=""; NAME="claude"; SESSION=""; BODY=""; REPLY=""; AHEAD=0; RELEASE=""; ASKK=""; ATT=()
while [ $# -gt 0 ]; do
  case "$1" in
    --body)        need_value "$@"; BODY="$2"; shift 2 ;;
    --model)       need_value "$@"; MODEL="$2"; shift 2 ;;
    --name)        need_value "$@"; NAME="$2"; shift 2 ;;
    --session)     need_value "$@"; SESSION="$2"; shift 2 ;;
    --in-reply-to) need_value "$@"; REPLY="$2"; shift 2 ;;
    --release)     RELEASE=1; shift ;;
    --ask)         need_value "$@"; ASKK="$2"; shift 2 ;;
    --attach)      need_value "$@"; ATT+=("$2"); shift 2 ;;
    --ahead)       [ $# -ge 2 ] || { echo "post-comment.sh: --ahead needs a value" >&2; exit 2; }; AHEAD="$2"; shift 2 ;;
    *) echo "post-comment.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done
require_model post-comment.sh "$USAGE"
stamp_args_ok "$NAME" "$MODEL" "$SESSION"
[ -n "$BODY" ] || { echo "post-comment.sh: no --body" >&2; echo "usage: $USAGE" >&2; exit 2; }
case "$AHEAD" in ''|*[!0-9]*) echo "post-comment.sh: --ahead needs whole seconds, 0-30" >&2; exit 2 ;; esac
[ "$AHEAD" -le 30 ] || { echo "post-comment.sh: --ahead $AHEAD is over the 30 s cap: a stamp comes from the clock" >&2; exit 2; }
UUID_RE='^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
[ -f "$BOARD/index.md" ] || { echo "post-comment.sh: not a board: $BOARD" >&2; exit 1; }
guide_floor "$BOARD" || exit 1
[[ "$CID" =~ $UUID_RE ]] || { echo "post-comment.sh: not a lowercase card uuid: $CID" >&2; exit 1; }
[ -z "$REPLY" ] || [[ "$REPLY" =~ $UUID_RE ]] || { echo "post-comment.sh: --in-reply-to is not a lowercase comment uuid: $REPLY" >&2; exit 1; }
[ -r "$BODY" ] || { echo "post-comment.sh: cannot read --body $BODY" >&2; exit 1; }
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/work-comment.XXXXXX"); trap 'rm -rf "$STAGE"' EXIT
IN="$STAGE/body.in"   # the one read of --body: a pipe is drained by it
cat "$BODY" > "$IN" 2>/dev/null || { echo "post-comment.sh: cannot read --body $BODY" >&2; exit 1; }
KIN=""   # the one read of --ask, as of --body: the check and the comment read the copy
if [ -n "$ASKK" ]; then
  KIN="$STAGE/ask.in"
  { [ -r "$ASKK" ] && cat -- "$ASKK" > "$KIN" 2>/dev/null && [ "$(head -1 "$KIN")" = "ask:" ]; } || { echo "post-comment.sh: --ask is not an ask block: $ASKK" >&2; exit 1; }
fi
[ "$(head -1 "$IN")" != "---" ] || { echo "post-comment.sh: --body is a bare body: no frontmatter" >&2; exit 1; }
input_free --file "$IN" --as "$BODY" ${KIN:+"$KIN" --as "$ASKK"} || exit 1   # the input gate (lib.sh input_free)
# attachments: each FILE checked, given a uuid and a blob name; the body's attach: links rewritten into the stage (perl, bytes kept)
att_refuse() { echo "post-comment.sh: $1; nothing written" >&2; exit 2; }
[ ${#ATT[@]} -eq 0 ] || [ -z "$ASKK" ] || att_refuse "--attach with --ask: an ask stays short; post the evidence as a record with --attach first, then the ask"
AU=(); AB=(); AT=(); AE=(); : > "$STAGE/att.map"
for f in ${ATT[@]+"${ATT[@]}"}; do
  [ ! -d "$f" ] || att_refuse "--attach $f is a directory: attach its files one by one, or an archive of it"
  [ -f "$f" ] || att_refuse "--attach $f: no such file"
  [ -r "$f" ] || att_refuse "--attach $f: cannot read it"
  [ -s "$f" ] || att_refuse "--attach $f is empty: attach a file with content, or leave it out"
  b=$(basename "$f")
  for o in ${AB[@]+"${AB[@]}"}; do [ "$o" != "$b" ] || att_refuse "two --attach files named $b: rename one, so each attach:$b link names one file"; done
  if [[ $b =~ ^(.+)\.([A-Za-z0-9_+-]+)$ ]]; then t=${BASH_REMATCH[1]}; e=${BASH_REMATCH[2]}; else t=$b; e=""; fi
  u=$(uuid); AU+=("$u"); AB+=("$b"); AT+=("$t"); AE+=("$e")
  printf '%s\0attachments/%s/blob%s\0' "$b" "$u" "${e:+.$e}" >> "$STAGE/att.map"
done
MISS=$(perl -e '
  my ($map, $out) = @ARGV; my (%p, %miss, @miss);
  { local $/ = "\0"; open my $m, "<", $map or die "$map: $!"; my @f = map { chomp; $_ } <$m>; %p = @f; }
  open my $o, ">", $out or die "$out: $!";
  my $to = sub { my $n = shift; return $p{$n} if exists $p{$n}; push @miss, $n unless $miss{$n}++; return "attach:$n" };
  my $fence = "";
  while (my $l = <STDIN>) {
    if ($fence ne "") { $fence = "" if $l =~ /^ {0,3}\Q$fence\E/; print $o $l; next }
    if ($l =~ /^ {0,3}(`{3,}|~{3,})/) { $fence = $1; print $o $l; next }
    my @s = split /(`+[^`]*?`+)/, $l;
    for (my $i = 0; $i < @s; $i += 2) {
      $s[$i] =~ s{(\]\(\s*)(?:<attach:([^>\n]+)>|attach:([^)\s]+))}{$1 . $to->(defined $2 ? $2 : $3)}ge;
      $s[$i] =~ s{^( {0,3}\[[^\]]+\]:[ \t]*)(?:<attach:([^>\n]+)>|attach:(\S+))}{$1 . $to->(defined $2 ? $2 : $3)}e if $i == 0;
    }
    print $o join "", @s;
  }
  print "$_\n" for @miss;
' "$STAGE/att.map" "$STAGE/body.md" < "$IN") || { echo "post-comment.sh: could not read the body's attach: links; nothing written" >&2; exit 1; }
[ -z "$MISS" ] || att_refuse "the body links attach:${MISS%%$'\n'*} but no --attach file is named that: add --attach <its path>, or fix the link"
# card: the card folder, found by its index.md; exit 2 unless exactly one matches
card() {
  local m n; m=$(ls "$BOARD"/*/"$CID"/index.md 2>/dev/null || true); n=$(printf '%s' "$m" | grep -c . || true)
  [ "$n" -eq 1 ] || { echo "post-comment.sh: $n cards $CID on the board; need exactly one" >&2; exit 2; }
  dirname "$m"
}
CARD=$(card)
[ -z "$RELEASE" ] || bom_free "$CARD/index.md" || exit 1   # --release would write the card: refused before the comment lands (lib.sh bom_free)
if [ -n "$RELEASE" ] || [ -n "${CLAUDE_CODE_SESSION_ID:-}" ]; then   # the card is decided from (its lease read, or released): outside the written form, nothing written (lib.sh fm_free)
  fm_free "$CARD/index.md" || exit 1
fi

NOW=$(now_utc "$AHEAD"); BY=$(by_of "$NAME" "$MODEL" "$SESSION")
# each comment's created.at as the validator reads it, fractional seconds dropped (lib.sh thread_of_card: a card that moved lanes is found
# again): a comment outside the written form or that cannot be read refuses the post (1), the card gone from the board too (2); the same
# second refuses it too
thread_of_card "$BOARD" "$CID" || exit $?
ROWS=$TH_ROWS
if LW_NOW="$NOW" awk -F'\t' '{ a = $5; sub(/\.[0-9]+Z$/, "Z", a) } a == ENVIRON["LW_NOW"] { f = 1 } END { exit !f }' <<<"$ROWS"; then
  echo "post-comment.sh: a comment on this card already has $NOW; one distinct second per comment: pass --ahead 1" >&2; exit 1
fi
COID=$(uuid); mkdir -p "$STAGE/$COID"
comment_file "$STAGE/$COID/index.md" "$NOW" "$BY" "$REPLY" "$KIN" < "$STAGE/body.md"
for ((i = 0; i < ${#AU[@]}; i++)); do
  d="$STAGE/$COID/attachments/${AU[$i]}"; mkdir -p "$d"
  cp "${ATT[$i]}" "$d/blob${AE[$i]:+.${AE[$i]}}" || { echo "post-comment.sh: could not copy --attach ${ATT[$i]}; nothing written" >&2; exit 1; }
  { printf '%s\n' '---' 'schema: 1' 'kind: attachment'
    printf 'title: "%s"\n' "$(title_str "${AT[$i]}")"
    [ -z "${AE[$i]}" ] || printf 'extension: %s\n' "$(yaml_scalar "${AE[$i]}")"
    printf 'created:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n' "$NOW" "$BY" "$NOW" "$BY"; } > "$d/index.md"
done
stamp_lines_ok "$STAGE/$COID/index.md" created modified || { echo "post-comment.sh: a brace in the stamp (--model, --name or --session); nothing written" >&2; exit 1; }
LO=$("$(dirname "${BASH_SOURCE[0]}")/lint-ask.sh" ${ASKK:+--writing} "$STAGE/$COID/index.md" "$BOARD") || { printf '%s\n' "$LO" >&2; echo "post-comment.sh: the comment fails lint-ask.sh; nothing written" >&2; exit 1; }
if [ -z "$ASKK" ] && grep -q '^warning: look-alike' <<<"$LO"; then
  printf '%s\n' "$LO" >&2; echo "post-comment.sh: the body reads like a question; post it with post-ask.sh; nothing written" >&2; exit 1
fi
[ -z "$LO" ] || side_note "$LO"

LEASE="$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lease.sh"; HELD=""
if [ -n "${CLAUDE_CODE_SESSION_ID:-}" ] && [ ! -f "$LEASE" ]; then
  side_note "post-comment.sh: note: no lanework/scripts/lease.sh beside work; the lease is not checked"
elif [ -n "${CLAUDE_CODE_SESSION_ID:-}" ]; then
  rc=0; "$LEASE" check "$BOARD" "$CID" --model "$MODEL" --name "$NAME" >/dev/null || rc=$?
  case $rc in
    0) HELD=1 ;;
    4) ;;
    3) echo "post-comment.sh: this session's lease on ${CID:0:8} is lost (the Lease lost record is on the card); nothing written" >&2; exit 3 ;;
    *) echo "post-comment.sh: lease.sh check failed (exit $rc); nothing written" >&2; exit 1 ;;
  esac
fi

if [ -z "$ASKK" ] && [ -z "${LW_POST_ASK:-}" ]; then   # a record: warn only (post-ask.sh sets LW_POST_ASK, so a below-the-gate ask is no record)
  perl -e '
    my ($fw, $rw, $att) = @ARGV; my ($fence, $words, $first, $ask, $n) = ("", 0, undef, 0, 0);
    while (my $l = <STDIN>) { $n++;
      if ($fence ne "") { $fence = "" if $l =~ /^ {0,3}\Q$fence\E/; next }
      if ($l =~ /^ {0,3}(`{3,}|~{3,})/) { $fence = $1; next }
      my @w = split " ", $l; $words += @w;
      $first = @w if !defined $first && @w;
      next if $ask || $l =~ /^\s*>/;
      (my $t = $l) =~ s/(`+)[^`]*?\1//g; $t =~ s/[\s*_)"]+$//;
      $ask = $n if $t =~ /\?$/;
    }
    print "the first line runs $first words: it is the conclusion, one sentence\n" if defined $first && $first > $fw;
    print "$words words and nothing attached: attach bulky output with --attach, link what the thread already holds\n" if $words > $rw && !$att;
    print "line $ask asks a question: a record asks nothing, post it with post-ask.sh\n" if $ask;
  ' "$FIRST_LINE_WORDS" "$RECORD_WORDS" "${#ATT[@]}" < "$IN" | sed 's/^/post-comment.sh: warning: /' >&2 || true
fi
C=$(card)
[ -d "$C/comments" ] || mkdir "$C/comments"; mv "$STAGE/$COID" "$C/comments/$COID"
printf '%s\n' "$COID"
if [ -n "$RELEASE" ]; then
  if [ -n "$HELD" ]; then
    "$LEASE" release "$BOARD" "$CID" --model "$MODEL" --name "$NAME" >/dev/null \
      || { echo "post-comment.sh: comment $COID landed, but lease.sh release failed; release by hand" >&2; exit 1; }
  else
    side_note "post-comment.sh: --release: this session holds no lease on ${CID:0:8}; nothing released"
  fi
fi
sign_board "$BOARD"   # after --release too: a failed release exits 1 above, unsigned
