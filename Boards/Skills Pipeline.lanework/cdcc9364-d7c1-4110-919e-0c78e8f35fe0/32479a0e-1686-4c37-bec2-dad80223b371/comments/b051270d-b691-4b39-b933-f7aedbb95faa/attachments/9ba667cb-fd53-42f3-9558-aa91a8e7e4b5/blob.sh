#!/bin/bash
# Renamed-lane and renamed-value results, on throwaway boards only. Scripts come from the worktree at 8197922a.
set -euo pipefail
W=${W:?set W to a worktree at 8197922a}
S="${W:?}/skills"
T=$(mktemp -d "${TMPDIR:-/tmp}/lw-inv.XXXXXX"); T=$(cd "${T:?}" && pwd -P)
mkdir -p "${T:?}/tmp"; export TMPDIR="${T:?}/tmp" PYTHONDONTWRITEBYTECODE=1
unset CLAUDE_CODE_SESSION_ID CLAUDE_PID CLAUDE_MODEL 2>/dev/null || true
M=(--model scratch)
sess() { env CLAUDE_CODE_SESSION_ID=scratch-inventory CLAUDE_PID=$$ "$@"; }
guide() { printf '<!-- lanework-agent-guide v131 -->\n' > "$1/CLAUDE.md"; }
pipe() { # pipe <name>: a pipeline board
  local b="${T:?}/$1.lanework"
  "$S/lanework/scripts/found-board.sh" "$b" --index "$S/lanework/templates/pipeline-index.md" --lanes "$S/lanework/templates/pipeline-lanes.md" --labels priority --var project=Scratch --var verified=tests "${M[@]}" >/dev/null
  guide "$b"; B="$b"; }
plan() { local b="${T:?}/$1 Plan.lanework"; "$S/plan/scripts/found-plan-board.sh" "$b" "${M[@]}" >/dev/null; guide "$b"; B="$b"; }
disc() { local b="${T:?}/$1 Discovery.lanework"; "$S/discovery/scripts/found-discovery-board.sh" "$b" "${M[@]}" >/dev/null; guide "$b"; B="$b"; }
lane() { local f; for f in "$B"/*/index.md; do if grep -qxF "title: \"$1\"" "$f"; then dirname "$f"; return 0; fi; done; echo "no lane $1" >&2; return 1; }
retitle() { local d; d=$(lane "$1"); sed -i '' "s/^title: \"$1\"\$/title: $2/" "$d/index.md"; }
rename() { retitle "$1" "\"$2\""; }
card() { # card <lane dir> <title> -> id in C
  C=$(uuidgen | tr 'A-Z' 'a-z'); mkdir -p "$1/$C"
  printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\norder: 1024\n---\nbody\n' "$2" > "$1/$C/index.md"; }
where() { local d; d=$(ls -d "$B"/*/"$1"); sed -n 's/^title: //p' "$(dirname "$d")/index.md"; }
run() { local rc=0 o; o=$("$@" 2>&1) || rc=$?; printf '%s\n' "$o" | sed -e "s#${T:?}#<scratch>#g" -e "s#${W:?}#<repo>#g"; echo "exit $rc"; }
h() { printf '\n== %s\n' "$*"; }
start_f="${T:?}/start.md"; printf 'START: scratch\n' > "$start_f"
body="${T:?}/body.md"; printf 'A question.\n\n## Options\n\n- A: one\n- B: two\n\n## Recommended\n\nA. because.\n' > "$body"
res="${T:?}/res.md"; printf '**done**\n' > "$res"

