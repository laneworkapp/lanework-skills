---
schema: 1
kind: card
title: "Bring the skills healer to v10"
order: 1024
created:  {at: 2026-12-02T22:48:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T22:48:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
## Problem

The app's board healer moved to v10 on 2026-12-02 (app main, merge `348e9a2e6`). The skills' own healer, `skills/lanework/scripts/heal-board.py`, is a hand port of v9, so the two now disagree in three places.

## What v10 changed

As reported by the app session, to be read against the app's `HEAL.md` and healer script during the build:

| # | rule | v9 | v10 |
|---|---|---|---|
| 1 | Reserved signer names | `anyone` accepted as `--name` | `anyone`, `board`, `healer`, `shortcuts` and `tracker` are refused, ignoring case and outer spaces, exit 64 |
| 2 | The same record twice | only a byte-identical record counts as already posted | also the same when only the back-quoted name in its final "Run by" line differs |
| 3 | Links | a card folder that is a symbolic link is written through | a lane, card, comment, attachment or relation folder that is a link, or whose real path is outside the board, is skipped with a `skip` line. So is a linked `index.md`, and a linked `comments`, `attachments` or `relations` folder. Never read, never written |

Details of rule 3: the exit code stays 0, the repairs summary is unchanged, and the skip lines repeat on every run. A card whose `comments` folder is a link keeps any repair that would drop a value. A board reached through a link still heals. A skipped lane is left out of the stack fit.

## Proposal

1. Port the three rules to `heal-board.py`, with the app's exact skip reasons and exit codes, and set its `HEAL_VERSION` to 10.
2. Add smoke cases for each rule, built on throwaway boards.
3. Run both healers side by side on those boards, using the app's v10 script, and record the result.
4. Bump the heal stamp in the repo `CLAUDE.md` to v10.
5. Changelog lines for what a user would notice.

Files touched: `skills/lanework/scripts/heal-board.py`, `tests/smoke.sh`, `CLAUDE.md`, `CHANGELOG.md`, and the heal reference under `skills/lanework/references/` if it states any of the three rules.

## Risks

- This board's own healer stays v9 until an app build with v10 opens it. Until then smoke's side-by-side cases, which use the board's healer, do not run. The build's own side-by-side run against the app's script covers the gap.
- Known gap on the app side, the owner's to rule on: the app's built-in heal signs its record without a back-quoted name, so the app and a script can still post two records.

## Done when

- Full smoke green.
- Side-by-side run against the app's v10 healer shows no difference in output or in the files written, on boards covering all three rules.

## Not in scope

The app's built-in heal and its record wording.
