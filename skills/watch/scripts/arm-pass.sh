#!/bin/bash
# arm-pass.sh: class every card at arming from its files, so the watch learns which cards to open.
# usage: arm-pass.sh <board> [<agent lane title>...]
#
# Lanes: every lane but Done is swept (Done is never a work order and its leases are history).
# `agent` lanes = the lane titles given, else every `| <lane> | agent |` row of
# lanework/references/board-kinds.md (a board's own lane bodies still win: a lane whose body says it's
# out of scope is skipped by the watch). `none` lanes = every `| <lane> | none |` row of the same file, read
# whenever it is there, titles given or not: no `unmarked` line prints in them (every other line kind does).
#
# Prints one tab-separated line per card and kind, in reading order (a card's lines in the order below), seven fields
# (<kind> <board folder> <card uuid> <lane title> <card title> <author> <paths>). A title (lib.sh fm_title) prints on one line with no tab:
# a folded title joined, every whitespace run one space, so a line always has seven fields:
#   comment  the card's newest owner comment has no agent comment `in-reply-to` it. Author `owner`,
#            paths = that comment's path. Wins over arm on the same card.
#   arm      a card in an agent lane with no lease (none, or voided by the clock guard; Approved: its first card only, by priority rank then `order`: lanework/references/reading.md § Pick order). Author and paths `-`.
#            A START comment is no claim: only a lease is.
#   held     a valid lease: any lane but Done. Author `-`, paths = the minutes left, `<n>m`. Report-only.
#   stale    a lapsed lease (past `until`): any lane but Done. Author `-`, paths = the minutes since `until`, `<n>m`.
#            Report-only: never worked, never taken over, never released.
#   unstaked a card in a working lane (lib.sh WORKING_LANES: Active, Working) with no lease row at all and no `waiting`, with an
#            agent comment carrying a session (`created.by.kind` agent, non-empty `created.by.session`, a name other than the
#            app's board, healer, shortcuts; nor the merge skill's comment, `session` exactly `merge`), whatever its first line: worked, never staked. Author `-`, paths = the latest such
#            comment's path. Report-only; the card's `arm` line still prints before it, as a comment is no claim.
#   unmarked a card in any lane but Done and the `none` lanes whose newest ask (a comment by an agent, `created.by.kind` agent, that is a question:
#            its frontmatter carries `ask`, malformed or not, on every board; or, with no key and only on a board below lib.sh ASK_KEY_ONLY_GUIDE,
#            its first non-blank line starts with `@`; newest by `created.at`, then uuid) has no owner comment after it (later `created.at`) or `in-reply-to` it,
#            no agent comment `in-reply-to` it that quotes (the trial's ruling record: a `>` line with text and a `**Given**:` line,
#            outside a code fence), and whose front matter has no `waiting:` key: an ask posted without its mark. Author `-`, paths = the ask's path. Printed
#            after `comment`, before `held`/`stale`/`unstaked`, and in place of `arm`: the card waits on the owner, marked or not.
#            Report-only. The lint's NO-QUOTE line only (not QUOTED), minus Done and the `none` lanes; a smoke case keeps them equal.
# Leases are read once, through the read-only `lease.sh list <board>`, and joined to cards by uuid. Its state column decides:
# live = held, lapsed = stale, voided (the clock guard) or no row = no lease. No lease rule is restated here, and nothing is
# written. `lease.sh list` needs no session id. If it fails or is missing, no lease is known, so nothing is armed or reported
# as held: `comment` lines still print (they read no lease), the failure goes to stderr and the exit is 1. An `arm` printed
# without leases could double-dispatch a card another session holds.
# A comment signed `board` (the app's move receipt, a `moved:` key) counts for nothing: not a reply.
# Exit 0 = swept. Exit 1 = `lease.sh list` failed or is missing (above). Exit 2 = usage or setup, nothing printed:
# no argument, not a board, no board-kinds.md (when no lane titles are given).
# Owner = no `by`, or `by.kind: human` (either quote; lib.sh by_kind: `kind` found, and a bare value ended, by one key rule: a key, a quoted one too, is followed by a colon, then a
# blank or the end, so `kind:human` is no kind; case, surrounding spaces, tabs and Unicode spaces ignored, a ` #` comment cut, in any locale, as the app reads it).
# `created.by.session` and `created.by.name` read one value each, the map in flow or block form, as lint-leases.sh reads them: quoted
# -> to its closing quote; bare -> cut at `,`, `}` (and `|` for the session) or blanks before the next `key:`. CRLF files are read, and a leading UTF-8 byte-order mark is dropped from a comment and from a card's index.md (the has-waiting read): lib.sh nobom. Every comment's `created.at` orders the thread,
# sorted bytewise by its stamp as written (a comment with no stamp sorts after every stamped one, so `unstaked` can name it as the latest); the strict read (a UTC stamp `...Z`, fractions read to the second: an offset stamp is
# unreadable, as in the lint) applies only where a stamp decides an ask, an owner answer to an ask, or a trial record.
set -euo pipefail
. "$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lib.sh"
USAGE="usage: arm-pass.sh <board> [<agent lane title>...]"
[ $# -ge 1 ] || { echo "$USAGE" >&2; exit 2; }
BOARD="${1%/}"; shift
[ -f "$BOARD/index.md" ] || { echo "arm-pass.sh: not a board: $BOARD" >&2; exit 2; }
BOARD="$(cd "$BOARD" && pwd)"; NAME="${BOARD##*/}"
PRI=$(priorities_of "$BOARD"/*/*/index.md 2>/dev/null || true)   # one Python start per board: `<card path>\t<text>\t<rank>`
LEASE="$(dirname "${BASH_SOURCE[0]}")/../../lanework/scripts/lease.sh"
LEASES=; LEASE_OK=1
if [ -f "$LEASE" ] && LEASES=$(bash "$LEASE" list "$BOARD"); then :
else LEASES=; LEASE_OK=; echo "arm-pass.sh: lease.sh list failed or is missing: no arm, held or stale lines; comment lines only" >&2; fi
KEYONLY=0; ! key_only_asks "$BOARD" || KEYONLY=1
AGENT_LANES=$'\n'
if [ $# -gt 0 ]; then for t in "$@"; do AGENT_LANES+="$t"$'\n'; done
else
  KINDS="$(dirname "${BASH_SOURCE[0]}")/../../lanework/references/board-kinds.md"
  [ -f "$KINDS" ] || { echo "arm-pass.sh: no $KINDS: pass the agent lane titles" >&2; exit 2; }
  AGENT_LANES+="$(awk -F'|' '$3 ~ /^ *agent *$/ { t=$2; gsub(/^ +| +$/, "", t); print t }' "$KINDS")"$'\n'
fi
NONE_LANES=$'\n'
KINDS="$(dirname "${BASH_SOURCE[0]}")/../../lanework/references/board-kinds.md"
[ ! -f "$KINDS" ] || NONE_LANES+="$(awk -F'|' '$3 ~ /^ *none *$/ { t=$2; gsub(/^ +| +$/, "", t); print t }' "$KINDS")"$'\n'
# has_waiting <index.md>: the front matter has a `waiting` key (flow or block, CRLF read)
has_waiting() { awk '{ sub(/\r$/, "") } NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { exit } fm && /^waiting:/ { f = 1; exit } END { exit !f }' < <(nobom "$1"); }
title_of() { local t; t=$(fm_title "$1"); printf '%s' "${t:--}"; }

# row <comment index.md>: "<at>|<at if a UTC stamp, else empty>|<author>|<in-reply-to>|<created.by.session of an agent other than the app, else empty>|<1 if created.by.kind is agent>|<1 if the body has a > quote and a **Given**: line outside a code fence>|<1 if it is a question: an `ask` key, or (below the gate) a first body line starting `@`>|<first body line>"
row() {
  LW_KEYONLY="$KEYONLY" LC_ALL=C awk "$BY_KIND_AWK"'
    # by_val(s, key, cut): the value after the first `key:` in s (a block, lines joined by spaces, so flow or block form); bv_beg and
    # bv_end = where `key:` starts and the index just past the value (0 with none). Quoted, decided first -> up to its closing quote;
    # bare (or a quote never closed, its quote dropped) -> cut at a byte of cut, then at blanks before another `key:` (the by_kind
    # key class), cut before leading blanks are dropped, so an empty block value reads empty, as lint-leases.sh reads it
    function by_val(s, key, cut,   st, v, i, j) {
      bv_beg = bv_end = 0
      if (!match(s, key ":")) return ""
      bv_beg = RSTART; st = RSTART + RLENGTH; v = substr(s, st)
      if (match(v, /^[ \t]*["\x27]/)) { i = RLENGTH; j = index(substr(v, i + 1), substr(v, i, 1))
        if (j) { bv_end = st + i + j; return substr(v, i + 1, j - 1) } }
      sub("[" cut "].*", "", v); sub(/[ \t]+[A-Za-z0-9_-]+:.*/, "", v); bv_end = st + length(v)
      sub(/^[ \t]+/, "", v); sub(/^["\x27]/, "", v); sub(/[ \t]+$/, "", v); return v
    }
    function flush() { if (key == "created") { at = ""; if (match(blk, /at: *["\x27]?[^,}"\x27 ]+/)) { at = substr(blk, RSTART, RLENGTH); sub(/at: *["\x27]?/, "", at); sub(/\.[0-9]+Z$/, "Z", at) }
      uat = ""; if (match(blk, /at: *["\x27]?[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9](\.[0-9]+)?Z/)) { uat = substr(blk, RSTART, RLENGTH); sub(/at: *["\x27]?/, "", uat); sub(/\.[0-9]+Z$/, "Z", uat) }
      kd = by_kind(blk)
      who = (blk !~ /by:/ || kd == "human") ? "owner" : (blk ~ /name: *["\x27]?board["\x27]?[ ,}]/ ? "board" : "agent")
      ses = by_val(blk, "session", ",}|"); gsub(/\|/, "/", ses)
      b2 = blk; if (bv_beg) b2 = substr(blk, 1, bv_beg - 1) substr(blk, bv_end)   # the session gone: no name or kind read inside it
      nm = by_val(b2, "name", ",}")
      isag = (b2 ~ /kind: *["\x27]?agent["\x27]?([ ,}]|$)/) ? 1 : 0
      if (!isag || tolower(nm) ~ /^(board|healer|shortcuts)$/ || ses == "merge") ses = "" } key = ""; blk = "" }
    BEGIN { n = 0; keyonly = ENVIRON["LW_KEYONLY"] + 0 }
    { sub(/\r$/, "") }
    /^---[ \t]*$/ { n++; if (n == 2) { flush(); infm = 0 } next }
    n == 1 && /^["\x27]?ask["\x27]?[ \t]*:/ { haskey = 1 }   # the ask key (lib.sh ASK_KEY_ONLY_GUIDE): a question on every board
    n == 1 { if ($0 ~ /^[A-Za-z-]+:/) { flush(); key = $0; sub(/:.*/, "", key); blk = $0
               if (key == "in-reply-to") { rep = $0; sub(/^in-reply-to: */, "", rep); gsub(/["\r]/, "", rep) } }
             else blk = blk " " $0
             next }
    n >= 2 && !got && $0 !~ /^[ \t\r]*$/ { first = $0; sub(/\r$/, "", first); got = 1 }
    n >= 2 && /^[ \t]*(```|~~~)/ { fence = !fence; next }
    n >= 2 && !fence && /^>[ \t]*[^ \t]/ { q = 1 }
    n >= 2 && !fence && /^\*\*Given\*\*:/ { g = 1 }
    END { printf "%s|%s|%s|%s|%s|%d|%d|%d|%s\n", at, uat, who, rep, ses, isag, (q && g) + 0, (haskey || (!keyonly && first ~ /^@/)) + 0, first }
  ' < <(nobom "$1")
}

printf '%s\n' "$BOARD"/*/ | while IFS= read -r lane; do
  lane="${lane%/}"; [ -f "$lane/index.md" ] || continue
  case "$(basename "$lane")" in .*) continue ;; esac
  o=$(fm_last "$lane/index.md" order)
  printf '%s\t%s\n' "${o:-999999999}" "$lane"
done | sort -n | while IFS=$'\t' read -r _ lane; do
  lt=$(title_of "$lane/index.md")
  case "$lt" in [Dd]one) continue ;; esac
  nolane=; case "$NONE_LANES" in *$'\n'"$lt"$'\n'*) nolane=1 ;; esac
  agent=; case "$AGENT_LANES" in *$'\n'"$lt"$'\n'*) agent=1 ;; esac
  topcard=
  if [ "$lt" = Approved ]; then   # the first card by (rank, order); no rank sorts last
    topcard=$(for card in "$lane"/*/; do
      card="${card%/}"; [ -f "$card/index.md" ] || continue
      co=$(fm_last "$card/index.md" order)
      rk=-; [ -z "$PRI" ] || rk=$(printf '%s\n' "$PRI" | awk -F'\t' -v p="$card/index.md" '$1 == p && $3 != "-" { print $3; found = 1; exit } END { if (!found) print "-" }')
      printf '%s\t%s\t%s\n' "$rk" "${co:-999999999}" "$card"
    done | awk -F'\t' '{ r = ($1 == "-") ? 1 : 0; k = $1 + 0; o = $2 + 0   # ranked before unranked, compared explicitly: no sentinel a big rank could pass
      if (!n || r < br || (r == br && (k < bk || (k == bk && (o < bo || (o == bo && $3 < bc)))))) { n = 1; br = r; bk = k; bo = o; bc = $3 } }
      END { print bc }')
  fi
  for card in "$lane"/*/; do
    card="${card%/}"; [ -f "$card/index.md" ] || continue
    co=$(fm_last "$card/index.md" order)
    printf '%s\t%s\n' "${co:-999999999}" "$card"
  done | sort -n | while IFS=$'\t' read -r _ card; do
    id=$(basename "$card"); ct=$(title_of "$card/index.md")
    rows=$(for c in "$card"/comments/*/; do
      c="${c%/}"; [ -f "$c/index.md" ] || continue
      cn="${c##*/}"; [ "${cn#.}" = "$cn" ] || continue   # a dot-folder (.draft)
      printf '%s|%s|%s\n' "$(basename "$c")" "$c" "$(row "$c/index.md")"
    done | LC_ALL=C awk -F'|' '{ print $3 "|" $0 }' | LC_ALL=C sort | LC_ALL=C cut -d'|' -f2-)   # bytes, as row(): a byte that is not UTF-8 stops a UTF-8 sort or cut
    own_uuid=; own_path=; st_sess=; st_path=; ask_uuid=; ask_at=; ask_path=
    declare -a replies=() own_ats=() own_reps=() trial_reps=()
    while IFS='|' read -r uuid path at uat who rep ses isag qt isq first; do
      [ -n "$uuid" ] || continue
      if [ "$isag" = 1 ] && [ -n "$uat" ] && [ "$isq" = 1 ]; then ask_uuid=$uuid; ask_at=$uat; ask_path="${path#"$BOARD"/}/index.md"; fi   # rows are in (at, uuid) order: the last ask is the newest
      if [ "$who" = owner ] && [ -n "$uat" ]; then own_ats+=("$uat"); own_reps+=("$rep"); fi
      [ -z "$ses" ] || { st_sess=$ses; st_path="${path#"$BOARD"/}/index.md"; }   # the latest agent comment with a session, rows in time order
      [ "$isag" = 1 ] && [ "$qt" = 1 ] && [ -n "$uat" ] && [ -n "$rep" ] && trial_reps+=("$rep")   # the trial's ruling record, in reply to an ask
      [ "$who" = board ] && continue   # the app'"'"'s move receipt: no reply
      [ "$who" = owner ] && { own_uuid=$uuid; own_path="${path#"$BOARD"/}/index.md"; }
      [ "$who" = agent ] && [ -n "$rep" ] && replies+=("$rep")
    done <<<"$rows"
    lstate=; lmins=
    if [ -n "$LEASE_OK" ]; then
      lrow=$(printf '%s\n' "$LEASES" | awk -F'\t' -v u="$id" '$1 == u { print $4 "\t" $3; exit }')
      lstate="${lrow%%$'\t'*}"; lmins="${lrow#*$'\t'}"; lmins="${lmins%% *}"
      [ -n "$lrow" ] || lstate=none   # no row: no claimed at all (unstaked reads only this)
      case "$lstate" in live|lapsed|none) ;; *) lstate= ;; esac   # voided: no lease
    fi
    answered=; for r in ${replies[@]+"${replies[@]}"}; do [ "$r" = "$own_uuid" ] && answered=1; done
    istop=; [ "$card" != "$topcard" ] || istop=1
    unm=   # an open ask with no mark: no owner comment later than it or in reply to it, and no waiting
    if [ -n "$ask_uuid" ]; then
      unm=1; i=0; for oa in ${own_ats[@]+"${own_ats[@]}"}; do { [[ "$oa" > "$ask_at" ]] || [ "${own_reps[$i]}" = "$ask_uuid" ]; } && unm=; i=$((i + 1)); done
      for tr in ${trial_reps[@]+"${trial_reps[@]}"}; do [ "$tr" = "$ask_uuid" ] && unm=; done
      [ -z "$unm" ] || ! has_waiting "$card/index.md" || unm=
    fi
    # the top card of Approved is the first by (rank, order), leased or not; the next never takes its place
    if [ -n "$own_uuid" ] && [ -z "$answered" ]; then
      printf 'comment\t%s\t%s\t%s\t%s\towner\t%s\n' "$NAME" "$id" "$lt" "$ct" "$own_path"
    elif [ -z "$unm" ] && [ -n "$LEASE_OK" ] && [ -n "$agent" ] && { [ -z "$lstate" ] || [ "$lstate" = none ]; } && { [ "$lt" != Approved ] || [ -n "$istop" ]; }; then
      printf 'arm\t%s\t%s\t%s\t%s\t-\t-\n' "$NAME" "$id" "$lt" "$ct"
    fi
    [ -z "$unm" ] || [ -n "$nolane" ] || printf 'unmarked\t%s\t%s\t%s\t%s\t-\t%s\n' "$NAME" "$id" "$lt" "$ct" "$ask_path"
    case "$lstate" in
      live) printf 'held\t%s\t%s\t%s\t%s\t-\t%sm\n' "$NAME" "$id" "$lt" "$ct" "$lmins" ;;
      lapsed) printf 'stale\t%s\t%s\t%s\t%s\t-\t%sm\n' "$NAME" "$id" "$lt" "$ct" "$lmins" ;;
      none) if [ -n "$st_sess" ] && is_working_lane "$lt" && ! has_waiting "$card/index.md"; then
          printf 'unstaked\t%s\t%s\t%s\t%s\t-\t%s\n' "$NAME" "$id" "$lt" "$ct" "$st_path"; fi ;;
    esac
  done
done
[ -n "$LEASE_OK" ] || exit 1