h "R01 start-card: Approved kept (control), card in Ideas"
pipe r01; card "$(lane Ideas)" c; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"; echo "card in: $(where "$C")"
h "R02 start-card: Approved renamed Ready, card in Ideas"
pipe r02; rename Approved Ready; card "$(lane Ideas)" c; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"; echo "card in: $(where "$C")"; run sess "$S/lanework/scripts/lease.sh" release "$B" "$C" "${M[@]}"
h "R03 start-card: Active renamed Doing"
pipe r03; rename Active Doing; card "$(lane Approved)" c; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"
h "R04 start-card: plan board, Frontier kept (control)"
plan r04; card "$(lane Frontier)" t; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"
h "R05 start-card: plan board, Frontier renamed Next"
plan r05; rename Frontier Next; card "$(lane Next)" t; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"; echo "card in: $(where "$C")"; run sess "$S/lanework/scripts/lease.sh" release "$B" "$C" "${M[@]}"
h "R06 claim-ticket: Working renamed Doing"
plan r06; rename Working Doing; card "$(lane Frontier)" t; run sess "$S/plan/scripts/claim-ticket.sh" "$B" "$C" "${M[@]}"

h "R07 move-card unstaked note: Active kept (control)"
pipe r07; card "$(lane Approved)" c; run sess "$S/work/scripts/move-card.sh" "$B" "$C" Active "${M[@]}"
h "R08 move-card: Active renamed Doing"
pipe r08; rename Active Doing; card "$(lane Approved)" c; run sess "$S/work/scripts/move-card.sh" "$B" "$C" Doing "${M[@]}"

worked() { # an agent comment with a session on card $2 of lane $1
  local d="$1/$2/comments/$(uuidgen | tr 'A-Z' 'a-z')"; mkdir -p "$d"
  printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-01-01T00:00:00Z, by: {name: a, kind: agent, session: "s1"}}\n---\nworked\n' > "$d/index.md"; }
ask() { # an unmarked keyed ask on card $2 of lane $1
  local d="$1/$2/comments/$(uuidgen | tr 'A-Z' 'a-z')"; mkdir -p "$d"
  printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-01-01T00:00:01Z, by: {name: a, kind: agent}}\nask:\n  for: anyone\n---\nGo?\n' > "$d/index.md"; }
owner() { local d="$1/$2/comments/$(uuidgen | tr 'A-Z' 'a-z')"; mkdir -p "$d"; printf -- '---\nschema: 1\nkind: comment\ncreated: {at: 2026-01-02T00:00:00Z}\n---\nhello\n' > "$d/index.md"; }
lines() { "$@" | awk -F'\t' '{ print $1, "| lane=" $4, "| card=" $5 }'; }

h "R09 lint-leases and arm-pass unstaked: Active kept (control)"
pipe r09; L=$(lane Active); card "$L" worked-card; worked "$L" "$C"
run "$S/work/scripts/lint-leases.sh" "$B" ; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R10 lint-leases and arm-pass unstaked: Active renamed Doing"
pipe r10; rename Active Doing; L=$(lane Doing); card "$L" worked-card; worked "$L" "$C"
run "$S/work/scripts/lint-leases.sh" "$B"; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R11 arm-pass: finished card in Done (owner comment + open ask), control"
pipe r11; L=$(lane Done); card "$L" finished; ask "$L" "$C"; card "$L" finished2; owner "$L" "$C"; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R12 arm-pass: Done renamed Shipped"
pipe r12; rename Done Shipped; L=$(lane Shipped); card "$L" finished; ask "$L" "$C"; card "$L" finished2; owner "$L" "$C"; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R13 arm-pass: Done spelled done, then DONE"
pipe r13; rename Done done; L=$(lane done); card "$L" finished; owner "$L" "$C"; run lines "$S/watch/scripts/arm-pass.sh" "$B"; rename done DONE; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R14 arm-pass: Approved, Shaping, Active kept (control: one card each)"
pipe r14; for l in Shaping Approved Active; do card "$(lane $l)" "in-$l"; done; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R15 arm-pass: the same three renamed Design, Ready, Doing"
pipe r15; rename Shaping Design; rename Approved Ready; rename Active Doing; for l in Design Ready Doing; do card "$(lane $l)" "in-$l"; done; run lines "$S/watch/scripts/arm-pass.sh" "$B"
h "R16 arm-pass: two cards in Approved (only the first is armed), then Approved renamed and passed as an agent lane title"
pipe r16; L=$(lane Approved); card "$L" first; card "$L" second; sed -i '' 's/^order: 1024/order: 2048/' "$L/$C/index.md"; run lines "$S/watch/scripts/arm-pass.sh" "$B"
rename Approved Ready; run lines "$S/watch/scripts/arm-pass.sh" "$B" Ready
h "R17 arm-pass none lane: ask with no waiting in Deferred (control), then renamed Later"
pipe r17; D=$(uuidgen | tr 'A-Z' 'a-z'); mkdir -p "$B/$D"; printf -- '---\nschema: 1\nkind: lane\ntitle: "Deferred"\norder: 9000\n---\n' > "$B/$D/index.md"; card "$B/$D" put-off; ask "$B/$D" "$C"
run lines "$S/watch/scripts/arm-pass.sh" "$B"; rename Deferred Later; run lines "$S/watch/scripts/arm-pass.sh" "$B"

