---
schema: 1
kind: card
title: "Move the skills to guide v130"
order: 1024
created:  {at: 2026-12-02T21:04:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T21:04:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
## Problem

The app rewrote this board's guide to v130 on 2026-12-02. The repo is stamped for guide v128, so smoke now prints a note and the release script a warning.

The skills already follow v130 in one place: the `ask` key for questions. Nothing else in them has been read against guides v129 and v130, so drift elsewhere is unknown.

## Proposal

Do what the repo's `CLAUDE.md` asks when the guide moves on:

- Read every skill against the v130 guide and fix what disagrees.
- Read `heal-board.py` against the board's `.schema/HEAL.md`. The board's healer is still v9, the version the port is stamped for.
- Re-copy the app-written files in `tests/fixtures/app-writes/` from the board's git history.
- Bump the guide stamp in `CLAUDE.md` to v130.

## Done when

- A list of every difference between guides v128 and v130, each marked fixed or not affecting the skills.
- Full smoke green with no guide note.
- A changelog line starting "Skills now follow guide v130".

## Not in scope

Running the migrate script on any live board.
