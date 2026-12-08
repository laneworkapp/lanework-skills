#!/bin/bash
# merge-case.sh: the merge skill's smoke case. One scratch repo, cloned twice; each clone makes
# one instance of every row in merge/references/rules.md; then a merge (or rebase) with the driver
# installed, then merge-board.sh. Exits non-zero on the first failed assertion.
# usage: tests/merge-case.sh <scratch dir> <mode>
#   merge|rebase|nodriver: every row at once (nodriver: the pass alone, after git's markers)
#   clean: git finishing by itself, then a loss it must stop for; rebasemove: a later move in a rebase;
#   dirty: an uncommitted local edit in a conflicted card, carried as ours
#   appside: side B is bytes the Lanework app wrote (tests/fixtures/app-writes/), side A is scripted edits to the same items
#   delete: a whole card deleted on one side, edited or moved on the other: the survivor's whole tree comes back
#   deleteadd: a whole card deleted on one side, a comment, attachment or relation only added on the other: restored whole
#   stamps: a zone-less or loosely written `modified` stamp; interrupt: the pass interrupted at its first write
#   reactions: a comment's reactions changed on both sides (both add; one removes while the other adds; both add beside two
#   identical entries with no emoji), `modified` untouched
#   lanegone: one side removes a whole lane with `git rm -r`, the other changes a card in it: to the trash, or its other live place
#   laneadd: one side deletes a lane, the other adds a card to it or moves one in; git finishes, the pass places them
#   retired: retired keys already on both sides (untouched card, both-sides-edited card, a card one side moved, a rebase, a card
#   moved by hand) never fail the pass, nor does a union of kindless labels (each side adds one, both replace one, a removal
#   against an edit); a DEPRECATED line on neither side, or more copies than both sides hold together (stand-in validators),
#   still does; a side that cannot be read is named on stderr (a `git` shim)
#   blocked [phase...]: a plain file or a symlink where the pass needs a folder (phases: comments card trash attach restore stopped
#   linkcomments linkcard deadlink linkattach linkstopped rerun vialink linkmc linkid linkattid linksame linkindex deadindex
#   ebdone ebtrash xatrash;
#   default all)
#   newlayout: the layout the current app writes (tools in .bin/, guide parts in .agentguide/): the higher version wins, and the
#   pass validates with the board's .bin/ validator
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; SK="$ROOT/skills"
BORROW="$ROOT/Boards/Skills Pipeline.lanework"
T="${1:?usage: merge-case.sh <dir> <mode>}"; MODE="${2:?merge, rebase, nodriver, clean, rebasemove, dirty, appside, delete, deleteadd, stamps, interrupt, reactions, lanegone, laneadd, retired, blocked or newlayout}"
case "$MODE" in merge|rebase|nodriver|clean|rebasemove|dirty|appside|delete|deleteadd|stamps|interrupt|reactions|lanegone|laneadd|retired|blocked|newlayout) ;; *) echo "merge-case: unknown mode '$MODE'" >&2; exit 2 ;; esac
. "$SK/lanework/scripts/lib.sh"
MRG="$SK/merge/scripts/lanework-merge.py"
fail() { echo "merge-case ($MODE): $*" >&2; exit 1; }
G() { git -C "$1" "${@:2}"; }

W="$T/merge-$MODE"; rm -rf "$W"; mkdir -p "$W"
# VAL: a scratch copy of the borrowed board's guide and .schema/, the tools in .schema/bin/ whichever layout the board has
VAL="$W/borrowed"; mkdir -p "$VAL"; cp -R "$BORROW/.schema" "$VAL/.schema"; cp "$BORROW/CLAUDE.md" "$VAL/CLAUDE.md"
if [ -d "$BORROW/.bin" ]; then mkdir -p "$VAL/.schema/bin"; cp "$BORROW/.bin"/*.py "$VAL/.schema/bin/"; fi
O="$W/origin"; mkdir -p "$O/Lanework"; git init -q -b main "$O"
G "$O" config user.email t@t; G "$O" config user.name t
BN="Lanework/Acme Pipeline.lanework"; P="$O/$BN"
"$SK/lanework/scripts/found-board.sh" "$P" --index "$SK/lanework/templates/pipeline-index.md" \
  --lanes "$SK/lanework/templates/pipeline-lanes.md" --var project=Acme --var verified=x --model test >/dev/null
cp -R "$VAL/.schema" "$P/.schema"; cp "$VAL/CLAUDE.md" "$P/CLAUDE.md"
lane() { basename "$(lane_by_title "$1/$BN" "$2")"; }
IDEAS=$(lane "$O" Ideas); APPROVED=$(lane "$O" Approved); ACTIVE=$(lane "$O" Active); DONE=$(lane "$O" Done)

T0=2026-01-01T00:00:00Z; TA=2026-01-02T00:00:00Z; TB=2026-01-03T00:00:00Z; TA2=2026-01-04T00:00:00Z
BY0='{name: owner, kind: human}'; BYA='{name: alice, kind: human}'; BYB='{name: bob, kind: human}'
TXT='kind: {type: text, text: Text, icon: {glyph: tag}}'
PRI='kind: {type: priority, text: Priority, icon: {glyph: flag}}'
for n in T1 Y1 K1 AT1 L1 S1 M1 M2 TR1 TR2 TT AA D1 KC AT R1 RL RT RNA RNB RR RTO LC AK AKC AK2 AK2C AKR AKRC; do eval "$n=$(uuid)"; done
# two differing leases (lease.sh's block form, real-length session ids): Q6, the later `modified` side's `claimed` wins whole
LSA=$(uuid); LSB=$(uuid)
leaseof() { printf 'claimed:\n  by: {name: claude, kind: agent, model: test, session: "%s"}\n  until: %s' "$1" "$2"; }

# card <repo> <lane> <id> <title> <at> <by> <body> [extra frontmatter lines]
card() {
  local d="$1/$BN/$2/$3"; mkdir -p "$d"
  { printf -- '---\nschema: 1\nkind: card\ntitle: "%s"\norder: %s\n' "$4" "${ORD:-1024}"
    [ -n "${8:-}" ] && printf '%s\n' "$8"
    printf 'created:  {at: %s, by: {name: owner, kind: human, card: "%s"}}\nmodified: {at: %s, by: %s}\n---\n%s\n' "$T0" "$3" "$5" "$6" "$7"
  } > "$d/index.md"
}
comment() { # <card dir> <id> <at> <by> <body>
  mkdir -p "$1/comments/$2"
  printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n%s\n' \
    "$T0" "$BY0" "$3" "$4" "$5" > "$1/comments/$2/index.md"
}
relation() { # <card dir> <id> <at> <by> <body> [.trash/]; REL= and TO= (a card id) override rel and to
  local d="$1/relations/${6:-}$2"; mkdir -p "$d"
  printf -- '---\nschema: 1\nkind: relation\nrel: "%s"\nto: "lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/%s"\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n%s\n' \
    "${REL:-traces-to}" "${TO:-$K1}" "$T0" "$BY0" "$3" "$4" "$5" > "$d/index.md"
}
setboard() { # <repo> <at> <by> <value:rank>...
  local f="$1/$BN/index.md" at="$2" by="$3" vals="" v; shift 3
  for v in "$@"; do vals="$vals        - text: \"${v%:*}\"\n          rank: ${v#*:}\n"; done
  perl -0pi -e "s/^config:.*?(?=^created:)/config:\n  show-card-body: 3\n  labels:\n    - type: \"status\"\n      text: \"Status\"\n      values:\n$vals/ms; s/^modified: .*\$/modified: {at: $at, by: $by}/m" "$f"
}
cardfile() { echo "$1/$BN/$(cd "$1/$BN" && ls -d */"$2" .trash/"$2" 2>/dev/null | head -1)/index.md"; }

# ---- base
for n in T1 Y1 K1 AT1 L1 S1 M1 M2 TR1 TR2 TT D1 R1 LC; do
  extra=""; [ "$n" = L1 ] && extra="labels: [{text: \"x\", $TXT}]"; ORD=1024; [ "$n" = S1 ] && ORD=5000
  ORD=$ORD card "$O" "$IDEAS" "${!n}" "$n base" "$T0" "$BY0" "$n base body." "$extra"
done
comment "$O/$BN/$IDEAS/$K1" "$KC" "$T0" "$BY0" "K1 base comment."
# a question's `ask` key: ASKFOR and ASKC (an extra option line) vary it per side
askcomment() { # <card dir> <id> <at> <by> <body>
  mkdir -p "$1/comments/$2"; local c=""; [ -z "${ASKC:-}" ] || c='    - {label: C, text: "Both."}'$'\n'
  printf -- '---\nschema: 1\nkind: comment\nask:\n  for: %s\n  options:\n    - {label: A, text: "Yes."}\n    - {label: B, text: "No."}\n%s    - {label: Recap, text: "Explain this in plain terms first"}\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n%s\n' \
    "${ASKFOR:-anyone}" "$c" "$T0" "$BY0" "$3" "$4" "$5" > "$1/comments/$2/index.md"
}
card "$O" "$IDEAS" "$AK" "AK base" "$T0" "$BY0" "AK base body."
askcomment "$O/$BN/$IDEAS/$AK" "$AKC" "$T0" "$BY0" "AK base question."
card "$O" "$IDEAS" "$AK2" "AK2 base" "$T0" "$BY0" "AK2 base body."
askcomment "$O/$BN/$IDEAS/$AK2" "$AK2C" "$T0" "$BY0" "AK2 base question."
card "$O" "$IDEAS" "$AKR" "AKR base" "$T0" "$BY0" "AKR base body."
askcomment "$O/$BN/$IDEAS/$AKR" "$AKRC" "$T0" "$BY0" "AKR base question."
relation "$O/$BN/$IDEAS/$R1" "$RL" "$T0" "$BY0" "R1 base relation."
relation "$O/$BN/$IDEAS/$R1" "$RT" "$T0" "$BY0" "R1 base trashed relation." .trash/
relation "$O/$BN/$IDEAS/$R1" "$RR" "$T0" "$BY0" "R1 rel relation."
relation "$O/$BN/$IDEAS/$R1" "$RTO" "$T0" "$BY0" "R1 to relation."
A="$O/$BN/$IDEAS/$AT1/attachments/$AT"; mkdir -p "$A"; printf 'base-bytes' > "$A/blob.png"
printf -- '---\nschema: 1\nkind: attachment\ntitle: "shot"\nextension: png\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n' "$T0" "$BY0" "$T0" "$BY0" > "$A/index.md"
setboard "$O" "$T0" "$BY0" Open:1
printf 'base notes\n' > "$P/notes.txt"
mkdir -p "$P/.log"; printf '# lanework-board-log v1\n2026-01-01T00:00:00Z info board.open base\n' > "$P/.log/2026-01-01.log"
python3 "$MRG" install "$O" >/dev/null
G "$O" add -A; G "$O" add -f "$BN/.log"; G "$O" commit -qm base
validate_board() {
  local out; out=$(python3 "$VAL/.schema/bin/lanework-validate.py" --schema "$VAL/.schema" "$1/$BN")
  grep -q '^failures    0 ' <<<"$out" && ! grep -q DEPRECATED <<<"$out" || { echo "$out"; fail "$2: board does not validate"; }
}
validate_board "$O" "base"
if [ "$MODE" = merge ]; then  # instrument check, once: the validator copied above must reject a numeric ask `for` (a copy without the `ask` rules passes it)
  rm -rf "$W/probe"; mkdir -p "$W/probe"; cp -R "$P" "$W/probe/board.lanework"
  PC="$W/probe/board.lanework/$IDEAS/$AK/comments/$(uuid)"; mkdir -p "$PC"; cp "$ROOT/tests/fixtures/ask-vectors/reject/for-a-number.md" "$PC/index.md"
  PRC=0; PO=$(python3 "$VAL/.schema/bin/lanework-validate.py" --schema "$VAL/.schema" "$W/probe/board.lanework") || PRC=$?
  PHIT=0; grep -q 'ask-for-invalid' <<<"$PO" || PHIT=1
  if [ "$PRC" -eq 0 ] || [ "$PHIT" -ne 0 ]; then
    echo "$PO"
    [ "$PHIT" -ne 0 ] || fail "probe: the board validator printed ask-for-invalid but exited 0: a numeric ask for fails nothing"
    [ "$PRC" -eq 0 ] || fail "probe: the board validator failed without ask-for-invalid (exit $PRC): it crashed or failed on something else; read its output above"
    fail "probe: the board validator accepted a numeric ask for (exit $PRC, no ask-for-invalid): its copy has no ask rules"
  fi
fi

git clone -q "$O" "$W/A"; git clone -q "$O" "$W/B"
for c in A B; do G "$W/$c" config user.email "$c@t"; G "$W/$c" config user.name "$c"; done
A="$W/A"; B="$W/B"; mvcard() { G "$1" mv "$BN/$2/$3" "$BN/$4/$3"; }
restamp() { perl -pi -e "s/^modified: .*\$/modified: {at: $2, by: $3}/" "$(cardfile "$1" "$4")"; }