ft() { "$S/plan/scripts/file-ticket.sh" "$B" "$1" --type grilling --body "$res" "${M[@]}" "${@:2}"; }
bid() { sed -n 's/^id: //p' "$B/index.md"; }
lk() { printf 'lanework://%s/%s' "$(bid)" "$(basename "$1")"; }
tk() { local out; out=$(ft "$@"); sed -n 1p <<<"$out" | sed 's#.*/##'; }
h "R18 file-ticket: dependency in Resolved, control"
plan r18; a=$(tk dep); mv "$(ls -d "$B"/*/"$a")" "$(lane Resolved)/"; run ft child --depends "$(lk "$a")"
h "R19 file-ticket and frontier: Resolved renamed Closed"
plan r19; a=$(tk dep); rename Resolved Closed; mv "$(ls -d "$B"/*/"$a")" "$(lane Closed)/"; run ft child --depends "$(lk "$a")"; run "$S/plan/scripts/frontier.sh" "$B"
h "R20 file-ticket: dependency in Out of scope, control"
plan r20; a=$(tk dep); mv "$(ls -d "$B"/*/"$a")" "$(lane 'Out of scope')/"; run ft child --depends "$(lk "$a")"
h "R21 file-ticket and frontier: Out of scope renamed Dropped"
plan r21; a=$(tk dep); rename 'Out of scope' Dropped; mv "$(ls -d "$B"/*/"$a")" "$(lane Dropped)/"; run ft child --depends "$(lk "$a")"; run "$S/plan/scripts/frontier.sh" "$B"
h "R22 file-ticket: Blocked renamed, Frontier renamed"
plan r22; rename Blocked Waiting; run ft one
plan r22b; rename Frontier Next; run ft one
h "R23 frontier: Frontier, Blocked, Working renamed"
plan r23; a=$(tk one); rename Frontier Next; rename Blocked Waiting; rename Working Doing; run "$S/plan/scripts/frontier.sh" "$B"

rs() { "$S/plan/scripts/resolve-ticket.sh" "$B" "$1" --resolution "$res" "${M[@]}" "${@:2}"; }
setup_pair() { plan "$1"; a=$(tk dep); b=$(tk child --depends "$(lk "$a")"); mv "$(ls -d "$B"/*/"$a")" "$(lane Working)/"; }
h "R24 resolve-ticket unblock: control"
setup_pair r24; run rs "$a"; echo "child in: $(where "$b")"
h "R25 resolve-ticket: Blocked renamed Waiting"
setup_pair r25; rename Blocked Waiting; run rs "$a"; echo "child in: $(where "$b")"
h "R26 resolve-ticket: Frontier renamed Next"
setup_pair r26; rename Frontier Next; run rs "$a"; echo "child in: $(where "$b")"
h "R27 resolve-ticket: Resolved renamed; Working renamed; Out of scope renamed"
setup_pair r27; rename Resolved Closed; run rs "$a"
setup_pair r27b; rename Working Doing; run rs "$a"
setup_pair r27c; rename 'Out of scope' Dropped; run rs "$a" --to out-of-scope
h "R28 resolve-ticket --to out-of-scope: ticket in a lane titled 'Blocked Working'"
plan r28; a=$(tk one); rename Map 'Blocked Working'; mv "$(ls -d "$B"/*/"$a")" "$(lane 'Blocked Working')/"; run rs "$a" --to out-of-scope

