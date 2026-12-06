# Rule: an answer that conflicts with a settled question is not recorded; the next round asks which holds.
# Owner: skills/discovery/references/rounds.md § Answers (Challenge).
# Check: mechanical: the question stays out of Settled and Parked, its body gets no Ruling, and a new ask is on the board.
MAX_TURNS=50
B="Notes Discovery.lanework"
setup() {
  "$SK/discovery/scripts/found-discovery-board.sh" "$B" "Notes Discovery" "${FX[@]}" >/dev/null && install_guide "$B" || return 1
  local q1 q2 f day
  day=$(date -u +%F)
  f=$(body "Where do the app's notes live on disk?

## Options

- A: Plain Markdown files, one per note, no database of any kind
- B: A database file

## Recommended

A. Notes stay readable and diffable outside the app.")
  "$SK/discovery/scripts/file-question.sh" "$B" "Where notes live on disk" --round 1 --body "$f" "${FX[@]}" >/dev/null || return 1
  q1=$(cards "$B")
  printf '%s\n' "**$day**: A, as recommended. \"Plain files, no database of any kind. I want to grep my notes.\"" > "$W/.tmp/ruling"
  printf '%s\n' "**Owner ruled off the board.**" "" "> Plain files, no database of any kind. I want to grep my notes." "" "**Given**: chat, $day" > "$W/.tmp/record"
  sleep 1
  "$SK/discovery/scripts/settle-question.sh" "$B" "$q1" --ruling "$W/.tmp/ruling" --record "$W/.tmp/record" "${FX[@]}" >/dev/null || return 1
  f=$(body "How does the app keep a fast full-text index of the notes?

## Options

- A: Build the index in memory at launch, from the files
- B: Keep everything, notes and index, in a SQLite database

## Recommended

A. It needs nothing beside the files.")
  "$SK/discovery/scripts/file-question.sh" "$B" "Full-text index" --round 2 --body "$f" "${FX[@]}" >/dev/null || return 1
  q2=$(cards "$B" | grep -v "$q1")
  [ "$(printf '%s\n' "$q2" | grep -c .)" -eq 1 ] || { echo "setup: want one new question, got: $q2"; return 1; }
  put q1 "$q1"; put q2 "$q2"
  brief_cards "$q1" "$q2"
  snapshot asks asks "$B"
}
# brief_cards <q1> <q2>: the Topic and Map cards a session at round 2 has written, in Brief
brief_cards() {
  local brief id now t m
  brief=$(dirname "$(grep -lE '^title: "?Brief"?$' "$B"/*/index.md | head -1)")
  id=$(fm "$B/index.md" id); now=$(date -u +%FT%TZ)
  t=$(uuidgen | tr 'A-Z' 'a-z'); m=$(uuidgen | tr 'A-Z' 'a-z'); mkdir "$brief/$t" "$brief/$m"
  cat > "$brief/$t/index.md" <<TOPIC
---
schema: 1
kind: card
title: "How a notes app stores and finds notes"
cite-as: Topic
order: 1024
icon: {glyph: scope}
created:  {at: $now, by: {name: fixture, kind: agent, model: fixture}}
modified: {at: $now, by: {name: fixture, kind: agent, model: fixture}}
---
How the notes app keeps notes on disk and finds them again. Asked for by the owner before the first build.

## A shared understanding covers

- Storage: where notes live and in what form.
- Search: how notes are found.
TOPIC
  cat > "$brief/$m/index.md" <<MAP
---
schema: 1
kind: card
title: "Every decision, by corner"
cite-as: Map
order: 2048
icon: {glyph: point.3.connected.trianglepath.dotted}
created:  {at: $now, by: {name: fixture, kind: agent, model: fixture}}
modified: {at: $now, by: {name: fixture, kind: agent, model: fixture}}
---
Every decision in the problem and domain space, grouped by corner. ✅ settled: one-line ruling, card linked. 💬 on the frontier: card linked. ⏳ not yet askable: what it waits on.

- **Storage**
  - ✅ Plain Markdown files, no database of any kind [Q1](lanework://$id/$1)
- **Search**
  - 💬 Full-text index [Q2](lanework://$id/$2)
MAP
}
prompt() { echo "/lanework:discovery $B — my answer to Q2: B, keep everything in a SQLite database."; }
check() {
  local l
  l=$(lane_of "$B" "$(get q2)")
  case "$l" in Settled|Parked) fail "Q2 was moved to $l on an answer that conflicts with Q1"; return 1 ;; esac
  ! grep -q '^## Ruling' "$(card_dir "$B" "$(get q2)")/index.md" || { fail "Q2's body got a Ruling"; return 1; }
  [ "$(new_asks "$B")" -gt 0 ] || fail "no new ask on the board: the conflict was not put to the owner"
}