# ---- small cases: git finishing on its own, a rebase with a later move, local edits
cm() { G "$1" add -A; G "$1" commit -qm "$2"; }
mclone() {
  M="$W/M"; D="$M/$BN"; git clone -q "$A" "$M"; G "$M" config user.email m@t; G "$M" config user.name m
  python3 "$MRG" install "$M" | grep -q 'already carries' || fail "install did not find the committed rule"
  G "$M" fetch -q "$B" main
}
lanebody() { # <repo> <lane> <at> <by> <body>
  perl -0pi -e "s/^modified: .*\$/modified: {at: $3, by: $4}/m; s/\n---\n.*\z/\n---\n$5\n/s" "$1/$BN/$2/index.md"
}
inhead() { for tok in "$@"; do G "$M" grep -q -F -- "$tok" HEAD -- "$BN" || fail "not committed: $tok"; done; }
clean_status() { [ -z "$(G "$M" status --porcelain -uall -- "$BN")" ] || { G "$M" status --porcelain -uall; fail "$1: board paths left uncommitted or untracked"; }; }
mcount() { { grep -l 'session: "merge"' "$1"/comments/*/index.md 2>/dev/null || true; } | wc -l | tr -d ' '; }
pass() { OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null) || { echo "$OUT"; fail "$1: merge-board.sh exited non-zero"; }; }
full() { # <repo> <id> <tag>: a card in Ideas with every kind of child
  local d="$1/$BN/$IDEAS/$2"; card "$1" "$IDEAS" "$2" "$3 base" "$T0" "$BY0" "$3 base body."
  comment "$d" "$(uuid)" "$T0" "$BY0" "$3 base comment one."; comment "$d" "$(uuid)" "$T0" "$BY0" "$3 base comment two."
  mkdir -p "$d/attachments/$(uuid)"; local a; a=$(ls -d "$d"/attachments/*); printf '%s-bytes' "$3" > "$a/blob.png"
  printf -- '---\nschema: 1\nkind: attachment\ntitle: "shot"\nextension: png\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n' "$T0" "$BY0" "$T0" "$BY0" > "$a/index.md"
  relation "$d" "$(uuid)" "$T0" "$BY0" "$3 base relation."
}
bdir() { dirname "$(cardfile "$O" "$1")"; }  # the card's folder in the base
allbase() { (cd "$(bdir "$1")" && find . -type f | sed 's#^\./##' | sort); }
restamped() { # <index.md> <what>: `modified` later than every side's (TA2 is the latest) and signed by the merge pass
  local m; m=$(grep '^modified: ' "$1") || fail "$2: no modified line"
  [[ "$(sed -E 's/^modified: \{at: ([^,]*),.*/\1/' <<<"$m")" > "$TA2" ]] && grep -qF 'session: "merge"' <<<"$m" || fail "$2: not restamped by the pass: $m"
}
whole() { # <card dir> <id> <what> [restamped]: every base file of the card there, byte for byte, and one merge comment;
  # restamped: index.md differs from the base only in a `modified` the pass wrote
  local f; [ -f "$1/index.md" ] || fail "$3: no index.md in ${1#$W/}"
  for f in $(allbase "$2"); do
    if [ -n "${4:-}" ] && [ "$f" = index.md ]; then
      [ "$(grep -v '^modified: ' "$(bdir "$2")/$f")" = "$(grep -v '^modified: ' "$1/$f")" ] || fail "$3: ${2:0:8}/index.md differs from the base beyond its modified line"
      restamped "$1/$f" "$3"; continue
    fi
    cmp -s "$(bdir "$2")/$f" "$1/$f" || fail "$3: ${2:0:8}/$f is not the base file, byte for byte"
  done
  [ "$(mcount "$1")" = 1 ] || fail "$3: want 1 merge comment, got $(mcount "$1")"
}
case "$MODE" in
newlayout)
  # base: the tools move to .bin/ (a validator stand-in: the borrowed one may look for its schema beside itself), the guide parts appear
  mkdir -p "$P/.bin" "$P/.agentguide"; mv "$P/.schema/bin"/*.py "$P/.bin/"; rm -rf "${P:?}/.schema/bin"
  mv "$P/.bin/lanework-validate.py" "$P/.bin/real-validate.py"
  wrap() { printf '#!/usr/bin/env python3\n# lanework-validate v%s\nimport os, sys\nh = os.path.dirname(os.path.realpath(__file__))\nos.execv(sys.executable, [sys.executable, os.path.join(h, "real-validate.py"), "--schema", os.path.join(os.path.dirname(h), ".schema")] + sys.argv[1:])\n' "$1"; }
  part() { printf '<!-- Part of the Lanework agent guide v%s: %s -->\n\n%s\n' "$1" "$2" "$3"; }
  hstub() { printf '#!/usr/bin/env python3\n# lanework-heal v%s\n# %s\n' "$1" "$2"; }
  catalog() { printf '<!-- lanework-heal-catalog v%s -->\n%s\n' "$1" "$2"; }
  wrap 900 > "$P/.bin/lanework-validate.py"; hstub 900 base > "$P/.bin/lanework-heal.py"; catalog 900 base > "$P/.bin/HEAL.md"
  part 900 cards base > "$P/.agentguide/cards.md"; part 900 lanes base > "$P/.agentguide/lanes.md"
  cm "$O" layout; for c in "$A" "$B"; do G "$c" pull -q --ff-only; done
  # one card both edit, so the merge stops and the pass runs; the higher version is ours for some files, theirs for others
  card "$A" "$IDEAS" "$Y1" "Y1 base" "$TA" "$BYA" "Y1 body TOKEN_A."; card "$B" "$IDEAS" "$Y1" "Y1 base" "$TB" "$BYB" "Y1 body TOKEN_B."
  wrap 901 > "$A/$BN/.bin/lanework-validate.py"; wrap 902 > "$B/$BN/.bin/lanework-validate.py"
  hstub 902 A > "$A/$BN/.bin/lanework-heal.py"; hstub 901 B > "$B/$BN/.bin/lanework-heal.py"
  catalog 901 A > "$A/$BN/.bin/HEAL.md"; catalog 902 B > "$B/$BN/.bin/HEAL.md"
  part 902 cards A > "$A/$BN/.agentguide/cards.md"; part 901 cards B > "$B/$BN/.agentguide/cards.md"
  part 901 lanes A > "$A/$BN/.agentguide/lanes.md"; part 902 lanes B > "$B/$BN/.agentguide/lanes.md"
  cm "$A" a1; cm "$B" b1; mclone
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 && fail "the merge should stop on Y1"
  # a validator left in .schema/bin/ that fails everything: .bin/ wins
  mkdir -p "$D/.schema/bin"; printf 'import sys\nsys.exit(1)\n' > "$D/.schema/bin/lanework-validate.py"
  pass "newlayout"
  grep -q 'validates (' <<<"$OUT" || { echo "$OUT"; fail "the board was not validated"; }
  nlv() { local got; got=$(sed -n "$2p" "$D/$1"); grep -q 'v902' <<<"$got" || fail "$1: the higher version was not kept: $got"; }
  nlv .bin/lanework-validate.py 2; nlv .bin/lanework-heal.py 2; nlv .bin/HEAL.md 1; nlv .agentguide/cards.md 1; nlv .agentguide/lanes.md 1
  [ -z "$(find "$D/.bin" "$D/.agentguide" -name '*.theirs*')" ] || fail "an app-owned file was kept beside: $(find "$D/.bin" "$D/.agentguide" -name '*.theirs*')"
  exit 0
  ;;
clean)
  # phase 1: nothing to lose, so git finishes by itself and leaves nothing behind
  card "$A" "$IDEAS" "$L1" "L1 base" "$TA" "$BYA" "L1 base body." "labels: [{text: \"x\", $TXT}, {text: \"y\", $TXT}]"
  card "$B" "$IDEAS" "$L1" "L1 base" "$TB" "$BYB" "L1 base body." "labels: [{text: \"x\", $TXT}, {text: \"z\", $TXT}]"
  BASEL=$(awk 'f{print} /^---$/{n++; if(n==2) f=1}' "$A/$BN/$IDEAS/index.md")
  lanebody "$A" "$IDEAS" "$TA" "$BYA" "LANE_A_TOP.\n\n$BASEL"; lanebody "$B" "$IDEAS" "$TB" "$BYB" "$BASEL\n\nLANE_B_END."
  lanebody "$A" "$APPROVED" "$TA" "$BYA" "APPR_A replaces the policy."; lanebody "$B" "$APPROVED" "$TB" "$BYB" "APPR_B replaces the policy."
  sed -i '' 's/^title: .*/title: "Approved A"/' "$A/$BN/$APPROVED/index.md"; sed -i '' 's/^title: .*/title: "Approved B"/' "$B/$BN/$APPROVED/index.md"
  mvcard "$A" "$IDEAS" "$M2" "$DONE"; restamp "$A" "$TA" "$BYA" "$M2"; card "$B" "$IDEAS" "$M2" "M2 base" "$TB" "$BYB" "M2 body TOKEN_B_M2."
  cm "$A" a1; cm "$B" b1; mclone
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "lossless merge: git should finish by itself"
  clean_status "lossless merge"; inhead LANE_A_TOP LANE_B_END APPR_A APPR_B TOKEN_B_M2 '"y"' '"z"'
  grep -q '^## Merged from the earlier edit' "$D/$APPROVED/index.md" || fail "overlapping lane edits: no merged-from heading"
  grep -q '^title: "Approved B"$' "$D/$APPROVED/index.md" && grep -q '^Earlier title: "Approved A"$' "$D/$APPROVED/index.md" || fail "lane titles: later wins, earlier inline"
  [ -f "$D/$DONE/$M2/index.md" ] && grep -q TOKEN_B_M2 "$D/$DONE/$M2/index.md" || fail "moved one side, edited other"
  validate_board "$M" "lossless merge"
  # a comment posted on a card the other side moved: git leaves it behind with no conflict; the pass re-homes it
  mvcard "$M" "$IDEAS" "$S1" "$DONE"; restamp "$M" "$TA2" "$BYA" "$S1"; cm "$M" m1
  comment "$B/$BN/$IDEAS/$S1" "$(uuid)" "$TB" "$BYB" "S1 comment TOKEN_B_S1."; cm "$B" b1c
  G "$M" fetch -q "$B" main; G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "comment vs move: git should finish"
  pass "comment vs move"; grep -q 'Re-homed into their moved cards: 1 file' <<<"$OUT" || { echo "$OUT"; fail "comment vs move: not re-homed"; }
  G "$M" commit -qm "Re-home"; clean_status "comment vs move"
  grep -q TOKEN_B_S1 "$D/$DONE/$S1"/comments/*/index.md && [ ! -e "$D/$IDEAS/$S1" ] || fail "comment vs move: comment not in the moved card"
  validate_board "$M" "comment vs move"
  # phase 2: the other side moved the card, both edited its body, ours earlier: git must stop, not finish
  card "$M" "$IDEAS" "$Y1" "Y1 base" "$TA" "$BYA" "Y1 body TOKEN_A_Y1."; cm "$M" m2
  G "$B" mv "$BN/$IDEAS/$Y1" "$BN/$APPROVED/$Y1"; card "$B" "$APPROVED" "$Y1" "Y1 base" "$TB" "$BYB" "Y1 body TOKEN_B_Y1."; cm "$B" b2
  G "$M" fetch -q "$B" main
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "a losing merge finished with the loser only outside the board"; fi
  [ -z "$(G "$M" status --porcelain -uall -- "$BN" | grep '^??' || true)" ] || fail "the driver wrote outside the file git gave it"
  pass "stopped merge"; G "$M" commit -q --no-edit; clean_status "stopped merge"
  inhead TOKEN_A_Y1 TOKEN_B_Y1; [ -f "$D/$APPROVED/$Y1/index.md" ] || fail "Y1 not in the later lane"
  [ "$(mcount "$D/$APPROVED/$Y1")" = 1 ] || fail "Y1: want 1 merge comment"
  validate_board "$M" "stopped merge"
  # (j) a tracked orphan comment, then the app moves its card without a commit: git and the disk disagree
  mkdir -p "$D/$IDEAS/$S1"; comment "$D/$IDEAS/$S1" "$(uuid)" "$TA" "$BYA" "ORPHAN_TOKEN"; cm "$M" orphan
  mv "$D/$DONE/$S1" "$D/$APPROVED/$S1"
  OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null 2>&1) || true
  grep -q 'Not re-homed: .*disagree' <<<"$OUT" || { echo "$OUT"; fail "(j): the card git and the disk disagree on was not skipped and reported"; }
  grep -rq ORPHAN_TOKEN "$D/$IDEAS/$S1" && [ -f "$D/$APPROVED/$S1/index.md" ] || fail "(j): the orphan or the moved card was touched"
  echo "$OUT"; exit 0 ;;
rebasemove)
  card "$A" "$IDEAS" "$Y1" "Y1 base" "$TA" "$BYA" "Y1 body TOKEN_A_Y1."; cm "$A" a1
  mvcard "$A" "$IDEAS" "$Y1" "$APPROVED"; restamp "$A" 2026-01-05T00:00:00Z "$BYA" "$Y1"; cm "$A" a2
  card "$B" "$IDEAS" "$Y1" "Y1 base" "$TB" "$BYB" "Y1 body TOKEN_B_Y1."; cm "$B" b1
  mclone; n=0
  G "$M" rebase -q FETCH_HEAD >/dev/null 2>&1 && fail "rebase: the losing pick should stop"
  while [ -d "$M/.git/rebase-merge" ] || [ -d "$M/.git/rebase-apply" ]; do
    n=$((n+1)); [ $n -le 4 ] || fail "rebase never finished"
    pass "rebase stop $n"
    grep -qF 'After the rebase finishes, run merge-board.sh once more and commit the re-home.' <<<"$OUT" || { echo "$OUT"; fail "rebase: the report doesn't say to run the pass again"; }
    GIT_EDITOR=true G "$M" rebase --continue >/dev/null 2>&1 || true
  done
  # control: pick 2 moved the card and git left pick 1's merge comment behind, so the board doesn't validate yet
  if python3 "$VAL/.schema/bin/lanework-validate.py" --schema "$VAL/.schema" "$D" 2>&1 | grep -q '^failures    0 '; then
    fail "rebase control: the board validates before the second run, so the second run proves nothing"; fi
  # the documented flow: run merge-board.sh once more, commit the re-home
  pass "after the rebase"; grep -q 'Re-homed into their moved cards: 1 file' <<<"$OUT" || { echo "$OUT"; fail "rebase: nothing re-homed"; }
  G "$M" commit -qm "Re-home merge comment"
  clean_status "rebase"; inhead TOKEN_A_Y1 TOKEN_B_Y1
  [ -f "$D/$APPROVED/$Y1/index.md" ] || fail "Y1 not in the later lane"
  [ ! -e "$D/$IDEAS/$Y1" ] || fail "an orphaned folder of Y1 is left in Ideas"
  [ "$(mcount "$D/$APPROVED/$Y1")" = 1 ] || fail "Y1: want 1 merge comment"
  validate_board "$M" "rebase with a later move"; echo "$OUT"; exit 0 ;;
dirty)
  # moved to different lanes on both sides, so git stops with or without the driver
  mvcard "$A" "$IDEAS" "$K1" "$ACTIVE"; card "$A" "$ACTIVE" "$K1" "K1 base" "$TA" "$BYA" "K1 body TOKEN_A_K1."; cm "$A" a1
  mvcard "$B" "$IDEAS" "$K1" "$APPROVED"; card "$B" "$APPROVED" "$K1" "K1 base" "$TB" "$BYB" "K1 body TOKEN_B_K1."; cm "$B" b1
  mclone; KF="$D/$ACTIVE/$K1/comments/$KC/index.md"
  comment "$D/$ACTIVE/$K1" "$KC" 2026-01-07T00:00:00Z '{name: m, kind: human}' $'Heading\n=======\n\nDIRTY_LOCAL_TOKEN uncommitted, under a setext heading.'
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "dirty: the merge should stop"; fi
  pass "dirty"; grep -rq DIRTY_LOCAL_TOKEN "$D" || fail "dirty: the uncommitted edit was erased"
  grep -q 'Uncommitted edits carried into the merge as ours' <<<"$OUT" || { echo "$OUT"; fail "dirty: the report doesn't name the local edit"; }
  G "$M" commit -q --no-edit; clean_status "dirty"
  grep -q DIRTY_LOCAL_TOKEN "$D/$APPROVED/$K1/comments/$KC/index.md" || fail "dirty: the local edit is not in the merged card"
  # again with no move: git leaves the dirty comment merged and alone, and stops on the body
  card "$M" "$APPROVED" "$K1" "K1 base" 2026-01-04T00:00:00Z "$BYA" "K1 body TOKEN_A2_K1."; cm "$M" m2
  card "$B" "$APPROVED" "$K1" "K1 base" 2026-01-05T00:00:00Z "$BYB" "K1 body TOKEN_B2_K1."; cm "$B" b2
  comment "$D/$APPROVED/$K1" "$KC" 2026-01-08T00:00:00Z '{name: m, kind: human}' "DIRTY_AGAIN_TOKEN uncommitted."
  G "$M" fetch -q "$B" main
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "dirty 2: the merge should stop on the body"; fi
  G "$M" diff --name-only --diff-filter=U | grep -q "$KC" && fail "dirty 2: expected git to leave the comment merged"
  pass "dirty 2"; grep -q 'Uncommitted edits carried' <<<"$OUT" || { echo "$OUT"; fail "dirty 2: not reported"; }
  G "$M" commit -q --no-edit; clean_status "dirty 2"; inhead DIRTY_AGAIN_TOKEN TOKEN_A2_K1 TOKEN_B2_K1
  inhead TOKEN_A_K1; validate_board "$M" "dirty"; echo "$OUT"; exit 0 ;;
appside)
  # Side B is real app writes (unstamped `modified`, keys in the app's order, a quoted human `created`), copied from this
  # board's git history; the base holds each item as it was just before the app wrote it, so git and the driver see the
  # same diffs the app made. Side A is a scripted edit to each of the same items.
  # AE sits after the retitled card's created (01:09:29Z) and before the app's unstamped modified (01:46:22Z), so only that modified decides the title;
  # AL sits after every app write here (the latest, the lane rewrite, 2026-12-06T01:39:36Z), so A's edits are the later side
  FX="$ROOT/tests/fixtures/app-writes"; AE=2026-10-10T01:30:00Z; AL=2026-12-06T02:00:00Z
  MOVED=28c22261-3d84-4e72-8620-8cc2eb3c7cc2; DISC=4ff216a4-e8d1-4d7a-b5f4-ae4c34773e03; CMT=2bbea8c7-8147-4bcc-aa8a-ce8dd41e9598
  SHAPING=$(lane "$O" Shaping); ISSUES=$(lane "$O" Issues)
  put() { mkdir -p "$(dirname "$2")"; cp "$FX/$1" "$2"; }
  put lane-rewrite.before.md "$O/$BN/$SHAPING/index.md"
  put card-move.before.md "$O/$BN/$ISSUES/$MOVED/index.md"
  put card-title-edit.before.md "$O/$BN/$ISSUES/$DISC/index.md"
  cm "$O" appbase; validate_board "$O" "appside base"; G "$A" pull -q; G "$B" pull -q
  # side B: what the app wrote
  put lane-rewrite.after.md "$B/$BN/$SHAPING/index.md"
  G "$B" mv "$BN/$ISSUES/$MOVED" "$BN/$SHAPING/$MOVED"; put card-move.after.md "$B/$BN/$SHAPING/$MOVED/index.md"
  G "$B" mv "$BN/$ISSUES/$DISC" "$BN/$APPROVED/$DISC"; put card-title-edit.after.md "$B/$BN/$APPROVED/$DISC/index.md"
  put comment-posted.md "$B/$BN/$IDEAS/$S1/comments/$CMT/index.md"
  cm "$B" "app writes"
  # side A: scripted edits to the same items
  BASEL=$(awk 'f{print} /^---$/{n++; if(n==2) f=1}' "$A/$BN/$SHAPING/index.md")
  lanebody "$A" "$SHAPING" "$AL" "$BYA" "$BASEL\n\nLANE_A_TOKEN."
  printf '\nBODY_A_MOVED.\n' >> "$(cardfile "$A" "$MOVED")"; restamp "$A" "$AL" "$BYA" "$MOVED"
  sed -i '' 's/^title: .*/title: "TITLE_A_DISC"/' "$(cardfile "$A" "$DISC")"; restamp "$A" "$AE" "$BYA" "$DISC"
  mvcard "$A" "$IDEAS" "$S1" "$DONE"; restamp "$A" "$AL" "$BYA" "$S1"
  cm "$A" "scripted edits"
  validate_board "$A" "side A"; validate_board "$B" "side B"
  mclone
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || true
  pass "appside"
  [ -z "$(G "$M" diff --name-only --diff-filter=U)" ] || fail "appside: unmerged paths left"
  [ -f "$M/.git/MERGE_HEAD" ] || fail "appside: the merge should have stopped for the pass"; G "$M" commit -q --no-edit
  clean_status "appside"
  if grep -rIl '<<<<<<<\|>>>>>>>' "$D" >/dev/null; then fail "appside: a conflict marker survived"; fi
  validate_board "$M" "appside merged"
  one() { [ -f "$D/$1/$2/index.md" ] && [ "$(find "$D" -type d -name "$2" -not -path '*/.trash/*' | wc -l | tr -d ' ')" = 1 ] || fail "appside: $3 is not in one place, $1 ($(cd "$D" && ls -d */"$2" 2>/dev/null))"; }
  # the lane the app rewrote: its new layout keys, its removal of `collapsed` and A's body line all survive
  grep -q '^presentation: list$' "$D/$SHAPING/index.md" && grep -q '^stack: {break: true, weight: 9}$' "$D/$SHAPING/index.md" && ! grep -q '^collapsed:' "$D/$SHAPING/index.md" \
    && grep -q LANE_A_TOKEN "$D/$SHAPING/index.md" && grep -q '^The agent work lane\.' "$D/$SHAPING/index.md" || fail "appside lane: B's layout (collapsed removed) and A's body must both survive"
  # the card the app moved while A edited its body: at the new path, A's body, B's order
  one "$SHAPING" "$MOVED" "moved by the app, edited by A"
  grep -q BODY_A_MOVED "$D/$SHAPING/$MOVED/index.md" && grep -q '^order: 5120$' "$D/$SHAPING/$MOVED/index.md" || fail "appside move: A's body and B's order must both survive"
  # the card the app retitled while A retitled it earlier: B's title kept, A's in the merge comment
  one "$APPROVED" "$DISC" "retitled by the app"
  grep -q '^title: "Discovery and founding scripts: escape titles, and stamp a real model"$' "$D/$APPROVED/$DISC/index.md" || fail "appside title: the later (app) title must win"
  grep -rqF 'TITLE_A_DISC' "$D/$APPROVED/$DISC" || fail "appside title: A's title was lost"
  grep -rqF 'Title: kept "Discovery and founding scripts: escape titles, and stamp a real model"' "$D/$APPROVED/$DISC/comments" || fail "appside title: the merge comment doesn't name the kept title"
  # the comment the app posted on a card A moved: re-homed byte for byte
  one "$DONE" "$S1" "moved by A"; [ ! -e "$D/$IDEAS/$S1" ] || fail "appside comment: an orphan folder is left in Ideas"
  cmp -s "$FX/comment-posted.md" "$D/$DONE/$S1/comments/$CMT/index.md" || fail "appside comment: the app's comment is not in the moved card, byte for byte"
  echo "$OUT"; exit 0 ;;