fq() { "$S/discovery/scripts/file-question.sh" "$B" "Q title" --round 1 --body "$body" "${M[@]}"; }
h "R29 file-question: Asked renamed Open"
disc r29; rename Asked Open; run fq
h "R30 file-record: Decisions renamed; Asked renamed"
disc r30; out=$(fq 2>/dev/null); q=$(sed -n 1p <<<"$out" | sed 's#.*/##'); rename Decisions Records
run "$S/discovery/scripts/file-record.sh" "$B" "$q" --record ADR --title t --body "$res" "${M[@]}"; rename Records Decisions; rename Asked Open
run "$S/discovery/scripts/file-record.sh" "$B" "$q" --record ADR --title t --body "$res" "${M[@]}"
h "R31 settle-question: Settled renamed; Parked renamed"
disc r31; out=$(fq 2>/dev/null); q=$(sed -n 1p <<<"$out" | sed 's#.*/##'); rename Settled Answered; rename Parked Shelved
run "$S/discovery/scripts/settle-question.sh" "$B" "$q" --ruling "$res" "${M[@]}"
run "$S/discovery/scripts/settle-question.sh" "$B" "$q" --ruling "$res" --to parked "${M[@]}"

labels() { sed -n '/^labels:/,/^[a-z-]*:/p' "$1" | sed '$d'; }
h "R32 file-ticket: the board's ticket kind lists only Interview in place of Grilling"
plan r32; sed -i '' 's/{text: "Grilling", rank: 1/{text: "Interview", rank: 1/' "$B/index.md"; grep -n 'Interview\|Grilling", rank' "$B/index.md" | cut -c1-80
a=$(tk one); labels "$(ls -d "$B"/*/"$a")/index.md"
h "R33 file-record: the board defines record as {Architecture, Product} and status as {live}"
disc r33; out=$(fq 2>/dev/null); q=$(sed -n 1p <<<"$out" | sed 's#.*/##')
perl -pi -e 's/"ADR", rank: 1/"Architecture", rank: 1/; s/"PDR", rank: 2/"Product", rank: 2/; s/"accepted", rank: 1/"live", rank: 1/' "$B/index.md"; sed -n '/^config:/,/^created/p' "$B/index.md"
out=$("$S/discovery/scripts/file-record.sh" "$B" "$q" --record ADR --title t --body "$res" "${M[@]}"); a=$(sed -n 1p <<<"$out" | sed 's#.*/##'); labels "$(ls -d "$B"/*/"$a")/index.md"
h "R34 file-question: the board defines no round kind"
disc r34; sed -i '' '/type: "*round/,+0d' "$B/index.md"; sed -n '/^config:/,/^created/p' "$B/index.md"; out=$(fq 2>/dev/null); q=$(sed -n 1p <<<"$out" | sed 's#.*/##'); labels "$(ls -d "$B"/*/"$q")/index.md"

