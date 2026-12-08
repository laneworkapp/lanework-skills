#!/bin/bash
# Lint a board for asks whose `waiting` an agent cleared (the owner's trial, work/references/writing.md § The ask).
# Usage: lint-waiting-clears.sh <board dir> [--since <ts>]
# Read-only. For each card: its newest ask is the newest comment by an agent that is a question: its frontmatter carries `ask`
# (malformed or not). The card is listed when that ask has no later human comment, no human comment
# `in-reply-to` it, and the card has no `waiting`. One line per card on stdout:
#   QUOTED <card> <ask uuid>      an agent comment `in-reply-to` the ask has a `>` line and a `**Given**` line
#   NO-QUOTE <card> <ask uuid>    none does (also an ask that never got a mark: the two look alike; watch/scripts/arm-pass.sh
#                                 prints these as `unmarked`, any lane but Done and the `none` lanes of board-kinds.md; not the QUOTED ones)
# then `QUOTED <n>, NO-QUOTE <m>` (listed cards only).
# `--since <ts>` (UTC, 2026-11-14T15:30:00Z, as lint-leases.sh) lists only cards cleared at or after it: a card's clear time is the
# newest created.at among its ask and the agent comments in-reply-to it (an ask with no record: its own time). The tally counts the
# listed cards only. A stamp with fractional seconds is read to the whole second; an offset stamp is read as unreadable (UTC `Z` is the rule).
# Silent exit 0 when nothing is listed; exit 1 when any NO-QUOTE; QUOTED lines only: exit 0, not silent; exit 2
# (message on stderr) on a missing path, a file, a guide below the floor (lib.sh guide_floor), a bad flag, no argument or a path it could not read
# (`lint-waiting-clears.sh: could not read <path>` on stderr, before the listed cards; what was read still lists). Skips .trash, .log, .schema and attachments.
# Every card and comment is read as the validator reads it (lanework/scripts/frontmatter.py, through lib.sh fm_lib board-facts). A file
# outside the written form is named unread (lib.sh board_index_files), one gone or denied since the listing (a card with no
# comments too) `cannot be read; unread`, one added since it outside the written form named unread (once each); a card one of whose files is either gets no line (nothing is decided from a file it could not read), and the exit is 2.
# The key is a top-level `ask` (lint-ask.sh checks it).
# A comment with no UTC stamp (none, or an offset) is no ask and orders nothing.
# Agent = a `created.by` with `kind: agent`; human = no `by`, or `kind: human` (case and surrounding blanks ignored, as the app reads it); any other kind, or a `by` with no kind (a shortcut), is neither an ask nor an answer.
# An Add Context click (lib.sh is_context_click) is not a human comment here: it neither answers nor orders after an ask.
# A quote is a `>` line with text after it, a Given line starts `**Given**:`; both count outside a code fence only.
set -u
. "$(dirname "$0")/../../lanework/scripts/lib.sh"
USAGE="usage: lint-waiting-clears.sh <board dir> [--since <ts>]"
[ $# -ge 1 ] || { echo "$USAGE" >&2; exit 2; }
board=$1; shift
since=""
while [ $# -gt 0 ]; do
  case "$1" in
    --since)
      [ -z "$since" ] || { echo "lint-waiting-clears.sh: --since given twice" >&2; exit 2; }
      [ $# -ge 2 ] || { echo "lint-waiting-clears.sh: --since needs a UTC time like 2026-11-14T15:30:00Z" >&2; exit 2; }
      since=$2; shift 2
      case "$since" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z) ;; *) echo "lint-waiting-clears.sh: --since needs a UTC time like 2026-11-14T15:30:00Z" >&2; exit 2 ;; esac ;;
    *) echo "lint-waiting-clears.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done
[ -e "$board" ] || { echo "no such path: $board" >&2; exit 2; }
d=$board; case "$d" in -*) d=./$d ;; esac   # a leading - is no option for test
[ -d "$d" ] || { echo "lint-waiting-clears.sh: not a board folder: $board" >&2; exit 2; }
guide_floor "$d" || exit 2
unread=0
LIST=$(mktemp "${TMPDIR:-/tmp}/lw-wc.XXXXXX") || exit 2; trap 'rm -f "$LIST" "$LIST.s" "$LIST.named"' EXIT
board_index_files "$board" "$LIST" "$LIST.named" || unread=1   # a file outside the written form or that cannot be read: left out and named
sort -z "$LIST" > "$LIST.s"
# every card and comment as the validator reads it (lib.sh fm_lib board-facts: K and C lines, names escaped by show_name); a card one of
# whose files cannot be read gets no line there, so no verdict here
FACTS=$(fm_lib board-facts "$LIST.s" "$board" "$board" "$CONTEXT_CLICK_BODY" "$LIST.named") || unread=1
# per card (a K line, then its C lines): skip it when it has `waiting`; else its newest ask, the human answers after or to it (an Add
# Context click is neither human nor agent), the quoting records in reply to it, and the clear time (--since)
rc=0; LW_SINCE="$since" LC_ALL=C awk -F'\t' '
  function flush(   i, b, s, t, nm) {
    if (card == "" || skip) return
    b = 0
    for (i = 1; i <= n; i++) if (k[i] == "agent" && a[i] == 1 && (!b || c[i] > c[b] || (c[i] == c[b] && u[i] > u[b]))) b = i
    if (!b) return
    for (i = 1; i <= n; i++) if (k[i] == "human" && (c[i] > c[b] || r[i] == u[b])) return
    s = "NO-QUOTE"; for (i = 1; i <= n; i++) if (k[i] == "agent" && r[i] == u[b] && q[i] == 1) s = "QUOTED"
    t = c[b]; for (i = 1; i <= n; i++) if (k[i] == "agent" && r[i] == u[b] && c[i] > t) t = c[i]
    if (since != "" && t < since) return
    nm = card; sub(/.*\//, "", nm)
    print s " " nm " " u[b]; if (s == "QUOTED") nq++; else nn++
  }
  BEGIN { since = ENVIRON["LW_SINCE"] }
  $1 == "K" { flush(); card = $2; skip = ($6 == 1); n = 0; next }
  $1 == "C" && $2 == card && $4 != "" { n++; c[n] = $4; k[n] = ($5 == "human" && $11 == 1) ? "click" : $5; r[n] = $6; a[n] = $7; q[n] = $10; u[n] = $3 }
  END { flush(); if (nq + nn) print "QUOTED " nq + 0 ", NO-QUOTE " nn + 0; exit (nn > 0) }' <<<"$FACTS" || rc=$?
[ "$unread" -eq 0 ] && [ "$rc" -le 1 ] || exit 2
[ "$rc" -eq 0 ]