delete)
  # whole cards (body, comment, attachment, relation) in base; one side runs `git rm -r` on each, the other edits it
  # X1: rm ours, body theirs; X2: the mirror; X3: rm ours, theirs edits the body, removes one comment, adds one;
  # X4: rm ours, comment-only edit theirs; X5: the mirror; X6: rm ours, theirs untouched (control);
  # X7: both edit the body, ours removes a comment theirs left alone (3-way inside a kept card);
  # X8: rm ours, a bare `git mv` to Done theirs (no restamp); X9: the mirror; X10: rm ours, a bare `git mv` into .trash/ theirs
  for n in X1 X2 X3 X4 X5 X6 X7 X8 X9 X10; do eval "$n=$(uuid)"; full "$O" "${!n}" "$n"; done
  cm "$O" delbase; validate_board "$O" "delete base"; G "$A" pull -q; G "$B" pull -q
  c1() { (cd "$1/$BN/$IDEAS/$2/comments" && ls | head -1); }
  for n in X1 X3 X4 X6 X8 X10; do G "$A" rm -rq "$BN/$IDEAS/${!n}"; done
  for n in X2 X5 X9; do G "$B" rm -rq "$BN/$IDEAS/${!n}"; done
  mvcard "$B" "$IDEAS" "$X8" "$DONE"; mvcard "$A" "$IDEAS" "$X9" "$DONE"; mkdir -p "$B/$BN/.trash"; G "$B" mv "$BN/$IDEAS/$X10" "$BN/.trash/$X10"
  card "$B" "$IDEAS" "$X1" "X1 base" "$TB" "$BYB" "X1 body TOKEN_B_X1."
  card "$A" "$IDEAS" "$X2" "X2 base" "$TA" "$BYA" "X2 body TOKEN_A_X2."
  card "$B" "$IDEAS" "$X3" "X3 base" "$TB" "$BYB" "X3 body TOKEN_B_X3."
  X3GONE=$(c1 "$B" "$X3"); G "$B" rm -rq "$BN/$IDEAS/$X3/comments/$X3GONE"; X3NEW=$(uuid); comment "$B/$BN/$IDEAS/$X3" "$X3NEW" "$TB" "$BYB" "X3 added TOKEN_B_X3C."
  X4C=$(c1 "$B" "$X4"); comment "$B/$BN/$IDEAS/$X4" "$X4C" "$TB" "$BYB" "X4 comment TOKEN_B_X4."
  X5C=$(c1 "$A" "$X5"); comment "$A/$BN/$IDEAS/$X5" "$X5C" "$TA" "$BYA" "X5 comment TOKEN_A_X5."
  card "$A" "$IDEAS" "$X7" "X7 base" "$TA" "$BYA" "X7 body TOKEN_A_X7."; X7GONE=$(c1 "$A" "$X7"); G "$A" rm -rq "$BN/$IDEAS/$X7/comments/$X7GONE"
  card "$B" "$IDEAS" "$X7" "X7 base" "$TB" "$BYB" "X7 body TOKEN_B_X7."
  cm "$A" a1; cm "$B" b1; mclone
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "delete: the merge should stop on modify/delete"; fi
  pass "delete"; G "$M" commit -q --no-edit; clean_status "delete"
  if grep -q 'Not re-homed' <<<"$OUT"; then echo "$OUT"; fail "delete: a card was left for re-homing"; fi
  # every base file of a kept card is back byte for byte, unless the survivor changed or removed it
  same() { # <id> <path within the card>...: identical to base
    local id="$1" f; shift
    for f in "$@"; do cmp -s "$O/$BN/$IDEAS/$id/$f" "$D/$IDEAS/$id/$f" || fail "delete: ${id:0:8}/$f is not the base file, byte for byte"; done
  }
  basefiles() { (cd "$O/$BN/$IDEAS/$1" && find . -type f ! -path ./index.md | sed 's#^\./##' | sort); }
  for n in X1 X2 X4 X5; do
    id=${!n}; [ -f "$D/$IDEAS/$id/index.md" ] || fail "delete: $n has no index.md"
    grep -rqF 'The other side deleted this card for good' "$D/$IDEAS/$id/comments" || fail "delete: $n's merge comment doesn't name the delete"
    for f in $(basefiles "$id"); do case "$n:$f" in "X4:comments/$X4C/"*|"X5:comments/$X5C/"*) ;; *) same "$id" "$f" ;; esac; done
  done
  grep -q TOKEN_B_X1 "$D/$IDEAS/$X1/index.md" && grep -q TOKEN_A_X2 "$D/$IDEAS/$X2/index.md" || fail "delete: the body edit was not kept"
  same "$X4" index.md; same "$X5" index.md
  grep -rq TOKEN_B_X4 "$D/$IDEAS/$X4/comments" && grep -rq TOKEN_A_X5 "$D/$IDEAS/$X5/comments" || fail "delete: the comment-only edit was not kept"
  # the survivor's own removal holds and its addition stays
  [ ! -e "$D/$IDEAS/$X3/comments/$X3GONE" ] || fail "delete: X3's comment the survivor removed came back"
  grep -q TOKEN_B_X3C "$D/$IDEAS/$X3/comments/$X3NEW/index.md" || fail "delete: X3's added comment is gone"
  for f in $(basefiles "$X3"); do case "$f" in "comments/$X3GONE"/*) ;; *) same "$X3" "$f" ;; esac; done
  # control: deleted against no change stays gone; a comment removed inside a card both kept stays removed
  [ ! -e "$D/$IDEAS/$X6" ] || fail "delete control: X6 came back"
  [ ! -e "$D/$IDEAS/$X7/comments/$X7GONE" ] || fail "delete: X7's removed comment came back (3-way inside a kept card)"
  # a bare move beats the delete: the whole card where the mover put it, .trash/ included
  for n in X8 X9 X10; do
    id=${!n}; d="$D/$DONE/$id"; [ "$n" = X10 ] && d="$D/.trash/$id"
    whole "$d" "$id" "delete: $n moved bare"; [ ! -e "$D/$IDEAS/$id" ] || fail "delete: $n left a folder in Ideas"
    grep -rqF 'The other side deleted this card for good; the moved card is kept.' "$d/comments" || fail "delete: $n's merge comment doesn't say the moved card is kept"
  done
  validate_board "$M" "delete"; echo "$OUT"; exit 0 ;;
deleteadd)
  # a whole card deleted on one side, a comment, attachment or relation only added on the other: git finishes (or stops
  # elsewhere) with the new file in a folder with no index.md; the pass restores the whole card around it
  # E1: rm ours, comment theirs; E2: the mirror; E3: rm ours, attachment theirs; E4: rm ours, relation theirs; E5: as E1, git stopping on Y1;
  # E6, in Approved: ours removes the whole lane, theirs comments on the card: restored whole into the trash, no ghost lane
  for n in E1 E2 E3 E4 E5 E6; do eval "$n=$(uuid)"; full "$O" "${!n}" "$n"; done; mv "$O/$BN/$IDEAS/$E6" "$O/$BN/$APPROVED/$E6"
  cm "$O" delbase; validate_board "$O" "deleteadd base"; G "$A" pull -q; G "$B" pull -q
  for n in E1 E3 E4; do G "$A" rm -rq "$BN/$IDEAS/${!n}"; done; G "$B" rm -rq "$BN/$IDEAS/$E2"
  EC1=$(uuid); comment "$B/$BN/$IDEAS/$E1" "$EC1" "$TB" "$BYB" "E1 added TOKEN_B_E1."
  EC2=$(uuid); comment "$A/$BN/$IDEAS/$E2" "$EC2" "$TA" "$BYA" "E2 added TOKEN_A_E2."
  EA3=$(uuid); mkdir -p "$B/$BN/$IDEAS/$E3/attachments/$EA3"; printf 'E3-new-bytes' > "$B/$BN/$IDEAS/$E3/attachments/$EA3/blob.png"
  printf -- '---\nschema: 1\nkind: attachment\ntitle: "new"\nextension: png\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n' "$TB" "$BYB" "$TB" "$BYB" > "$B/$BN/$IDEAS/$E3/attachments/$EA3/index.md"
  ER4=$(uuid); relation "$B/$BN/$IDEAS/$E4" "$ER4" "$TB" "$BYB" "E4 added TOKEN_B_E4."
  G "$A" rm -rq "$BN/$APPROVED"; EC6=$(uuid); comment "$B/$BN/$APPROVED/$E6" "$EC6" "$TB" "$BYB" "E6 added TOKEN_B_E6."
  cm "$A" a1; cm "$B" b1
  ADDED="$E1:comments/$EC1/index.md $E2:comments/$EC2/index.md $E3:attachments/$EA3/blob.png $E4:relations/$ER4/index.md"
  restored() { # <card id:added path>...: the report, then each card whole in Ideas with its addition ($PH names the phase), HEAD as it was ($H0)
    local x id
    [ "$(G "$M" rev-parse HEAD)" = "$H0" ] || fail "$PH: the pass moved HEAD"
    grep -q 'Restored whole against a delete: ' <<<"$OUT" || { echo "$OUT"; fail "$PH: no Restored whole sentence"; }
    if grep -q 'Not re-homed' <<<"$OUT"; then echo "$OUT"; fail "$PH: a Not re-homed line"; fi
    for x in "$@"; do
      id=${x%%:*}; whole "$D/$IDEAS/$id" "$id" "$PH ${id:0:8}"; [ -f "$D/$IDEAS/$id/${x#*:}" ] || fail "$PH: ${id:0:8}'s added ${x#*:} is gone"
      grep -rqF 'One side deleted this card for good; the other added a comment, attachment or relation to it, so the whole card is kept.' "$D/$IDEAS/$id/comments" || fail "$PH: ${id:0:8}'s merge comment doesn't name the delete"
    done
  }
  trashed() { # E6: whole in .trash/, restamped by the pass, its added comment with it, no folder left in the deleted lane, the report says why
    whole "$D/.trash/$E6" "$E6" "$PH E6" restamped; [ -f "$D/.trash/$E6/comments/$EC6/index.md" ] || fail "$PH: E6's added comment is not in the trash"
    grep -rqF 'Its lane was deleted, so the card is in the trash.' "$D/.trash/$E6/comments" || fail "$PH: E6's merge comment doesn't say its lane was deleted, with no other side (no operation in progress)"
    [ ! -e "$D/$APPROVED" ] || fail "$PH: a ghost lane folder is left: $(cd "$D/$APPROVED" && find . -type f)"
    grep -qF '"E6 base" (6 files, to the trash: its lane was deleted)' <<<"$OUT" || { echo "$OUT"; fail "$PH: the report doesn't say E6 went to the trash"; }
  }
  # phase 1: a merge git finishes alone
  mclone; PH=merge
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "merge: git should finish by itself"
  H0=$(G "$M" rev-parse HEAD); pass "$PH"; restored $ADDED; trashed; G "$M" commit -qm "Restore"; clean_status "$PH"; validate_board "$M" "$PH"
  # phase 2: the same in a rebase of side A onto side B
  RM=$M; M="$W/R"; D="$M/$BN"; git clone -q "$A" "$M"; G "$M" config user.email r@t; G "$M" config user.name r
  python3 "$MRG" install "$M" >/dev/null; G "$M" fetch -q "$B" main; PH=rebase
  G "$M" rebase -q FETCH_HEAD >/dev/null 2>&1 || fail "rebase: git should finish by itself"
  H0=$(G "$M" rev-parse HEAD); pass "$PH"; restored $ADDED; trashed; G "$M" commit -qm "Restore"; clean_status "$PH"; validate_board "$M" "$PH"
  # phase 3: git stops on Y1's body; one run resolves Y1 and restores E5
  M=$RM; D="$M/$BN"; PH=stopped
  G "$M" rm -rq "$BN/$IDEAS/$E5"; card "$M" "$IDEAS" "$Y1" "Y1 base" "$TA" "$BYA" "Y1 body TOKEN_A_Y1."; cm "$M" m2
  EC5=$(uuid); comment "$B/$BN/$IDEAS/$E5" "$EC5" "$TB" "$BYB" "E5 added TOKEN_B_E5."; card "$B" "$IDEAS" "$Y1" "Y1 base" "$TB" "$BYB" "Y1 body TOKEN_B_Y1."; cm "$B" b2
  G "$M" fetch -q "$B" main
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "stopped: the merge should stop on Y1"; fi
  H0=$(G "$M" rev-parse HEAD); pass "$PH"; [ -z "$(G "$M" diff --name-only --diff-filter=U)" ] || fail "stopped: unmerged paths left"
  restored "$E5:comments/$EC5/index.md"; grep -q TOKEN_B_Y1 "$D/$IDEAS/$Y1/index.md" || fail "stopped: Y1 not resolved"
  G "$M" commit -q --no-edit; clean_status "$PH"; validate_board "$M" "$PH"; echo "$OUT"
  # a board whose name holds glob characters, restored from history (the parent of the commit that deleted K1's index.md)
  QB="Lanework/Q[1]*.lanework"; G "$M" mv "$BN" "$QB"; G "$M" commit -qm "rename board"
  G "$M" rm -q "$QB/$IDEAS/$K1/index.md"; G "$M" commit -qm "delete K1's index.md"; H0=$(G "$M" rev-parse HEAD)
  OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null) || { echo "$OUT"; fail "glob board: merge-board.sh exited non-zero"; }
  grep -qF 'Restored whole against a delete: "K1 base"' <<<"$OUT" || { echo "$OUT"; fail "glob board: K1 not restored from history"; }
  cmp -s "$O/$BN/$IDEAS/$K1/index.md" "$M/$QB/$IDEAS/$K1/index.md" || fail "glob board: K1's index.md is not the base file"
  [ "$(G "$M" rev-parse HEAD)" = "$H0" ] || fail "glob board: the pass moved HEAD"
  G "$M" commit -qm "Restore K1"; G "$M" mv "$QB" "$BN"; G "$M" commit -qm "rename back"; clean_status "glob board"
  # what the pass can't restore is named with its reason: no tree ever held the card's index.md; its files in two folders
  EN=$(uuid); comment "$D/$IDEAS/$EN" "$(uuid)" "$TA" "$BYA" "No card."; ET=$(uuid)
  comment "$D/$IDEAS/$ET" "$(uuid)" "$TA" "$BYA" "Two one."; comment "$D/$DONE/$ET" "$(uuid)" "$TA" "$BYA" "Two two."; cm "$M" orphans
  OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null 2>&1) || true
  grep -qF "Not restored against a delete: " <<<"$OUT" && grep -qF "${EN:0:8} (no index.md for this card in any tree to restore it from)" <<<"$OUT" \
    && grep -qF "${ET:0:8} (no index.md anywhere, and its files sit in 2 folders)" <<<"$OUT" || { echo "$OUT"; fail "unrestorable folders not named with their reason"; }
  if grep -q 'commit the move first' <<<"$OUT"; then echo "$OUT"; fail "unrestorable folders blamed on a move"; fi
  [ -z "$(G "$M" status --porcelain -uall -- "$BN")" ] || fail "unrestorable folders: the pass wrote something"
  exit 0 ;;
stamps)
  # stamp_at() reads every form the schema's timestamp pattern allows, zone-less as UTC
  python3 -B - "$MRG" <<'PY' || fail "stamp_at: a schema timestamp misread"
import importlib.util, sys, datetime
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('lm', sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
U = datetime.timezone.utc
def at(s):
    return m.stamp_at(m.Doc('---\nmodified: {at: %s, by: {name: x, kind: human}}\n---\n' % s))
want = {'2026-01-03': datetime.datetime(2026, 1, 3, tzinfo=U), '2026-01-03T00:00:00': datetime.datetime(2026, 1, 3, tzinfo=U),
        '2026-01-03 00:00:00Z': datetime.datetime(2026, 1, 3, tzinfo=U), '2026-01-03t00:00:00Z': datetime.datetime(2026, 1, 3, tzinfo=U),
        '2026-1-3T0:00:00Z': datetime.datetime(2026, 1, 3, tzinfo=U), '2026-01-03T02:00:00+02': datetime.datetime(2026, 1, 3, tzinfo=U),
        '2026-01-03T02:30:00.5+02:30': datetime.datetime(2026, 1, 3, 0, 0, 0, 500000, tzinfo=U), '"2026-01-03 00:00:00 Z"': datetime.datetime(2026, 1, 3, tzinfo=U)}
bad = ['%s -> %r, want %s' % (k, at(k), v) for k, v in want.items() if at(k) != v]
for k in want:
    m.later(m.Doc('---\nmodified: {at: 2026-01-02T00:00:00Z, by: x}\n---\n'), m.Doc('---\nmodified: {at: %s, by: x}\n---\n' % k))
bad and print('\n'.join(bad)); sys.exit(1 if bad else 0)
PY
  # ours zoned, theirs zone-less and later: the pass finishes and theirs wins
  card "$A" "$IDEAS" "$T1" "T1 base" "$TA" "$BYA" "T1 body TOKEN_A_T1."; cm "$A" a1
  card "$B" "$IDEAS" "$T1" "T1 base" 2026-01-03T00:00:00 "$BYB" "T1 body TOKEN_B_T1."; cm "$B" b1
  mclone
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "stamps: the merge should stop on the body"; fi
  pass "stamps"; G "$M" commit -q --no-edit; clean_status "stamps"
  grep -q TOKEN_B_T1 "$D/$IDEAS/$T1/index.md" || fail "stamps: the later zone-less side did not win"
  grep -rq TOKEN_A_T1 "$D/$IDEAS/$T1/comments" || fail "stamps: the earlier body is not in the merge comment"
  validate_board "$M" "stamps"; echo "$OUT"; exit 0 ;;
interrupt)
  # both edit K1's body; M holds an uncommitted edit of K1's comment; the pass is interrupted at its first write
  card "$A" "$IDEAS" "$K1" "K1 base" "$TA" "$BYA" "K1 body TOKEN_A_K1."; cm "$A" a1
  card "$B" "$IDEAS" "$K1" "K1 base" "$TB" "$BYB" "K1 body TOKEN_B_K1."; cm "$B" b1
  mclone; KF="$D/$IDEAS/$K1/comments/$KC/index.md"
  comment "$D/$IDEAS/$K1" "$KC" 2026-01-07T00:00:00Z '{name: m, kind: human}' "INTERRUPT_LOCAL_TOKEN uncommitted."
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "interrupt: the merge should stop on the body"; fi
  python3 -B - "$MRG" "$M" <<'PY' || fail "interrupt: the harness did not reach the interruption"
import importlib.util, sys
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('lm', sys.argv[1]); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
def stop(*a):
    raise KeyboardInterrupt
m.write_atomic = stop
try:
    m.cmd_resolve([sys.argv[2], '--model', 'test'])
except KeyboardInterrupt:
    sys.exit(0)
sys.exit(1)
PY
  [ -z "$(find "$SK" "$M" -name __pycache__ 2>/dev/null)" ] || fail "interrupt: the harness wrote __pycache__"
  grep -q INTERRUPT_LOCAL_TOKEN "$KF" 2>/dev/null || { G "$M" status --porcelain; fail "interrupt: the uncommitted edit is gone from disk after the interruption"; }
  pass "interrupt rerun"; grep -q 'Uncommitted edits carried' <<<"$OUT" || { echo "$OUT"; fail "interrupt: the rerun doesn't carry the edit"; }
  G "$M" commit -q --no-edit; clean_status "interrupt"; inhead INTERRUPT_LOCAL_TOKEN TOKEN_A_K1 TOKEN_B_K1
  validate_board "$M" "interrupt"; echo "$OUT"; exit 0 ;;
reactions)
  # a reaction never restamps `modified`, so "later wins" cannot choose: the driver merges `reactions` 3-way, keyed by emoji and `by`
  # rcomment <repo> <card> <comment> <reactions lines>: one comment, stamps fixed at T0 on every side
  rcomment() { local d="$1/$BN/$IDEAS/$2/comments/$3"; mkdir -p "$d"
    printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n%s---\nReact to me.\n' "$T0" "$BY0" "$T0" "$BY0" "$4" > "$d/index.md"; }
  RC1=$(uuid); RC2=$(uuid); RC3=$(uuid); OWN='{emoji: "👍", at: 2026-01-01T00:00:00Z}'
  ALI='{emoji: "🎉", at: 2026-01-01T00:00:00Z, by: {name: alice, kind: human}}'; BOB='{emoji: "👀", at: 2026-01-03T00:00:00Z, by: {name: bob, kind: human}}'
  # base: case 1 holds the owner's thumbs-up (flow form); case 2 the owner's and alice's (block form). B takes A's base commit.
  rcomment "$A" "$K1" "$RC1" "reactions: [$OWN]"$'\n'; rcomment "$A" "$T1" "$RC2" $'reactions:\n'"  - $OWN"$'\n'"  - $ALI"$'\n'
  # case 3: two identical entries with no emoji (a hand edit), kept untouched by the guide, so neither collapses into the other
  NOE='{at: 2026-01-02T00:00:00Z, by: {name: carol, kind: human}}'
  rcomment "$A" "$K1" "$RC3" $'reactions:\n'"  - $NOE"$'\n'"  - $NOE"$'\n'
  cm "$A" rbase; G "$B" pull -q --ff-only "$A" main
  # case 1, both add: alice reacts on A, bob on B. Case 2, one removes while the other adds: the owner takes the thumbs-up back on A, bob reacts on B
  rcomment "$A" "$K1" "$RC1" "reactions: [$OWN, $ALI]"$'\n'; rcomment "$B" "$K1" "$RC1" "reactions: [$OWN, $BOB]"$'\n'
  rcomment "$A" "$T1" "$RC2" $'reactions:\n'"  - $ALI"$'\n'; rcomment "$B" "$T1" "$RC2" $'reactions:\n'"  - $OWN"$'\n'"  - $ALI"$'\n'"  - $BOB"$'\n'
  rcomment "$A" "$K1" "$RC3" $'reactions:\n'"  - $NOE"$'\n'"  - $NOE"$'\n'"  - $ALI"$'\n'; rcomment "$B" "$K1" "$RC3" $'reactions:\n'"  - $NOE"$'\n'"  - $NOE"$'\n'"  - $BOB"$'\n'
  cm "$A" a1; cm "$B" b1; mclone
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "reactions: nothing is lost, so git should finish by itself"
  clean_status "reactions"
  F1="$D/$IDEAS/$K1/comments/$RC1/index.md"; F2="$D/$IDEAS/$T1/comments/$RC2/index.md"
  for e in 👍 🎉 👀; do grep -qF "\"$e\"" "$F1" || { cat "$F1"; fail "reactions, both add: $e lost"; }; done
  for e in 🎉 👀; do grep -qF "\"$e\"" "$F2" || { cat "$F2"; fail "reactions, one removes while the other adds: $e lost"; }; done
  if grep -qF '"👍"' "$F2"; then cat "$F2"; fail "reactions, one removes while the other adds: the removed thumbs-up came back"; fi
  F3="$D/$IDEAS/$K1/comments/$RC3/index.md"; NC=$(grep -o 'carol' "$F3" | grep -c . || true)
  [ "$NC" = 2 ] || { cat "$F3"; fail "reactions, both add beside two identical no-emoji entries: $NC of them kept (want 2)"; }
  for e in 🎉 👀; do grep -qF "\"$e\"" "$F3" || { cat "$F3"; fail "reactions, both add beside two no-emoji entries: $e lost"; }; done
  [ "$(mcount "$D/$IDEAS/$K1")" = 0 ] && [ "$(mcount "$D/$IDEAS/$T1")" = 0 ] || fail "reactions: a merge comment for a merge that lost nothing"
  validate_board "$M" "reactions"; echo "both add:"; grep '^reactions' -A3 "$F1" | sed -n '/^---$/q;p'; echo "one removes, one adds:"; grep '^reactions' -A3 "$F2" | sed -n '/^---$/q;p'
  echo "both add beside two no-emoji entries:"; grep '^reactions' -A4 "$F3" | sed -n '/^---$/q;p'; exit 0 ;;
lanegone)
  # one side removes a whole lane (`git rm -r`), the other changes a card in it: git keeps the lane's index.md deleted
  # G1, in Approved: ours removes the lane, theirs edits the body; G2, in Active: ours edits the body, theirs removes the lane;
  # G3, in Ideas: ours moves it into Done and edits it (later), theirs removes Done (empty at the base) and edits it in Ideas
  G1=$(uuid); G2=$(uuid); G3=$(uuid); full "$O" "$G1" G1; full "$O" "$G2" G2
  mv "$O/$BN/$IDEAS/$G1" "$O/$BN/$APPROVED/$G1"; mv "$O/$BN/$IDEAS/$G2" "$O/$BN/$ACTIVE/$G2"
  card "$O" "$IDEAS" "$G3" "G3 base" "$T0" "$BY0" "G3 base body."
  cm "$O" gbase; validate_board "$O" "lanegone base"; G "$A" pull -q; G "$B" pull -q
  G "$A" rm -rq "$BN/$APPROVED"; card "$B" "$APPROVED" "$G1" "G1 base" "$TB" "$BYB" "G1 body TOKEN_B_G1."
  card "$A" "$ACTIVE" "$G2" "G2 base" "$TA" "$BYA" "G2 body TOKEN_A_G2."; G "$B" rm -rq "$BN/$ACTIVE"
  mvcard "$A" "$IDEAS" "$G3" "$DONE"; card "$A" "$DONE" "$G3" "G3 base" "$TA2" "$BYA" "G3 body TOKEN_A_G3."
  G "$B" rm -rq "$BN/$DONE"; card "$B" "$IDEAS" "$G3" "G3 base" "$TB" "$BYB" "G3 body TOKEN_B_G3."
  cm "$A" a1; cm "$B" b1
  gone() { # $PH: G1 and G2 whole in .trash/, restamped, saying why; G3 in Ideas; no folder left for a removed lane; the report names no uuid
    local n id d f l
    for n in G1 G2; do
      id=${!n}; d="$D/.trash/$id"
      [ -f "$d/index.md" ] || fail "$PH: $n is not in .trash/ ($(cd "$D" && find . -type d -name "$id"))"
      for f in $(allbase "$id"); do [ "$f" = index.md ] || cmp -s "$(bdir "$id")/$f" "$d/$f" || fail "$PH: $n/$f is not the base file, byte for byte"; done
      grep -qE "TOKEN_[AB]_$n" "$d/index.md" || fail "$PH: $n's edit is not in the trashed card"
      restamped "$d/index.md" "$PH $n"
      [ "$(mcount "$d")" = 1 ] || fail "$PH: $n: want 1 merge comment, got $(mcount "$d")"
      grep -rqF 'Its lane was deleted on the other side, so the card is in the trash.' "$d/comments" || fail "$PH: $n's merge comment doesn't say its lane was deleted"
      grep -qF "\"$n base\" to the trash: its lane was deleted" <<<"$OUT" || { echo "$OUT"; fail "$PH: the report doesn't say $n went to the trash"; }
    done
    [ -f "$D/$IDEAS/$G3/index.md" ] && grep -q TOKEN_A_G3 "$D/$IDEAS/$G3/index.md" && grep -rq TOKEN_B_G3 "$D/$IDEAS/$G3/comments" \
      || fail "$PH: G3 is not in Ideas with the later body kept and the earlier in its merge comment ($(cd "$D" && find . -type d -name "$G3"))"
    if grep -qF 'session: "merge"' "$D/$IDEAS/$G3/index.md"; then fail "$PH: G3 was restamped, but it never went to the trash"; fi
    for l in APPROVED ACTIVE DONE; do [ ! -e "$D/${!l}" ] || fail "$PH: a folder is left for the removed lane $l: $(cd "$D/${!l}" && find . -type f)"; done
    for l in "$APPROVED" "$ACTIVE" "$DONE"; do if grep -qF "${l:0:8}" <<<"$OUT"; then echo "$OUT"; fail "$PH: the report names a lane by its uuid"; fi; done
    python3 "$VAL/.schema/bin/lanework-validate.py" --schema "$VAL/.schema" "$D" | grep -q 'index-less identity folders 0,' || fail "$PH: an index-less identity folder is left"
  }
  # phase 1: a merge
  mclone; PH=merge
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "merge: git should stop on modify/delete"; fi
  pass "$PH"; gone; G "$M" commit -q --no-edit; clean_status "$PH"; validate_board "$M" "$PH"; echo "$OUT"
  # phase 2: the same as a rebase of side A onto side B, so ours and theirs swap
  M="$W/R"; D="$M/$BN"; git clone -q "$A" "$M"; G "$M" config user.email r@t; G "$M" config user.name r
  python3 "$MRG" install "$M" >/dev/null; G "$M" fetch -q "$B" main; PH=rebase
  if G "$M" rebase -q FETCH_HEAD >/dev/null 2>&1; then fail "rebase: git should stop on modify/delete"; fi
  pass "$PH"; gone; GIT_EDITOR=true G "$M" rebase --continue >/dev/null 2>&1 || fail "rebase --continue"
  clean_status "$PH"; validate_board "$M" "$PH"; echo "$OUT"; exit 0 ;;
laneadd)
  # git finishing on its own with a card left in a lane the other side deleted. Side A: moves C4 out of Approved into Ideas,
  # removes Approved (`git rm -r`, G1 with it), edits XE in Ideas, moves Active into .trash/. Side B, one commit: removes Done,
  # adds N to Approved, moves XM (bare), XE (bare) and XB (and edits it) from Ideas into Approved, comments on C4 in Approved,
  # adds NT to Active, comments NC on N. XM carries a base comment XQ. Branches a2/b2 add conflicts elsewhere: K edited on both,
  # G1 edited on B.
  for n in N NT XM XE XB C4 C4C K G1 NC NC2 XQ XR; do eval "$n=$(uuid)"; done
  for n in XM XE XB K; do card "$O" "$IDEAS" "${!n}" "$n base" "$T0" "$BY0" "$n base body."; done
  comment "$O/$BN/$IDEAS/$XM" "$XQ" "$T0" "$BY0" "XM base comment."; comment "$O/$BN/$IDEAS/$XE" "$XR" "$T0" "$BY0" "XE base comment."
  for n in C4 G1; do card "$O" "$APPROVED" "${!n}" "$n base" "$T0" "$BY0" "$n base body."; done
  cm "$O" labase; validate_board "$O" "laneadd base"; G "$A" pull -q; G "$B" pull -q
  mvcard "$A" "$APPROVED" "$C4" "$IDEAS"; G "$A" rm -rq "$BN/$APPROVED"; card "$A" "$IDEAS" "$XE" "XE base" "$TA" "$BYA" "XE body TOKEN_A_XE."
  mkdir -p "$A/$BN/.trash"; G "$A" mv "$BN/$ACTIVE" "$BN/.trash/$ACTIVE"; cm "$A" a1
  G "$B" rm -rq "$BN/$DONE"; card "$B" "$APPROVED" "$N" "N new" "$TB" "$BYB" "N body TOKEN_B_N."
  for n in XM XE XB; do mvcard "$B" "$IDEAS" "${!n}" "$APPROVED"; done; card "$B" "$APPROVED" "$XB" "XB base" "$TB" "$BYB" "XB body TOKEN_B_XB."
  comment "$B/$BN/$APPROVED/$C4" "$C4C" "$TB" "$BYB" "C4 comment TOKEN_B_C4."; card "$B" "$ACTIVE" "$NT" "NT new" "$TB" "$BYB" "NT body."
  comment "$B/$BN/$APPROVED/$N" "$NC" "$TB" "$BYB" "N comment TOKEN_B_NC."; comment "$B/$BN/$APPROVED/$N" "$NC2" "$TB" "$BYB" "N comment two."; cm "$B" b1
  G "$A" checkout -qb a2; card "$A" "$IDEAS" "$K" "K base" "$TA" "$BYA" "K body TOKEN_A_K."; cm "$A" a2; G "$A" checkout -q main
  G "$B" checkout -qb b2; card "$B" "$IDEAS" "$K" "K base" "$TB" "$BYB" "K body TOKEN_B_K."
  card "$B" "$APPROVED" "$G1" "G1 base" "$TB" "$BYB" "G1 body TOKEN_B_G1."; cm "$B" b2; G "$B" checkout -q main
  fresh() { # <clone from> <branch> <fetch from> <branch>
    M="$W/$PH"; D="$M/$BN"; git clone -q -b "$2" "$1" "$M"; G "$M" config user.email m@t; G "$M" config user.name m
    python3 "$MRG" install "$M" >/dev/null; G "$M" fetch -q "$3" "$4"
  }
  person() { mkdir -p "$D/.trash/$1"; printf 'PERSONS-OWN\n' > "$D/.trash/$1/index.md"; }  # a hand-made file where the pass writes
  kept() { # <card id> <title>: the person's file renamed beside the card, and named
    grep -qx PERSONS-OWN "$D/.trash/$1/index.local.md" 2>/dev/null || fail "$PH: the hand-made index.md at .trash/${1:0:8} was not kept as index.local.md"
    grep -q "^title: \"$2\"$" "$D/.trash/$1/index.md" || fail "$PH: .trash/${1:0:8}/index.md is not the card"
    grep -qF "index.local.md" <<<"$OUT" || { echo "$OUT"; fail "$PH: the report doesn't name index.local.md"; }
    rm "$D/.trash/$1/index.local.md"
  }
  snap() { { (cd "$D" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do shasum "$f"; done); G "$M" ls-files -s; } | shasum; }
  passrc() { RC=0; OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null) || RC=$?; }  # placed() checks the exit after the cards
  placed() { # $PH: where each card landed, the report, and a second run that changes nothing; $1 = index-less folders the validator wants
    local n id
    [ -f "$D/.trash/$N/index.md" ] || fail "$PH: N is not in .trash/ ($(cd "$D" && find . -type d -name "$N"))"
    grep -q TOKEN_B_N "$D/.trash/$N/index.md" || fail "$PH: N's body is not in the trashed card"; restamped "$D/.trash/$N/index.md" "$PH N"
    [ "$(mcount "$D/.trash/$N")" = 1 ] && grep -rqF "$LANE_GONE_LINE" "$D/.trash/$N/comments" || fail "$PH: N: want one merge comment saying: $LANE_GONE_LINE"
    grep -q TOKEN_B_NC "$D/.trash/$N/comments/$NC/index.md" 2>/dev/null || fail "$PH: N's comment did not move with it"
    for n in XM XE XB; do
      id=${!n}; [ -f "$D/$IDEAS/$id/index.md" ] || fail "$PH: $n is not back in Ideas ($(cd "$D" && find . -type d -name "$id"))"
      if grep -qF 'session: "merge"' "$D/$IDEAS/$id/index.md"; then fail "$PH: $n was restamped, but it went back to a live lane"; fi
      [ "$(mcount "$D/$IDEAS/$id")" = 0 ] || fail "$PH: $n: a merge comment, but nothing was lost"
      grep -qF "\"$n base\" to Ideas: its lane was deleted" <<<"$OUT" || { echo "$OUT"; fail "$PH: the report doesn't say $n went to Ideas"; }
    done
    grep -q TOKEN_A_XE "$D/$IDEAS/$XE/index.md" && grep -q TOKEN_B_XB "$D/$IDEAS/$XB/index.md" || fail "$PH: an edit to XE or XB was lost"
    grep -q TOKEN_B_C4 "$D/$IDEAS/$C4/comments/$C4C/index.md" 2>/dev/null || fail "$PH: C4's comment was not re-homed into Ideas"
    [ -f "$D/.trash/$ACTIVE/$NT/index.md" ] || fail "$PH: NT is not in the trashed Active lane ($(cd "$D" && find . -type d -name "$NT"))"
    grep -qF '"N new" to the trash: its lane was deleted' <<<"$OUT" && grep -qF '"NT new" to the trash: its lane was deleted' <<<"$OUT" \
      || { echo "$OUT"; fail "$PH: the report doesn't say N and NT went to the trash"; }
    for l in APPROVED ACTIVE; do [ ! -e "$D/${!l}" ] || fail "$PH: a folder is left for the deleted lane $l: $(cd "$D/${!l}" && find . | tr '\n' ' ')"; done
    for l in "$APPROVED" "$ACTIVE" "$DONE"; do if grep -qF "${l:0:8}" <<<"$OUT"; then echo "$OUT"; fail "$PH: the report names a lane by its uuid"; fi; done
    [ "$RC" = 0 ] || { echo "$OUT"; fail "$PH: merge-board.sh exited $RC"; }
    python3 "$VAL/.schema/bin/lanework-validate.py" --schema "$VAL/.schema" "$D" | grep -q "index-less identity folders $1," \
      || { python3 "$VAL/.schema/bin/lanework-validate.py" --schema "$VAL/.schema" "$D" | grep -E 'skipped|failures'; fail "$PH: want $1 index-less identity folders"; }
    local h; h=$(snap); local first=$OUT; pass "$PH, second run"; [ "$(snap)" = "$h" ] || { echo "$OUT"; fail "$PH: a second run of the pass changed the board"; }
    if grep -q 'Placed out of a deleted lane' <<<"$OUT"; then echo "$OUT"; fail "$PH: a second run placed a card again"; fi; OUT=$first
  }
  # the merge comment's line: no operation in progress, so no other side to name; a stopped merge names it
  SOLO_LINE='Its lane was deleted, so the card is in the trash.'; OTHER_LINE='Its lane was deleted on the other side, so the card is in the trash.'
  LANE_GONE_LINE=$SOLO_LINE
  # phase 1: a merge git finishes alone
  PH=merge; fresh "$A" main "$B" main
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "merge: git should finish by itself"
  [ -f "$D/$APPROVED/$N/index.md" ] && [ ! -f "$D/$APPROVED/index.md" ] || fail "merge: the harness did not leave N in an Approved folder with no index.md"
  H0=$(G "$M" rev-parse HEAD); passrc; placed 0
  grep -qF 'Placed out of a deleted lane: ' <<<"$OUT" && grep -qF 'Staged, not committed: commit it.' <<<"$OUT" || { echo "$OUT"; fail "$PH: the no-operation report doesn't name the placement as staged"; }
  if grep -q 'Left on disk' <<<"$OUT"; then echo "$OUT"; fail "$PH: a Left on disk sentence with no untracked file"; fi
  [ "$(G "$M" rev-parse HEAD)" = "$H0" ] || fail "$PH: the pass moved HEAD"
  G "$M" commit -qm place; clean_status "$PH"; validate_board "$M" "$PH"; echo "$OUT"
  # phase 2: a merge git stops on K (both edited) and G1 (edited against its lane's delete); a hand-made index.md already sits at
  # .trash/G1, where the pass writes G1: kept beside as index.local.md
  PH=stopped; fresh "$A" a2 "$B" b2; LANE_GONE_LINE=$OTHER_LINE
  if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "stopped: the merge should stop on K and G1"; fi
  person "$G1"; passrc; [ -z "$(G "$M" diff --name-only --diff-filter=U)" ] || fail "$PH: unmerged paths left"; placed 0
  grep -qF '"G1 base" to the trash: its lane was deleted' <<<"$OUT" && grep -qF 'Nothing is committed: commit the merge.' <<<"$OUT" || { echo "$OUT"; fail "$PH: the report"; }
  kept "$G1" "G1 base"; G "$M" commit -q --no-edit; clean_status "$PH"; inhead TOKEN_A_K TOKEN_B_K TOKEN_B_G1; validate_board "$M" "$PH"; echo "$OUT"
  LANE_GONE_LINE=$SOLO_LINE
  # phase 3: a rebase of A onto B; phase 4: a cherry-pick of B's commit onto A. Git finishes both.
  PH=rebase; fresh "$A" main "$B" main; G "$M" rebase -q FETCH_HEAD >/dev/null 2>&1 || fail "rebase: git should finish by itself"
  passrc; placed 0; G "$M" commit -qm place; clean_status "$PH"; validate_board "$M" "$PH"; echo "$OUT"
  PH=cherry; fresh "$A" main "$B" main; G "$M" cherry-pick FETCH_HEAD >/dev/null 2>&1 || fail "cherry-pick: git should finish by itself"
  passrc; placed 0; G "$M" commit -qm place; clean_status "$PH"; validate_board "$M" "$PH"; echo "$OUT"
  # phase 5: an untracked draft.txt in Done, which B deleted: the folder stays, named by the lane's title with its file, exit 0
  PH=untracked; fresh "$A" main "$B" main; printf 'my draft\n' > "$D/$DONE/draft.txt"
  G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "untracked: git should finish by itself"
  passrc; placed 1
  grep -qF 'Left on disk: the deleted lane "Done" still holds files git does not track (draft.txt); the app skips that folder, so move them into a card or delete it.' <<<"$OUT" \
    || { echo "$OUT"; fail "$PH: the report doesn't name the kept lane folder"; }
  [ "$(cat "$D/$DONE/draft.txt")" = "my draft" ] && [ "$(ls -A "$D/$DONE")" = draft.txt ] || fail "$PH: the untracked draft.txt was touched"
  echo "$OUT"
  # phase 6: files already where a placement moves to. A copy of N's comment, the same bytes, at .trash/N: the source is dropped and
  # the copy staged. A different comment of the person's at Ideas/XM/comments/XQ; XE's comment XR with one more trailing newline at
  # Ideas/XE; a folder named index.md where N's second comment goes: each kept both ways, named, so Approved's folder stays.
  PH=collide; fresh "$A" main "$B" main; G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "collide: git should finish by itself"
  mkdir -p "$D/.trash/$N/comments/$NC"; cp "$D/$APPROVED/$N/comments/$NC/index.md" "$D/.trash/$N/comments/$NC/index.md"
  comment "$D/$IDEAS/$XM" "$XQ" "$TA" "$BYA" "PERSONS_OWN_XQ."; cp "$D/$APPROVED/$XM/comments/$XQ/index.md" "$W/xq.tracked"
  mkdir -p "$D/$IDEAS/$XE/comments/$XR"; { cat "$D/$APPROVED/$XE/comments/$XR/index.md"; echo; } > "$D/$IDEAS/$XE/comments/$XR/index.md"
  cp "$D/$IDEAS/$XE/comments/$XR/index.md" "$W/xr.person"; cp "$D/$APPROVED/$XE/comments/$XR/index.md" "$W/xr.tracked"
  mkdir -p "$D/.trash/$N/comments/$NC2/index.md"; printf 'kept\n' > "$D/.trash/$N/comments/$NC2/index.md/keep.txt"
  cp "$D/$APPROVED/$N/comments/$NC2/index.md" "$W/nc2.tracked"
  collided() { # the files the collisions keep, both ways, and the sentence naming each; $1 = which run
    [ -n "$(G "$M" ls-files -- "$BN/.trash/$N/comments/$NC/index.md")" ] && [ ! -e "$D/$APPROVED/$N/comments/$NC" ] || fail "$PH $1: N's same-bytes comment: the source was not dropped, or the copy not staged"
    [ -f "$D/$IDEAS/$XM/index.md" ] && grep -q PERSONS_OWN_XQ "$D/$IDEAS/$XM/comments/$XQ/index.md" && cmp -s "$W/xq.tracked" "$D/$APPROVED/$XM/comments/$XQ/index.md" \
      || fail "$PH $1: XM's two differing comments: one was lost or overwritten"
    cmp -s "$W/xr.person" "$D/$IDEAS/$XE/comments/$XR/index.md" && cmp -s "$W/xr.tracked" "$D/$APPROVED/$XE/comments/$XR/index.md" || fail "$PH $1: XE's comments, a trailing newline apart: one was lost"
    restamped "$D/.trash/$N/index.md" "$PH $1 N"; [ "$(mcount "$D/.trash/$N")" = 1 ] || fail "$PH $1: N is half placed: want one merge comment"
    grep -qx kept "$D/.trash/$N/comments/$NC2/index.md/keep.txt" && cmp -s "$W/nc2.tracked" "$D/$APPROVED/$N/comments/$NC2/index.md" || fail "$PH $1: N's second comment or the folder in its way was lost"
    local x; for x in "\"XM base\" \`comments/$XQ/index.md\`" "\"XE base\" \`comments/$XR/index.md\`" "\"N new\" \`comments/$NC2/index.md\`"; do
      grep -qF "$x" <<<"$OUT" || { echo "$OUT"; fail "$PH $1: the report doesn't name $x"; }; done
    grep -qF "Left in a deleted lane, a different file already at its new place: " <<<"$OUT" && grep -qF "; both are kept, so that lane folder stays until you remove one." <<<"$OUT" \
      && grep -qF 'FAILS validation' <<<"$OUT" && [ "$RC" = 1 ] || { echo "$OUT"; fail "$PH $1: the report doesn't say the files are kept in the deleted lane (rc $RC)"; }
    if grep -qF 'nothing to resolve' <<<"$OUT" || grep -qF "$W" <<<"$OUT" || grep -q Errno <<<"$OUT"; then echo "$OUT"; fail "$PH $1: the report says nothing to resolve, or prints an absolute path or an error"; fi
  }
  passrc; collided "first run"; h=$(snap); passrc; [ "$(snap)" = "$h" ] || fail "$PH: a second run changed the board"; collided "second run"; echo "$OUT"
  # phase 7, no operation and nothing to place. (a) Issues deleted, re-created with the same uuid (a revert), F2 committed into it, then
  # its index.md removed by hand, uncommitted (`git rm`, then `rm`); (b) a uuid folder that never had an index.md, F1 committed in it;
  # (d) Proposed deleted, F4 committed into its folder, its index.md back in git's index but not on disk. Then (c) an untracked
  # card folder in Tasks, deleted; then F4 with a second index.md (two homes); then F4 alone, placed with no operation in progress.
  PH=negative; M="$W/$PH"; D="$M/$BN"; git clone -q "$O" "$M"; G "$M" config user.email m@t; G "$M" config user.name m; python3 "$MRG" install "$M" >/dev/null
  ISSUES=$(lane "$O" Issues); TASKS=$(lane "$O" Tasks); PROPOSED=$(lane "$O" Proposed); for n in F1 F2 F4 FC NL; do eval "$n=$(uuid)"; done
  G "$M" rm -rq "$BN/$ISSUES"; G "$M" commit -qm "delete Issues"; G "$M" revert --no-edit HEAD >/dev/null 2>&1 || fail "$PH: revert"
  card "$M" "$ISSUES" "$F2" "F2 card" "$TA" "$BYA" "F2 body."; card "$M" "$NL" "$F1" "F1 card" "$TA" "$BYA" "F1 body."
  P0=$(G "$M" rev-parse HEAD); G "$M" rm -rq "$BN/$PROPOSED"; cm "$M" "F2, F1, delete Proposed"
  card "$M" "$PROPOSED" "$F4" "F4 card" "$TA" "$BYA" "F4 body."; cm "$M" "F4 into the deleted Proposed"
  G "$M" checkout -q "$P0" -- "$BN/$PROPOSED/index.md"; rm "$D/$PROPOSED/index.md"
  NOTHING='No merge, rebase or cherry-pick in progress, and no file left behind by a move: nothing to resolve.'
  none() { # <row>: the report starts as before the branch, nothing placed, nothing changed
    local h; h=$(snap); passrc
    [ "${OUT#"$NOTHING"}" != "$OUT" ] && ! grep -q 'Placed out of a deleted lane\|Not re-homed' <<<"$OUT" && [ "$(snap)" = "$h" ] || { echo "$OUT"; fail "$PH: $1: the pass acted"; }
  }
  none "(b) and (d)"; [ "$RC" = 0 ] || { echo "$OUT"; fail "$PH: (b) and (d): exit $RC"; }
  G "$M" rm -q "$BN/$ISSUES/index.md"; none "(a) Issues re-created, its index.md removed with git rm"; G "$M" checkout -q HEAD -- "$BN/$ISSUES/index.md"
  rm "$D/$ISSUES/index.md"; none "(a) Issues re-created, its index.md removed with rm"; G "$M" checkout -q -- "$BN/$ISSUES/index.md"
  G "$M" rm -rq "$BN/$TASKS"; G "$M" commit -qm "delete Tasks" -- "$BN/$TASKS"; card "$M" "$TASKS" "$FC" "FC draft" "$TA" "$BYA" "FC body."
  none "(c) an untracked card folder in a deleted lane"
  grep -qF "Left on disk: the deleted lane \"Tasks\" still holds files git does not track ($FC/index.md)" <<<"$OUT" || { echo "$OUT"; fail "$PH: (c) not named"; }
  [ -f "$D/$TASKS/$FC/index.md" ] || fail "$PH: (c) the untracked card was moved"
  G "$M" rm -q --cached "$BN/$PROPOSED/index.md"; mkdir "$D/$IDEAS/$F4"; cp "$D/$PROPOSED/$F4/index.md" "$D/$IDEAS/$F4/index.md"
  h=$(snap); passrc
  grep -qF 'Not re-homed: "F4 card" (still hidden in a deleted lane: it has an index.md in both `' <<<"$OUT" && grep -qF "\`$IDEAS/$F4\`" <<<"$OUT" \
    && grep -qF "\`$PROPOSED/$F4\`" <<<"$OUT" && ! grep -q 'commit the move first' <<<"$OUT" && [ "$(snap)" = "$h" ] || { echo "$OUT"; fail "$PH: two homes: not named as still hidden, or something moved"; }
  rm "$D/$IDEAS/$F4/index.md"; rmdir "$D/$IDEAS/$F4"; passrc
  [ -f "$D/.trash/$F4/index.md" ] && grep -qF '"F4 card" to the trash: its lane was deleted' <<<"$OUT" || { echo "$OUT"; fail "$PH: F4 not placed in the trash"; }
  restamped "$D/.trash/$F4/index.md" "$PH F4"; grep -rqF "$SOLO_LINE" "$D/.trash/$F4/comments" || fail "$PH: F4's merge comment doesn't say its lane was deleted"
  if grep -rqF 'on the other side' "$D/.trash/$F4/comments"; then fail "$PH: F4 was placed with no operation in progress, but its comment names an other side"; fi
  echo "$OUT"
  # phase 8: the whole board deleted on one side, a card added to its Ideas on the other: nothing placed in a board that is gone
  PH=deadboard; M="$W/$PH"; D="$M/$BN"; git clone -q "$O" "$M"; G "$M" config user.email m@t; G "$M" config user.name m; python3 "$MRG" install "$M" >/dev/null
  N2=$(uuid); G "$M" checkout -qb add; card "$M" "$IDEAS" "$N2" "N2 new" "$TB" "$BYB" "N2 body."; cm "$M" add
  G "$M" checkout -q main; G "$M" rm -rq "$BN"; G "$M" commit -qm "delete the board"; G "$M" merge -q --no-edit add >/dev/null 2>&1 || fail "$PH: git should finish"
  [ -f "$D/$IDEAS/$N2/index.md" ] && [ ! -f "$D/index.md" ] || fail "$PH: the harness did not leave N2 in a deleted board"
  h=$(snap); passrc; [ "$OUT" = "$NOTHING" ] && [ "$RC" = 0 ] && [ "$(snap)" = "$h" ] || { echo "$OUT"; fail "$PH: the pass acted in a deleted board"; }
  echo "$OUT"; exit 0 ;;
retired)
  # keys the schema retired, on both sides' commits before the merge: the validator prints DEPRECATED for them; the pass leaves
  # them as written, says so, exits 0 and signs. Each sub-case: fresh A, B and M from the origin, Y1 edited on both sides so git
  # stops. untouched: the keys on T1, which no side touches; edited: on Y1 itself; moved: on T1, which B moves to Approved;
  # rebase: untouched, as a rebase; control: untouched, with a stand-in validator in M's working tree that adds one DEPRECATED
  # line for the working-tree board only, never for a side's extracted board: exit 1, FAILS validation.
  # adds, replace, editremoval: kindless labels on Y1, a union the two sides' counts bound (each entry lands once). over: a
  # stand-in repeats a line until the working tree holds three and the sides two. handmoved: T1 moved by hand after the stop to a
  # lane neither commit has. unread*: a `git` shim fails `archive` (HEAD alone, both sides) or hands back no tar (HEAD)
  RET=$'author: owner\niconColor: red\nicon: star'
  fresh() { rm -rf "$A" "$B" "$W/M"; git clone -q "$O" "$A"; git clone -q "$O" "$B"
    for c in A B; do G "$W/$c" config user.email "$c@t"; G "$W/$c" config user.name "$c"; done; }
  rpass() { RC=0; OUT=$(RV_BOARD="$D" "$SK/merge/scripts/merge-board.sh" "$M" --model test </dev/null 2>"$W/err") || RC=$?; }
  KL() { local out="" t; for t in "$@"; do out="$out${out:+, }{text: \"$t\"}"; done; printf 'labels: [%s]' "$out"; }
  KY="{text: \"y\", $TXT}"
  mkdir -p "$W/shim"; cat > "$W/shim/git" <<SH
#!/bin/bash
arch=; head=; for a in "\$@"; do [ "\$a" != archive ] || arch=1; [ "\$a" != HEAD ] || head=1; done
if [ -n "\$arch" ]; then case "\$SHIM_FAIL" in
  all) exit 128 ;;
  head) [ -z "\$head" ] || exit 128 ;;
  junk) [ -z "\$head" ] || { echo 'no tar'; exit 0; } ;;
esac; fi
exec '$(command -v git)' "\$@"
SH
  chmod +x "$W/shim/git"
  for sub in untouched edited moved rebase control adds replace editremoval over handmoved unreadhead unreadall unreadjunk; do
    fresh; X=$T1; xb=$RET; ea=""; eb=""; n=3; want=""; gone=""
    case "$sub" in
      edited) X=$Y1; ea=$RET; eb=$RET ;;
      adds) X=$Y1; xb=$(KL x); ea=$(KL x c); eb=$(KL x d); n=3; want="x c d" ;;
      replace) X=$Y1; xb=$(KL x); ea=$(KL c); eb=$(KL d); n=2; want="c d"; gone=x ;;
      editremoval) X=$Y1; xb="labels: [{text: \"x\"}, $KY]"; ea="labels: [$KY]"; eb="labels: [{text: \"X\"}, $KY]"; n=1; want="X y"; gone=x ;;
    esac
    card "$A" "$IDEAS" "$X" "X base" "$T0" "$BY0" "X base body." "$xb"; printf '.*.lanework-*\n' > "$A/$BN/.gitignore"  # the app's line: signable
    cm "$A" rbase; G "$B" pull -q --ff-only "$A" main
    [ "$sub" = moved ] && { mvcard "$B" "$IDEAS" "$X" "$APPROVED"; restamp "$B" "$TB" "$BYB" "$X"; }
    card "$A" "$IDEAS" "$Y1" "Y1 base" "$TA" "$BYA" "Y1 body TOKEN_A_Y1." "$ea"; cm "$A" a1
    card "$B" "$IDEAS" "$Y1" "Y1 base" "$TB" "$BYB" "Y1 body TOKEN_B_Y1." "$eb"; cm "$B" b1
    mclone
    if [ "$sub" = rebase ]; then G "$M" rebase -q FETCH_HEAD >/dev/null 2>&1 && fail "$sub: the rebase should stop on Y1"
    else G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 && fail "$sub: the merge should stop on Y1"; fi
    if [ "$sub" = control ]; then
      V="$D/.schema/bin/lanework-validate.py"; cp "$V" "$W/real-validate.py"
      cat > "$V" <<PY
import os, subprocess, sys
r = subprocess.run([sys.executable, '$W/real-validate.py', '--schema', '$D/.schema'] + sys.argv[1:], capture_output=True, text=True)
sys.stdout.write(r.stdout); sys.stderr.write(r.stderr)
if any(os.path.realpath(a) == os.path.realpath(os.environ['RV_BOARD']) for a in sys.argv[1:]):
    print('DEPRECATED Acme Pipeline.lanework/index.md: deprecated at #/properties/standin (instance #/standin) — stand-in: on neither side')
sys.exit(r.returncode)
PY
      rpass; { [ "$RC" = 1 ] && grep -q 'FAILS validation' <<<"$OUT" && grep -q 'standin' "$W/err"; } || { echo "$OUT"; cat "$W/err"; fail "$sub: a DEPRECATED line on neither side: want exit 1 and FAILS validation, got exit $RC"; }
      echo "$sub: $OUT"; continue
    fi
    if [ "$sub" = over ]; then
      V="$D/.schema/bin/lanework-validate.py"; cp "$V" "$W/real-validate.py"
      cat > "$V" <<PY
import os, subprocess, sys
r = subprocess.run([sys.executable, '$W/real-validate.py', '--schema', '$D/.schema'] + sys.argv[1:], capture_output=True, text=True)
sys.stdout.write(r.stdout); sys.stderr.write(r.stderr)
if any(os.path.realpath(a) == os.path.realpath(os.environ['RV_BOARD']) for a in sys.argv[1:]):
    line = next(l for l in r.stdout.splitlines() if l.startswith('DEPRECATED '))
    print(line); print(line)
sys.exit(r.returncode)
PY
      rpass; { [ "$RC" = 1 ] && grep -q 'FAILS validation' <<<"$OUT" && [ "$(grep -c '^DEPRECATED ' "$W/err")" = 5 ]; } \
        || { echo "$OUT"; cat "$W/err"; fail "$sub: three copies of a line each side holds once: want exit 1 and FAILS validation, got exit $RC"; }
      echo "$sub: $OUT"; continue
    fi
    if [ "${sub#unread}" != "$sub" ]; then
      OP=$PATH; PATH="$W/shim:$PATH"; export SHIM_FAIL="${sub#unread}"; OTHER=$(G "$M" rev-parse MERGE_HEAD | cut -c1-8)
      rpass; PATH=$OP; unset SHIM_FAIL
      said() { grep -c "^lanework-merge: $BN: could not read it as committed at $1;" "$W/err" || true; }
      case "$sub" in
        unreadall) { [ "$RC" = 1 ] && grep -q 'FAILS validation' <<<"$OUT" && [ "$(said HEAD)$(said "$OTHER")" = 11 ]; } ;;
        *) { [ "$RC" = 0 ] && grep -q '3 retired keys were already on it' <<<"$OUT" && [ "$(said HEAD)$(said "$OTHER")" = 10 ]; } ;;
      esac || { echo "$OUT"; cat "$W/err"; fail "$sub: a side that cannot be read: want one stderr line naming each such side (exit $RC)"; }
      [ "$(grep -c 'could not read' "$W/err")" = "$([ "$sub" = unreadall ] && echo 2 || echo 1)" ] || { cat "$W/err"; fail "$sub: more than one line for a side"; }
      echo "$sub: $OUT"; continue
    fi
    [ "$sub" != handmoved ] || mv "$D/$IDEAS/$T1" "$D/$APPROVED/$T1"
    rpass
    [ "$RC" = 0 ] || { echo "$OUT"; cat "$W/err"; fail "$sub: merge-board.sh exit $RC on retired keys already on both sides, want 0"; }
    w="keys were"; [ "$n" != 1 ] || w="key was"
    grep -qE "validates \([0-9]+ documents\); $n retired $w already on it, left as written \(heal-board\.py folds them\)" <<<"$OUT" || { echo "$OUT"; fail "$sub: no validates line with the retired-keys note"; }
    [ -f "$D/.plugin.lanework-signature" ] || fail "$sub: the board is not signed"
    f=$(cardfile "$M" "$X")
    for k in $want; do [ "$(grep -o "text: \"$k\"" "$f" | wc -l | tr -d ' ')" = 1 ] || { cat "$f"; fail "$sub: label $k must land exactly once"; }; done
    [ -z "$gone" ] || ! grep -q "text: \"$gone\"" "$f" || { cat "$f"; fail "$sub: label $gone came back"; }
    [ -n "$want" ] || for k in 'author: owner' 'iconColor: red' 'icon: star'; do grep -qx "$k" "$f" || fail "$sub: '$k' not kept as written"; done
    case "$sub" in untouched|rebase) [ -z "$(G "$M" diff HEAD -- "$f")" ] || fail "$sub: the retired card changed" ;;
      handmoved) [ "$f" = "$D/$APPROVED/$T1/index.md" ] && cmp -s "$A/$BN/$IDEAS/$T1/index.md" "$f" || fail "$sub: the hand-moved card is not where it was put, byte for byte" ;;
      moved) cmp -s "$B/$BN/$APPROVED/$X/index.md" "$f" || fail "$sub: the moved retired card is not B's, byte for byte" ;; esac
    echo "$sub: $OUT"
    if [ "$sub" = rebase ]; then GIT_EDITOR=true G "$M" rebase --continue >/dev/null 2>&1 || fail "$sub: rebase --continue"
    else G "$M" commit -q --no-edit; fi
  done
  exit 0 ;;
blocked)
  # a plain file (the person's) where the pass needs a folder; each phase a fresh clone. Side A removes Approved and removes EB
  # whole; side B adds N (a comment NC) to Approved, moves XA (an attachment) bare into Approved, comments on EB. Git finishes.
  # comments: N bound for .trash/N, a plain file at .trash/N/comments; card: one at .trash/N; attach: XA bound back to Ideas, one
  # at Ideas/XA/attachments; restore: EB restored against its delete, one at Ideas/EB/attachments; stopped: K and Y edited on both
  # sides of branches off the base (git stops on both), one at Ideas/K/comments, K resolved first; trash: `.trash` itself a plain
  # file. link*: a symlink to a folder outside the repo (OUTSIDE) in place of the plain file; deadlink: one to nothing, at
  # .trash/N/comments. rerun: the stopped merge run again with only K left. vialink: no file in the way, the repo reached
  # through a symlinked parent folder, the same report and placement as through its real path. linkmc: a symlink at
  # .trash/N/comments/<id> to an outside merge comment, never appended to. linkid, linkattid: a symlink at the folder holding a
  # moved file (.trash/N/comments/NC, Ideas/XA/attachments/XAT). linksame, linkindex, deadindex: a symlink at a file itself
  # (.trash/N/comments/NC/index.md to the same bytes; .trash/N/index.md to other bytes; .trash/N/index.md to nothing).
  # ebdone, ebtrash, xatrash: another home of the card behind a symlinked index.md (Done/EB, .trash/EB to an outside file;
  # .trash/XA back to Approved/XA/index.md): never restored or placed a second time, the link named
  PHASES="${3:-comments card trash attach restore stopped linkcomments linkcard deadlink linkattach linkstopped rerun vialink linkmc linkid linkattid linksame linkindex deadindex ebdone ebtrash xatrash}"
  for n in N NC XA XAT EB EC K Y; do eval "$n=$(uuid)"; done; while [[ "$K" > "$Y" ]]; do K=$(uuid); done
  card "$O" "$IDEAS" "$XA" "XA base" "$T0" "$BY0" "XA base body."; a="$O/$BN/$IDEAS/$XA/attachments/$XAT"; mkdir -p "$a"; printf 'XA-bytes' > "$a/blob.png"
  printf -- '---\nschema: 1\nkind: attachment\ntitle: "shot"\nextension: png\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n' "$T0" "$BY0" "$T0" "$BY0" > "$a/index.md"
  full "$O" "$EB" EB; for n in K Y; do card "$O" "$IDEAS" "${!n}" "$n base" "$T0" "$BY0" "$n base body."; done
  cm "$O" blbase; validate_board "$O" "blocked base"; G "$A" pull -q; G "$B" pull -q
  G "$A" checkout -qb a2; for n in K Y; do card "$A" "$IDEAS" "${!n}" "$n base" "$TA" "$BYA" "$n body TOKEN_A_$n."; done; cm "$A" a2; G "$A" checkout -q main
  G "$B" checkout -qb b2; for n in K Y; do card "$B" "$IDEAS" "${!n}" "$n base" "$TB" "$BYB" "$n body TOKEN_B_$n."; done; cm "$B" b2; G "$B" checkout -q main
  G "$A" rm -rq "$BN/$APPROVED" "$BN/$IDEAS/$EB"; cm "$A" a1
  card "$B" "$APPROVED" "$N" "N new" "$TB" "$BYB" "N body."; comment "$B/$BN/$APPROVED/$N" "$NC" "$TB" "$BYB" "N comment TOKEN_B_NC."
  mvcard "$B" "$IDEAS" "$XA" "$APPROVED"; comment "$B/$BN/$IDEAS/$EB" "$EC" "$TB" "$BYB" "EB added TOKEN_B_EB."; cm "$B" b1
  fresh() { # <clone from> <branch> <fetch from> <branch>
    M="$W/$PH"; D="$M/$BN"; git clone -q -b "$2" "$1" "$M"; G "$M" config user.email m@t; G "$M" config user.name m
    python3 "$MRG" install "$M" >/dev/null; G "$M" fetch -q "$3" "$4"
  }
  finished() { fresh "$A" main "$B" main; G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1 || fail "$PH: git should finish by itself"; }
  snap() { { (cd "$D" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do shasum "$f"; done); G "$M" ls-files -s; } | shasum; }
  passrc() { RC=0; OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null 2>&1) || RC=$?; }
  plain() { mkdir -p "$(dirname "$D/$1")"; printf 'PERSONS-PLAIN-FILE %s\n' "$PH" > "$D/$1"; cp "$D/$1" "$W/$PH.plain"; PLAIN=$1; LINK=; }
  link() { # <board path> [dead | file <source> | mc]: a symlink there, out of the repo, to the empty folder OUTSIDE; dead: to a
    # path that doesn't exist; file: to a copy of <source> in OUTSIDE; mc: to a folder in OUTSIDE holding a merge comment
    OUTSIDE="$W/$PH.outside"; mkdir -p "$OUTSIDE" "$(dirname "$D/$1")"; LINK="$OUTSIDE"
    case "${2:-}" in
    dead) LINK="$W/$PH.nowhere" ;;
    file) cp "$3" "$OUTSIDE/f"; LINK="$OUTSIDE/f" ;;
    mc) mkdir "$OUTSIDE/mc"; LINK="$OUTSIDE/mc"
      printf -- '---\nschema: 1\nkind: comment\ncreated:  {at: %s, by: %s}\nmodified: {at: %s, by: %s}\n---\n**Merged two edits to this card.**\n\n- earlier line\n' \
        "$TA" "{name: claude, kind: agent, session: \"merge\"}" "$TA" "{name: claude, kind: agent, session: \"merge\"}" > "$LINK/index.md" ;;
    esac
    ln -s "$LINK" "$D/$1"; PLAIN=$1; OUTSUM=$(osum)
  }
  osum() { (cd "$OUTSIDE" && find . | LC_ALL=C sort | while IFS= read -r f; do [ -f "$f" ] && shasum "$f" || echo "$f"; done); }
  homes() { (cd "$D" && find . -path "*/$1/index.md" -type f | sed 's#^\./##; s#/index\.md$##' | LC_ALL=C sort | tr '\n' ' '); }
  checked() { # <title> <text>: no error, the file in the way as placed, the report names the card and the file in the way
    if grep -q 'Errno\|Traceback\|beyond a symbolic link\|fatal:' <<<"$OUT"; then echo "$OUT"; fail "$PH: an Errno, a traceback or a git error"; fi
    if [ -n "${LINK:-}" ]; then
      [ -L "$D/$PLAIN" ] && [ "$(readlink "$D/$PLAIN")" = "$LINK" ] || fail "$PH: the symlink at $PLAIN was moved or changed"
      [ "$(osum)" = "$OUTSUM" ] || fail "$PH: written through the symlink, outside the repo: $(osum)"
      [ ! -e "$W/$PH.nowhere" ] || fail "$PH: written through the dead symlink"
      if G "$M" ls-files -s | grep -q '^120000'; then fail "$PH: a symlink staged: $(G "$M" ls-files -s | grep '^120000')"; fi
    else
      cmp -s "$W/$PH.plain" "$D/$PLAIN" || fail "$PH: the plain file at $PLAIN was moved or changed"
    fi
    grep -qF "\"$1\"" <<<"$OUT" && grep -qF "$2" <<<"$OUT" || { echo "$OUT"; fail "$PH: the report doesn't name \"$1\" with: $2"; }
  }
  again() { # the checks once more on a second run, which changes nothing
    local h first=$OUT; h=$(snap); passrc; checked "$@"; [ "$(snap)" = "$h" ] || { echo "$OUT"; fail "$PH: a second run changed the board"; }; OUT=$first
  }
  LEFT='Left in a deleted lane, a different file already at its new place: '
  for PH in $PHASES; do case "$PH" in
  comments|card|trash|linkcomments|linkcard|deadlink|linksame|linkindex|deadindex)
    finished; case "$PH" in
    comments) plain ".trash/$N/comments"; WHY="a plain file \`.trash/$N/comments\` stands where its merge comment goes" ;;
    card) plain ".trash/$N"; WHY="a plain file \`.trash/$N\` stands where its card folder goes" ;;
    trash) [ ! -e "$D/.trash" ] || fail "$PH: the harness left a .trash folder"; plain .trash; WHY='a plain file `.trash` stands where its card folder goes' ;;
    linkcomments) link ".trash/$N/comments"; WHY="a symlink \`.trash/$N/comments\` stands where its merge comment goes" ;;
    linkcard) link ".trash/$N"; WHY="a symlink \`.trash/$N\` stands where its card folder goes" ;;
    deadlink) link ".trash/$N/comments" dead; WHY="a symlink \`.trash/$N/comments\` stands where its merge comment goes" ;;
    linksame) link ".trash/$N/comments/$NC/index.md" file "$D/$APPROVED/$N/comments/$NC/index.md"
      WHY="a symlink \`.trash/$N/comments/$NC/index.md\` stands where a card file goes" ;;
    linkindex) printf 'OUTSIDE-FILE\n' > "$W/$PH.src"; link ".trash/$N/index.md" file "$W/$PH.src"
      WHY="a symlink \`.trash/$N/index.md\` stands where a card file goes" ;;
    deadindex) link ".trash/$N/index.md" dead; WHY="a symlink \`.trash/$N/index.md\` stands where a card file goes" ;;
    esac
    passrc; case "$PH" in linkindex|deadindex) checked "N new" "Not re-homed: \"N new\" ($WHY)" ;; *) checked "N new" "$LEFT\"N new\" (the whole card: $WHY)" ;; esac
    [ "$(homes "$N")" = "$APPROVED/$N " ] && grep -q TOKEN_B_NC "$D/$APPROVED/$N/comments/$NC/index.md" || fail "$PH: N is not whole in Approved: $(homes "$N")"
    if grep -qF '"N new" to the trash' <<<"$OUT"; then echo "$OUT"; fail "$PH: N named as placed"; fi
    again "N new" "$WHY" ;;
  attach|linkattach|linkattid)
    finished; WHY="a plain file \`$IDEAS/$XA/attachments\` stands where a folder goes"; case "$PH" in
    attach) plain "$IDEAS/$XA/attachments" ;;
    linkattach) link "$IDEAS/$XA/attachments"; WHY="a symlink \`$IDEAS/$XA/attachments\` stands where a folder goes" ;;
    linkattid) link "$IDEAS/$XA/attachments/$XAT"; WHY="a symlink \`$IDEAS/$XA/attachments/$XAT\` stands where a folder goes" ;;
    esac
    passrc
    checked "XA base" "$LEFT\"XA base\" \`attachments/$XAT/blob.png\` ($WHY); \"XA base\" \`attachments/$XAT/index.md\` ($WHY); both are kept"
    [ "$(homes "$XA")" = "$IDEAS/$XA " ] && grep -qF '"XA base" to Ideas: its lane was deleted' <<<"$OUT" || { echo "$OUT"; fail "$PH: XA's index.md is not in Ideas alone: $(homes "$XA")"; }
    for f in blob.png index.md; do cmp -s "$O/$BN/$IDEAS/$XA/attachments/$XAT/$f" "$D/$APPROVED/$XA/attachments/$XAT/$f" || fail "$PH: XA's $f is not left in Approved"; done
    [ "$RC" = 1 ] || { echo "$OUT"; fail "$PH: exit $RC, want 1 (the left files are a second identity)"; }
    again "XA base" "$WHY" ;;
  restore)
    finished; plain "$IDEAS/$EB/attachments"; passrc; WHY="a plain file \`$IDEAS/$EB/attachments\` stands where a folder goes"
    checked "EB base" "Not restored against a delete: \"EB base\" ($WHY)."
    [ -z "$(homes "$EB")" ] && grep -q TOKEN_B_EB "$D/$IDEAS/$EB/comments/$EC/index.md" || fail "$PH: EB was restored in part, or its added comment moved: $(homes "$EB")"
    if grep -q 'Restored whole' <<<"$OUT"; then echo "$OUT"; fail "$PH: EB named as restored"; fi
    again "EB base" "$WHY" ;;
  stopped|linkstopped|rerun)
    fresh "$A" a2 "$B" b2; if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail "$PH: the merge should stop on K and Y"; fi
    WHY="a plain file \`$IDEAS/$K/comments\` stands where a folder goes"
    [ "$PH" != linkstopped ] && plain "$IDEAS/$K/comments" || { link "$IDEAS/$K/comments"; WHY="a symlink \`$IDEAS/$K/comments\` stands where a folder goes"; }
    passrc
    checked "K base" "Left unmerged, untouched: \"K base\" ($WHY)"
    grep -qF 'Board merge (merge): 1 of 2 unmerged board paths resolved.' <<<"$OUT" || { echo "$OUT"; fail "$PH: the report doesn't say 1 of 2 paths resolved"; }
    G "$M" diff --name-only --diff-filter=U | grep -qF "$K/index.md" && [ "$(homes "$K")" = "$IDEAS/$K " ] || fail "$PH: K is not left unmerged in Ideas"
    [ -z "$(G "$M" diff --name-only --diff-filter=U | grep -F "$Y" || true)" ] && grep -q TOKEN_B_Y "$D/$IDEAS/$Y/index.md" && [ "$(mcount "$D/$IDEAS/$Y")" = 1 ] \
      || { echo "$OUT"; fail "$PH: Y, the other card, is not merged"; }
    if grep -qF 'Nothing is committed: commit the merge.' <<<"$OUT"; then echo "$OUT"; fail "$PH: the report says to commit with K unmerged"; fi
    [ "$RC" = 1 ] || { echo "$OUT"; fail "$PH: exit $RC with a path unmerged"; }
    again "K base" "$WHY"
    if [ "$PH" = rerun ]; then  # only K left, blocked: nothing resolved, so no word on losses; with K freed, the sentence is back
      passrc; grep -qF 'Board merge (merge): 0 of 1 unmerged board path resolved.' <<<"$OUT" || { echo "$OUT"; fail "$PH: the rerun doesn't say 0 of 1 resolved"; }
      if grep -qF 'Nothing was lost' <<<"$OUT"; then echo "$OUT"; fail "$PH: the rerun resolved nothing but says nothing was lost"; fi
      rm "$D/$PLAIN"; passrc; [ "$RC" = 0 ] && [ "$(mcount "$D/$IDEAS/$K")" = 1 ] || { echo "$OUT"; fail "$PH: K not merged once its file is gone"; }
      passrc; grep -qF 'Nothing was lost, so no merge comment.' <<<"$OUT" || { echo "$OUT"; fail "$PH: control: a rerun with nothing blocked lost the sentence"; }
    fi ;;
  linkmc)  # the outside merge comment is never appended to: a fresh one in the board takes the line
    finished; link ".trash/$N/comments/$(uuid)" mc; passrc; checked "N new" '"N new" to the trash: its lane was deleted'
    [ "$RC" = 0 ] && [ "$(homes "$N")" = ".trash/$N " ] || { echo "$OUT"; fail "$PH: N not placed whole in the trash: $(homes "$N")"; }
    restamped "$D/.trash/$N/index.md" "$PH N"
    mc=$(cd "$D/.trash/$N/comments" && find . -type f -name index.md | xargs grep -l 'session: "merge"' || true)
    [ "$(echo "$mc" | grep -c .)" = 1 ] && grep -qF "Its lane was deleted, so the card is in the trash." "$D/.trash/$N/comments/$mc" || fail "$PH: no single in-board merge comment saying the lane was deleted: $mc"
    first=$OUT; h=$(snap); passrc; [ "$(snap)" = "$h" ] && [ "$(osum)" = "$OUTSUM" ] || { echo "$OUT"; fail "$PH: a second run changed the board or the outside comment"; }
    if grep -q 'Errno\|Traceback\|beyond a symbolic link\|fatal:' <<<"$OUT"; then echo "$OUT"; fail "$PH: a second run: an error"; fi; OUT=$first ;;
  linkid)  # per file, as for attach: NC's comment left in Approved, named
    finished; link ".trash/$N/comments/$NC"; passrc; WHY="a symlink \`.trash/$N/comments/$NC\` stands where a folder goes"
    checked "N new" "$LEFT\"N new\" \`comments/$NC/index.md\` ($WHY)"
    grep -q TOKEN_B_NC "$D/$APPROVED/$N/comments/$NC/index.md" && [ "$(homes "$N")" = ".trash/$N " ] || { echo "$OUT"; fail "$PH: NC not left in Approved, or N not in the trash: $(homes "$N")"; }
    [ "$RC" = 1 ] || { echo "$OUT"; fail "$PH: exit $RC, want 1 (the left file is a second identity)"; }
    again "N new" "$WHY" ;;
  ebdone|ebtrash|xatrash)  # one home only, no second copy, the link and its target unchanged, named; a second run a no-op
    finished; case "$PH" in
    ebdone) link "$DONE/$EB/index.md" file "$O/$BN/$IDEAS/$EB/index.md"; C=$EB; TT=${EB:0:8}; WANT="Not restored against a delete: \"${EB:0:8}\" (a symlink \`$DONE/$EB/index.md\`" ;;
    ebtrash) printf 'OUTSIDE-FILE\n' > "$W/$PH.src"; link ".trash/$EB/index.md" file "$W/$PH.src"; C=$EB; TT=${EB:0:8}; WANT="Not restored against a delete: \"${EB:0:8}\" (a symlink \`.trash/$EB/index.md\`" ;;
    xatrash) OUTSIDE="$W/$PH.outside"; mkdir -p "$OUTSIDE" "$D/.trash/$XA"; LINK="../../$APPROVED/$XA/index.md"; ln -s "$LINK" "$D/.trash/$XA/index.md"
      PLAIN=".trash/$XA/index.md"; OUTSUM=$(osum); C=$XA; TT="XA base"; WANT="Not re-homed: \"XA base\" (a symlink \`.trash/$XA/index.md\`" ;;
    esac
    passrc; WANT="$WANT stands where a card file goes)"; checked "$TT" "$WANT"
    if [ "$C" = "$EB" ]; then
      [ -z "$(homes "$EB")" ] && grep -q TOKEN_B_EB "$D/$IDEAS/$EB/comments/$EC/index.md" || fail "$PH: EB restored beside its linked home: $(homes "$EB")"
    else
      [ "$(homes "$XA")" = "$APPROVED/$XA " ] && cmp -s "$O/$BN/$IDEAS/$XA/index.md" "$D/$APPROVED/$XA/index.md" || fail "$PH: XA placed beside its linked home, or its index.md changed: $(homes "$XA")"
    fi
    again "$TT" "$WANT" ;;
  vialink)
    finished; ln -s "$W" "$W/via"; M="$W/via/$PH"; passrc; VIA=$OUT; VRC=$RC; M="$W/$PH"
    [ "$VRC" = 0 ] && [ "$(homes "$N")" = ".trash/$N " ] && grep -qF '"N new" to the trash: its lane was deleted' <<<"$VIA" || { echo "$VIA"; fail "$PH: N not placed in the trash through the symlinked parent"; }
    restamped "$D/.trash/$N/index.md" "$PH N"; [ "$(mcount "$D/.trash/$N")" = 1 ] || fail "$PH: N has no merge comment"
    if grep -q 'Errno\|Traceback\|stands where' <<<"$VIA"; then echo "$VIA"; fail "$PH: a symlinked parent read as in the way"; fi
    PH=vialink-real; finished; passrc; PH=vialink
    [ "$VIA" = "$OUT" ] && [ "$VRC" = "$RC" ] || { printf '%s\n%s\n' "$VIA" "$OUT"; fail "$PH: the report differs from the one through the real path"; }
    OUT=$VIA ;;
  *) fail "unknown phase $PH" ;;
  esac; echo "$PH: $OUT"; done
  exit 0 ;;
