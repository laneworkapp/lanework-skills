---
schema: 1
kind: card
title: "Boards/ becomes the preferred board folder, ahead of Lanework/"
order: 1024
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-01T03:38:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T04:17:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-01T04:47:28Z
---
Make `Boards/` the preferred folder name for boards, ahead of `Lanework/`. Asked for by the owner in chat, 2026-11-30.

## Today

`skills/lanework/references/finding.md` checks three folder names in order, at the repo root and again at `~/`:

| # | folder | note |
|---|---|---|
| 1 | `Lanework/` | preferred; a new board goes here when none of the three exists |
| 2 | `Boards/` | plain alternative |
| 3 | `Pitlane/` | legacy; found, and a rename to `Lanework/` is offered once |

## The change

| # | folder | note |
|---|---|---|
| 1 | `Boards/` | preferred |
| 2 | `Lanework/` | accepted alternative |
| 3 | `Pitlane/` | legacy; offer to rename |

- The find loop runs `Boards Lanework Pitlane`.
- **New board** goes to the first folder that exists, else `Boards/`.
- The legacy offer moves a `Pitlane/` folder to `Boards/`.
- The same order holds at `~/`, so there is one rule and one loop.

## What it touches

- `skills/lanework/references/finding.md`: the table, the find loop, the new-board line, the legacy offer
- `tests/smoke.sh`, `static` section: the order check now wants `Boards/` before `Lanework/` and the loop `Boards Lanework Pitlane`
- `README.md`: the folder convention paragraph, and the Sizes row if the word count moves
- `CLAUDE.md` of this repo: the discovery board line names `Boards/`

## Verified by

- The `static` order check fails on the old `finding.md` and passes on the new.
- On a scratch repo holding boards under both folders, the find loop lists the `Boards/` ones first.
- `tests/smoke.sh --only static,founding,discovery,plan`, `check-sizes.sh`, `check-refs.sh`, then the full smoke.

## Done when

- `finding.md` names `Boards/` first in the table and the loop, and sends a new board to `Boards/` when no folder exists.
- The legacy offer names `Boards/` as the target.
- No other file under `skills/` names a preferred folder.

## Not included

- No offer to rename an existing `Lanework/` folder: it stays accepted and is found as before.
- `tests/merge-case.sh` keeps its `Lanework/` scratch path: the merge skill does not care about the folder name, and the path keeps the alternative covered.
- The app and the docs site, which state their own convention.
