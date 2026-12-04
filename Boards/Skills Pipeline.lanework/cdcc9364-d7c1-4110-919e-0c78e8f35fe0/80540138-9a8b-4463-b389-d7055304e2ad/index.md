---
schema: 1
kind: card
title: "Move the skills to guide v131"
order: 3072
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T16:40:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T16:40:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The skills target guide v130. The app's next release brings guide v131 and heal v11, and no card covers moving the skills to them.

## What changes at v131

The guide's only change is the byte-order-mark line in its hard rules: the app now loads an `index.md` that starts with a mark, and its heal strips the mark under rule H21. The board validator still reports the mark. Writers are still told never to add one.

## What the move touches

- The stamps in the repo `CLAUDE.md` (`lanework-agent-guide`), after every skill is read against the new guide.
- Wording that says the app refuses a marked file: `lib.sh` `bom_note`, `lint-stamps.sh`, `lint-ask.sh`, the migrate rules and script, the merge driver, `heal-descriptors.py` `BOM_SKIP`, `work/references/sweep.md`.
- The app-written files in `tests/fixtures/app-writes/`, re-copied from the board's history.

The healer's own move to heal v11 is [heal-board reads through a byte-order mark where the app's healer does not](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91), and stays there.

## When

Not before an app build at guide v131 has opened this board: until then the board's guide is still v130 and smoke has nothing newer to compare against.

## Source

A note from the shaping of [heal-board reads through a byte-order mark where the app's healer does not](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91).