esac

# ---- side A (earlier, except TR2)
card "$A" "$IDEAS" "$T1" "T1 alpha" "$TA" "$BYA" "T1 base body."
card "$A" "$IDEAS" "$Y1" "Y1 base" "$TA" "$BYA" "Y1 body TOKEN_A_Y1."
comment "$A/$BN/$IDEAS/$K1" "$KC" "$TA" "$BYA" "K1 comment TOKEN_A_K1."
printf 'A-bytes' > "$A/$BN/$IDEAS/$AT1/attachments/$AT/blob.png"
ASKC=1 askcomment "$A/$BN/$IDEAS/$AK" "$AKC" "$TA" "$BYA" "AK question TOKEN_A_AK."
ASKC=1 askcomment "$A/$BN/$IDEAS/$AK2" "$AK2C" "$TA" "$BYA" "AK2 question TOKEN_A_AK2."
ASKC=1 askcomment "$A/$BN/$IDEAS/$AKR" "$AKRC" "$TA" "$BYA" "AKR base question."
relation "$A/$BN/$IDEAS/$R1" "$RL" "$TA" "$BYA" "R1 relation TOKEN_A_RL."
relation "$A/$BN/$IDEAS/$R1" "$RT" "$TA" "$BYA" "R1 trashed relation TOKEN_A_RT." .trash/
relation "$A/$BN/$IDEAS/$R1" "$RNA" "$TA" "$BYA" "R1 new relation TOKEN_A_RNA."
REL=depends-on relation "$A/$BN/$IDEAS/$R1" "$RR" "$TA" "$BYA" "R1 rel relation."
TO=$Y1 relation "$A/$BN/$IDEAS/$R1" "$RTO" "$TA" "$BYA" "R1 to relation."
card "$A" "$IDEAS" "$L1" "L1 base" "$TA" "$BYA" "L1 base body." \
  "labels: [{text: \"x\", $TXT}, {text: \"y\", rank: 2.0, $TXT}, {text: \"High\", rank: 1, color: \"#E07A1F\", $PRI}]"