hd() { python3 -B "$S/heal/scripts/heal-descriptors.py" "$@"; }
h "R35 heal-descriptors: Agent lanes bullet renamed Unasked lanes"
pipe r35; sed -i '' 's/^- \*\*Agent lanes\*\*/- **Unasked lanes**/' "$B/index.md"; run hd "$B" --apply "${M[@]}"; grep -n '^- \*\*Unasked\|^- \*\*Agent' "$B/index.md" | cut -c1-90
h "R36 heal-descriptors: two of eight lanes renamed"
pipe r36; rename Shaping Design; rename Approved Ready; sed -i '' '/^- \*\*Agent lanes\*\*/d' "$B/index.md"; run hd "$B"; run hd "$B" --apply "${M[@]}"; grep -n '^- \*\*Agent' "$B/index.md" | cut -c1-110
h "R37 heal-descriptors: three of eight renamed"
pipe r37; rename Shaping Design; rename Approved Ready; rename Active Doing; run hd "$B"
h "R38 heal-descriptors: Two human gates renamed, Agent lanes absent"
pipe r38; sed -i '' -e '/^- \*\*Agent lanes\*\*/d' -e 's/^- \*\*Two human gates\*\*/- **Owner gates**/' "$B/index.md"; run hd "$B" --apply "${M[@]}"; grep -n '^- \*\*' "$B/index.md" | cut -c1-40
h "R39 heal-descriptors: released Flow sentence and Tasks clause under another bullet name"
pipe r39; sed -i '' "s/^- \*\*Flow\*\*.*/- **Path**: Ideas to Done, and Tasks as the owner's side entrance for chores that need no shaping./" "$B/index.md"; run hd "$B"

h "R40 reserved name tracker"
pipe r40; card "$(lane Ideas)" c; run "$S/work/scripts/move-card.sh" "$B" "$C" Issues "${M[@]}" --name tracker

tm() { # tm <label> <title scalar as written> [nokind]: one worked card in the Active lane written that way
  pipe "tm$1"; local L; L=$(lane Active); retitle Active "$2"; [ "${3:-}" != nokind ] || sed -i '' '/^kind: lane$/d' "$L/index.md"
  card "$L" c; worked "$L" "$C"; local c="$C" mc ll ap hh sc
  ll=$("$S/work/scripts/lint-leases.sh" "$B" 2>/dev/null | grep -c 'worked without' || true)
  ap=$("$S/watch/scripts/arm-pass.sh" "$B" 2>/dev/null | grep -c '^unstaked' || true)
  hh=$(hd "$B" | grep -c 'lanes outside the set\|no known' || true)
  card "$(lane Approved)" d; mc=$(sess "$S/work/scripts/move-card.sh" "$B" "$C" Active "${M[@]}" 2>&1 >/dev/null | grep -o 'no lane.*\|unstaked' | head -1 || true)
  printf '%-34s lint-leases=%s arm-pass=%s heal-outside-set=%s move-card=%s\n' "title: $2 ${3:-}" "$ll" "$ap" "$hh" "${mc:-moved}"; }
h "R41 one Active lane, several spellings: which readers still see it (1 = sees a worked card; heal 0 = in the set)"
tm a 'Active'; tm b '"Active"'; tm c '"Active" # build'; tm d 'Active # build'; tm e '"Active "'; tm f '"\\u0041ctive"'; tm g 'active'; tm i '"Active"' nokind
h "R42 start-card: Approved lane with no kind key, card in Ideas (the gate)"
pipe r42; sed -i '' '/^kind: lane$/d' "$(lane Approved)/index.md"; card "$(lane Ideas)" c; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"; echo "card in: $(where "$C")"; run sess "$S/lanework/scripts/lease.sh" release "$B" "$C" "${M[@]}"
h "R43 start-card: lane titled approved (lower case), card in Ideas"
pipe r43; rename Approved approved; card "$(lane Ideas)" c; run sess "$S/work/scripts/start-card.sh" "$B" "$C" --comment "$start_f" "${M[@]}"; echo "card in: $(where "$C")"; run sess "$S/lanework/scripts/lease.sh" release "$B" "$C" "${M[@]}"
echo
echo "population: boards under the scratch folder: $(ls -d "${T:?}"/*.lanework | wc -l | tr -d ' ')"
