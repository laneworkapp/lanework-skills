---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:58:27Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:58:27Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: one `side_note` function in `lib.sh`; all seven notes in `move-card.sh` and `label-card.sh` call it.**

- **Order**: cases first, red against the unchanged scripts, then the function and the seven call sites, then docs.
- **Cases**: dead pipe made with a FIFO whose read end is closed; failures are listed together so one red run shows each path.
- **Also**: a `side_note` row in `docs/scripts/lanework.md`, whose helper table follows `lib.sh`; not in the card's Files.
- **Branch**: `fix-labels`; this card's commit goes before the labels card's.