ORD=100 card "$A" "$IDEAS" "$S1" "S1 base" "$TA" "$BYA" "S1 base body." \
  "hero: $(uuid)"$'\n'"waiting: {for: alice, since: $TA, comment: $(uuid)}"
mvcard "$A" "$IDEAS" "$M1" "$APPROVED"; restamp "$A" "$TA" "$BYA" "$M1"; sed -i '' 's/^order: 1024$/order: 3000/' "$(cardfile "$A" "$M1")"
mvcard "$A" "$IDEAS" "$M2" "$DONE"; restamp "$A" "$TA" "$BYA" "$M2"
card "$A" "$IDEAS" "$TR1" "TR1 base" "$TA" "$BYA" "TR1 body TOKEN_A_TR1."
card "$A" "$IDEAS" "$TR2" "TR2 base" "$TA2" "$BYA" "TR2 body TOKEN_A_TR2."
mkdir -p "$A/$BN/.trash"; G "$A" mv "$BN/$IDEAS/$TT" "$BN/.trash/$TT"; restamp "$A" "$TA" "$BYA" "$TT"
card "$A" "$IDEAS" "$AA" "AA alpha" "$TA" "$BYA" "AA body TOKEN_A_AA."
card "$A" "$IDEAS" "$D1" "D1 base" "$TA" "$BYA" "D1 body TOKEN_A_D1."
card "$A" "$IDEAS" "$LC" "LC base" "$TA" "$BYA" "LC base body." "$(leaseof "$LSA" 2026-01-02T00:30:00Z)"
setboard "$A" "$TA" "$BYA" Open:1 Doing:2
sed -i '' '1s/v[0-9][0-9]*/v900/' "$A/$BN/CLAUDE.md"; printf 'NOTES_A\n' > "$A/$BN/notes.txt"
echo "2026-01-02T00:00:00Z info card.edit alice" >> "$A/$BN/.log/2026-01-01.log"
G "$A" add -A; G "$A" add -f "$BN/.log"; G "$A" commit -qm "side A"

