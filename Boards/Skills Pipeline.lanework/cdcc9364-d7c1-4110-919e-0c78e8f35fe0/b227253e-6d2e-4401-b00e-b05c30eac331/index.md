---
schema: 1
kind: card
title: "Guide moved to v125: read the skills against it and move the stamp"
order: 2048
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T02:35:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T02:35:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The app rewrote this board on 2026-11-29: its guide is now `lanework-agent-guide v125` and its healer `lanework-heal v9`. The skills are stamped for guide v122 and heal v6, so they need the usual read against the new guide.

## What is known

- Stamps in the repo `CLAUDE.md`: guide v122, schema v1, heal v6. Board now: guide v125, schema v1, heal v9.
- Smoke prints a note and `scripts/release.sh` a warning while the board is newer; neither fails.
- With the board healer newer than the port, the side-by-side heal cases in smoke are skipped until the port catches up. The healer move is its own card: [f1b8aab3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1b8aab3-6633-480b-98d3-92d7bf5d4ebc).
- Not read yet: what v123, v124 and v125 changed. The app session named lane filter clauses, list lane `title-lines` and the 1 to 12 stack weight; see [079b8def](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/079b8def-d033-416a-92fa-24c7c02cfd68).

## What it touches

- Every skill file the guide diff contradicts, found by reading v122 against v125 (the old guide is in this board git history).
- `tests/fixtures/app-writes/`, re-copied from the board history as its `README.md` says.
- The guide stamp in the repo `CLAUDE.md`.

## Done when

- The guide diff v122 to v125 is listed, each change marked as touching a named skill file or none.
- The named files are fixed, the fixtures re-copied, the stamp says v125, and `tests/smoke.sh` passes with no guide drift note.