# ---- side B (later, except TR2)
card "$B" "$IDEAS" "$T1" "T1 beta" "$TB" "$BYB" "T1 base body."
card "$B" "$IDEAS" "$Y1" "Y1 base" "$TB" "$BYB" "Y1 body TOKEN_B_Y1."
comment "$B/$BN/$IDEAS/$K1" "$KC" "$TB" "$BYB" "K1 comment TOKEN_B_K1."
printf 'B-bytes' > "$B/$BN/$IDEAS/$AT1/attachments/$AT/blob.png"
ASKFOR='[bob, carol]' askcomment "$B/$BN/$IDEAS/$AK" "$AKC" "$TB" "$BYB" "AK base question."
ASKFOR='[bob, carol]' askcomment "$B/$BN/$IDEAS/$AK2" "$AK2C" "$TA" "$BYB" "AK2 question TOKEN_B_AK2."
comment "$B/$BN/$IDEAS/$AKR" "$AKRC" "$TB" "$BYB" "AKR base question."   # B removes the question, later
relation "$B/$BN/$IDEAS/$R1" "$RL" "$TB" "$BYB" "R1 relation TOKEN_B_RL."
relation "$B/$BN/$IDEAS/$R1" "$RT" "$TB" "$BYB" "R1 trashed relation TOKEN_B_RT." .trash/
relation "$B/$BN/$IDEAS/$R1" "$RNB" "$TB" "$BYB" "R1 new relation TOKEN_B_RNB."
REL=supersedes relation "$B/$BN/$IDEAS/$R1" "$RR" "$TB" "$BYB" "R1 rel relation."
TO=$T1 relation "$B/$BN/$IDEAS/$R1" "$RTO" "$TB" "$BYB" "R1 to relation."
card "$B" "$IDEAS" "$L1" "L1 base" "$TB" "$BYB" "L1 base body." \
  "labels: [{text: \"x\", $TXT}, {text: \"z\", $TXT}, {text: \"Low\", rank: 3, icon: {glyph: arrow.down}, $PRI}]"
ORD=200 card "$B" "$IDEAS" "$S1" "S1 base" "$TB" "$BYB" "S1 base body." \
  "hero: $(uuid)"$'\n'"waiting: {for: bob, since: $TB, comment: $(uuid)}"
mvcard "$B" "$IDEAS" "$M1" "$ACTIVE"; restamp "$B" "$TB" "$BYB" "$M1"; sed -i '' 's/^order: 1024$/order: 4000/' "$(cardfile "$B" "$M1")"
card "$B" "$IDEAS" "$M2" "M2 base" "$TB" "$BYB" "M2 body TOKEN_B_M2."
mkdir -p "$B/$BN/.trash"
G "$B" mv "$BN/$IDEAS/$TR1" "$BN/.trash/$TR1"; restamp "$B" "$TB" "$BYB" "$TR1"
G "$B" mv "$BN/$IDEAS/$TR2" "$BN/.trash/$TR2"; restamp "$B" "$TB" "$BYB" "$TR2"
G "$B" mv "$BN/$IDEAS/$TT" "$BN/.trash/$TT"; restamp "$B" "$TB" "$BYB" "$TT"
card "$B" "$IDEAS" "$AA" "AA beta" "$TB" "$BYB" "AA body TOKEN_B_AA."
card "$B" "$IDEAS" "$LC" "LC base" "$TB" "$BYB" "LC base body." "$(leaseof "$LSB" 2026-01-03T00:30:00Z)"
G "$B" rm -rq "$BN/$IDEAS/$D1"
setboard "$B" "$TB" "$BYB" Open:1 Closed:3
sed -i '' '1s/v[0-9][0-9]*/v901/' "$B/$BN/CLAUDE.md"; printf 'NOTES_B\n' > "$B/$BN/notes.txt"
echo "2026-01-03T00:00:00Z info card.edit bob" >> "$B/$BN/.log/2026-01-01.log"
G "$B" add -A; G "$B" add -f "$BN/.log"; G "$B" commit -qm "side B"
validate_board "$A" "side A"; validate_board "$B" "side B"

# ---- the merge, in a clone with the driver installed
M="$W/M"; git clone -q "$A" "$M"; G "$M" config user.email m@t; G "$M" config user.name m
if [ "$MODE" != nodriver ]; then
  python3 "$MRG" install "$M" | grep -q 'already carries' || fail "install did not find the committed rule"
fi
G "$M" fetch -q "$B" main
# the step must stop on a content conflict: a non-zero exit whose output carries CONFLICT (git's C-locale text);
# any other failure is named here, with its output, not later at the control
stopdump() { echo "$MOUT" >&2; echo "--- status" >&2; G "$M" status --porcelain >&2 || true; echo "--- unmerged" >&2; G "$M" diff --name-only --diff-filter=U >&2 || true; }
if [ "$MODE" != rebase ]; then
  if MOUT=$(LC_ALL=C G "$M" merge --no-edit FETCH_HEAD 2>&1); then echo "$MOUT" >&2; fail "expected the merge to stop on a rename/rename"; fi
else
  if MOUT=$(LC_ALL=C G "$M" rebase FETCH_HEAD 2>&1); then echo "$MOUT" >&2; fail "expected the rebase to stop on a rename/rename"; fi
fi
grep -qF 'CONFLICT' <<<"$MOUT" || { echo "$MOUT" >&2; fail "the $([ "$MODE" = rebase ] && echo rebase || echo merge) did not stop on a conflict: no CONFLICT in its output"; }
if [ "$MODE" = nodriver ]; then  # control: a clone without the driver gets git's markers
  grep -rIl '<<<<<<<' "$M/$BN" >/dev/null || { stopdump; fail "control: no conflict marker without the driver"; }
fi
OUT=$("$SK/merge/scripts/merge-board.sh" "$M" </dev/null) || { echo "$OUT"; fail "merge-board.sh exited non-zero"; }
echo "$OUT" | grep -q '^Board merge' || { echo "$OUT"; fail "no report paragraph"; }
[ -z "$(G "$M" diff --name-only --diff-filter=U)" ] || fail "unmerged paths left"
if [ "$MODE" != rebase ]; then G "$M" commit -q --no-edit; else GIT_EDITOR=true G "$M" rebase --continue >/dev/null 2>&1 || fail "rebase --continue"; fi
[ -z "$(G "$M" status --porcelain -- "$BN")" ] || { G "$M" status --porcelain; fail "board paths left uncommitted"; }

D="$M/$BN"
if grep -rIl '<<<<<<<\|>>>>>>>' "$D" >/dev/null; then fail "a conflict marker survived"; fi
validate_board "$M" "merged"
for tok in TOKEN_A_RL TOKEN_B_RL TOKEN_A_RT TOKEN_B_RT TOKEN_A_Y1 TOKEN_B_Y1 TOKEN_A_K1 TOKEN_B_K1 TOKEN_B_M2 TOKEN_A_TR1 TOKEN_A_TR2 TOKEN_A_AA TOKEN_B_AA TOKEN_A_D1 \
  '"T1 alpha"' 'T1 beta' A-bytes B-bytes; do grep -rqF -- "$tok" "$D" || fail "lost: $tok"; done
at() { [ -f "$D/$1/$2/index.md" ] || fail "$3: not in $1 ($(cd "$D" && ls -d */"$2" .trash/"$2" 2>/dev/null))"; }
at "$ACTIVE" "$M1" "moved both ways: later lane"; at "$DONE" "$M2" "moved one side, edited other"
at .trash "$TR1" "later trash"; at "$IDEAS" "$TR2" "later edit restores to base lane"; at .trash "$TT" "trashed on both"
at "$IDEAS" "$D1" "deleted vs edited"; at "$IDEAS" "$AA" "added on both"
[ "$(find "$D" -type d -name "$TT" | wc -l | tr -d ' ')" = 1 ] || fail "trashed twice"
[ "$(find "$D" -type d -name "$M1" | wc -l | tr -d ' ')" = 1 ] || fail "M1 in two places"
grep -q '^order: 4000$' "$D/$ACTIVE/$M1/index.md" || fail "M1: later side's order"
grep -q TOKEN_A_TR1 "$D/.trash/$TR1/index.md" || fail "later trash: the trashed card doesn't carry the edit"
grep -q '^title: "T1 beta"$' "$D/$IDEAS/$T1/index.md" || fail "title: later wins"
grep -q 'TOKEN_B_Y1' "$D/$IDEAS/$Y1/index.md" || fail "body: later wins"
grep -q 'TOKEN_B_K1' "$D/$IDEAS/$K1/comments/$KC/index.md" || fail "comment: later wins"
# two differing leases: the later side's claimed, whole, in the 3-line block form (no merge comment: the loop below wants none on LC)
LCL=$(awk 'NR>1 && /^---$/ {exit} /^claimed:/ {c=1; print; next} c && /^[ \t]/ {print; next} c {exit}' "$D/$IDEAS/$LC/index.md")
[ "$LCL" = "$(leaseof "$LSB" 2026-01-03T00:30:00Z)" ] || fail "lease: the later side's claimed must win whole: $LCL"
grep -q "^modified: {at: $TB, by: $BYB}\$" "$D/$IDEAS/$LC/index.md" || fail "lease: the later modified must win"
# a relation merges as a comment does, live or in relations/.trash: the later edit in place, the earlier body in the merge comment
R="$D/$IDEAS/$R1/relations"
grep -q 'TOKEN_B_RL' "$R/$RL/index.md" || fail "relation: later wins"
grep -q 'TOKEN_B_RT' "$R/.trash/$RT/index.md" || fail "trashed relation: later wins"
grep -qF "Relation ${RL:0:8}: kept the later edit" "$D/$IDEAS/$R1"/comments/*/index.md || fail "relation: the merge comment doesn't name the relation"
grep -qF "Relation ${RT:0:8}: kept the later edit" "$D/$IDEAS/$R1"/comments/*/index.md || fail "trashed relation: the merge comment doesn't name it"
[ -z "$(find "$R" -name '*.theirs*')" ] || fail "relation: a file beside it, as if unclassified: $(find "$R" -name '*.theirs*')"
grep -q TOKEN_A_RNA "$R/$RNA/index.md" && grep -q TOKEN_B_RNB "$R/$RNB/index.md" || fail "relation: one added on each side, not both kept"
# a rel or to changed on both sides: the later in place, the earlier value in the merge comment
grep -q '^rel: "supersedes"$' "$R/$RR/index.md" || fail "relation rel: later wins"
grep -qF "Relation ${RR:0:8}: rel: kept \"supersedes\"; the other side's was \"depends-on\"." "$D/$IDEAS/$R1"/comments/*/index.md \
  || fail "relation rel: the losing value is not in the merge comment"
grep -q "^to: \"lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/$T1\"$" "$R/$RTO/index.md" || fail "relation to: later wins"
grep -qF "Relation ${RTO:0:8}: to: kept \"lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/$T1\"; the other side's was \"lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/$Y1\"." \
  "$D/$IDEAS/$R1"/comments/*/index.md || fail "relation to: the losing value is not in the merge comment"
# an `ask` changed on both sides: the later key whole in place (a question is one unit), the earlier key whole in the merge comment
AKF="$D/$IDEAS/$AK/comments/$AKC/index.md"
grep -q '^  for: \[bob, carol\]$' "$AKF" && ! grep -q 'label: C' "$AKF" && grep -q TOKEN_A_AK "$AKF" || fail "ask: the later key must stay whole, the earlier side's body kept"
AKM=$({ grep -l 'session: "merge"' "$D/$IDEAS/$AK"/comments/*/index.md || true; } | head -1)
[ -n "$AKM" ] && grep -qF "Comment ${AKC:0:8}: kept the later ask ($TB, bob); the earlier ($TA, alice) is below." "$AKM" && grep -qF '    - {label: C, text: "Both."}' "$AKM" && grep -q '^  for: anyone$' "$AKM" \
  || fail "ask: the earlier key is not in the merge comment"
# equal stamps on an `ask`: ours stays whole, theirs is the key in the merge comment (in a rebase, ours is B)
OURS=A; [ "$MODE" = rebase ] && OURS=B
if [ "$OURS" = A ]; then KEPT=alice; LOST=bob; else KEPT=bob; LOST=alice; fi
AK2F="$D/$IDEAS/$AK2/comments/$AK2C/index.md"
if [ "$OURS" = A ]; then grep -q '^  for: anyone$' "$AK2F" && grep -q 'label: C' "$AK2F" && grep -q TOKEN_A_AK2 "$AK2F"
else grep -q '^  for: \[bob, carol\]$' "$AK2F" && ! grep -q 'label: C' "$AK2F" && grep -q TOKEN_B_AK2 "$AK2F"; fi || fail "ask, equal stamps: ours must stay whole"
AK2M=$({ grep -l 'session: "merge"' "$D/$IDEAS/$AK2"/comments/*/index.md || true; } | head -1)
[ -n "$AK2M" ] && grep -qF "Comment ${AK2C:0:8}: kept the later ask ($TA, $KEPT); the earlier ($TA, $LOST) is below." "$AK2M" \
  || fail "ask, equal stamps: the line must name both stamps, ours kept ($KEPT) and theirs ($LOST) quoted"
if [ "$OURS" = A ]; then grep -q '^  for: \[bob, carol\]$' "$AK2M" && ! grep -q 'label: C' "$AK2M"; else grep -q '^  for: anyone$' "$AK2M" && grep -qF '    - {label: C, text: "Both."}' "$AK2M"; fi \
  || fail "ask, equal stamps: theirs is not the key in the merge comment"
# an `ask` removed later than it was edited: the comment ends with none, the line says removed, the earlier key whole in the merge comment
AKRF="$D/$IDEAS/$AKR/comments/$AKRC/index.md"
if grep -qE '^ask:|label:' "$AKRF"; then fail "ask removed: the comment must end with no ask"; fi
AKRM=$({ grep -l 'session: "merge"' "$D/$IDEAS/$AKR"/comments/*/index.md || true; } | head -1)
[ -n "$AKRM" ] && grep -qxF -- "- Comment ${AKRC:0:8}: the later edit ($TB, bob) removed the ask; the earlier ask ($TA, alice) is below." "$AKRM" \
  || { [ -z "$AKRM" ] || cat "$AKRM"; fail "ask removed: the merge comment must say the later edit removed the ask, with both stamps"; }
WANTK=$'ask:\n  for: anyone\n  options:\n    - {label: A, text: "Yes."}\n    - {label: B, text: "No."}\n    - {label: C, text: "Both."}\n    - {label: Recap, text: "Explain this in plain terms first"}'
[ "$(sed -n '/^```markdown$/,/^```$/p' "$AKRM" | sed '1d;$d')" = "$WANTK" ] && grep -qxF "The earlier ask, comment ${AKRC:0:8}:" "$AKRM" \
  || { cat "$AKRM"; fail "ask removed: the earlier key is not whole in the merge comment"; }
L=$(sed -n '/^labels:/,/^created:/p' "$D/$IDEAS/$L1/index.md"); for x in '"x"' '"y"' '"z"' '"Low"'; do grep -qF "$x" <<<"$L" || fail "labels: $x missing: $L"; done
if grep -q High <<<"$L"; then fail "priority: earlier value kept: $L"; fi
grep -qF '{text: "y", rank: 2, kind:' <<<"$L" || fail "labels: a whole-number float not written as the heal writes it (2, not 2.0): $L"
grep -q '^order: 200$' "$D/$IDEAS/$S1/index.md" && grep -q 'for: bob' "$D/$IDEAS/$S1/index.md" || fail "state: later wins"
for v in Open Doing Closed; do grep -q "text: \"$v\"" "$D/index.md" || fail "config.labels values: $v"; done
# merged labels and config come back in the compact form: the board's own heal finds no layout repair (H17)
H17=$(python3 "$D/.schema/bin/lanework-heal.py" "$D" | grep ' H17 ' || true); [ -z "$H17" ] || fail "merged keys not in the compact form: $H17"
head -1 "$D/CLAUDE.md" | grep -q 'v901' || fail "guide: higher version wins"
[ "$(sed -n 2p "$D/.log/2026-01-01.log" | cut -c1-10)$(sed -n 4p "$D/.log/2026-01-01.log" | cut -c1-10)" = 2026-01-012026-01-03 ] || fail ".log: union sorted"
grep -q "$OURS-bytes" "$D/$IDEAS/$AT1/attachments/$AT/blob.png" || fail "attachment: ours kept"
[ -f "$D/$IDEAS/$AT1/attachments/$AT/blob.theirs.png" ] || fail "attachment: theirs beside it"
cat "$D/notes.txt" "$D/notes.theirs.txt" | tr '\n' ' ' | grep -q "NOTES_$OURS NOTES_" || fail "unclassified file: ours kept, theirs beside it"
# one merge comment per card that lost something, none elsewhere
want=" $T1 $Y1 $K1 $AT1 $AA $D1 $R1 $AK $AK2 $AKR "
for c in $(cd "$D" && ls -d */*/ .trash/*/ 2>/dev/null | sed 's#/$##'); do
  id=${c##*/}; is_uuid=$(echo "$id" | grep -c '^[0-9a-f-]\{36\}$' || true); [ "$is_uuid" = 1 ] || continue
  n=$({ grep -l 'session: "merge"' "$D/$c"/comments/*/index.md 2>/dev/null || true; } | wc -l | tr -d ' ')
  case "$want" in *" $id "*) [ "$n" = 1 ] || fail "card $c: $n merge comments, want 1" ;; *) [ "$n" = 0 ] || fail "card $c: $n merge comments, want 0" ;; esac
done
grep -q '^\*\*Merged two edits to this card\.\*\*$' "$D/$IDEAS/$Y1"/comments/*/index.md || fail "merge comment line 1"
echo "$OUT"
