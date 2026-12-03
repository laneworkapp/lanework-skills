---
schema: 1
kind: card
title: "Bring the skills healer to v10"
order: 1024
created:  {at: 2026-12-02T22:48:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-03T02:25:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-03T02:55:36Z
---
## Problem

The app's board healer moved to v10 on 2026-12-02 (app main, merge `348e9a2e6`). The skills' own healer, `skills/lanework/scripts/heal-board.py`, is a hand port of v9, so the two now disagree in two places.

## What v10 changed

Read from the app's healer script and `HEAL.md` at that commit, against the v9 script.

| # | rule | v10 | the port today |
|---|---|---|---|
| 1 | Reserved signer names | `anyone` joins `board`, `healer`, `shortcuts` and `tracker`: refused ignoring case and outer spaces, exit 64 | already done, nothing to port |
| 2 | The same record twice | a record counts as already posted when it is byte-identical, or differs only in the back-quoted name on its final "Run by" line | missing: only a byte-identical record counts, so a heal begun by the app's script and finished by the port posts a second record |
| 3 | Never through a link | see below | missing: the port follows every link and writes through one |

Rule 3 in full:

- **Skipped**: any folder named like an id that is a symbolic link, wherever it points, a dangling one included. Also any such folder whose real path is outside the board, a linked `index.md`, and a linked `comments`, `attachments` or `relations` folder. Never read, never written.
- **Reported**: one `skip <path>: <why>` line each, on every run. The two reasons are "a symbolic link, never followed: left as written" and "its real path is outside the board, never followed: left as written".
- **Card with a linked `comments` folder**: when a repair on it would drop a value, all of that file's repairs are dropped and the file is left as written, with its own skip line. No record can be written for it.
- **Guard**: posting a record through a link exits 1 with "a record would be written through a link".
- **Unchanged**: exit code 0 and the repairs summary. A board reached through a link still heals. A skipped lane is left out of the stack fit. A link whose name is not an id is still ignored silently.

## Proposal

1. Port rules 2 and 3 to `heal-board.py`, with the app's exact messages and exit codes, and set `HEAL_VERSION` to 10. About 100 lines.
2. Check that the port's own signature write after `--apply`, and `heal-descriptors.py`, never write through a link. Fix either if it does.
3. Add smoke cases mirroring the app's healer tests for both rules, plus a linked `relations` folder, a linked lane `attachments` folder, a linked board `index.md`, a dangling link and a linked lane left out of the stack fit.
4. State the link rule in `lanework/references/writes.md` § Healing, in a sentence or two.
5. Bump the heal stamp in the repo `CLAUDE.md` to v10.
6. Changelog lines for what a user would notice.

Files touched: `skills/lanework/scripts/heal-board.py`, `skills/lanework/references/writes.md`, `tests/smoke.sh`, `CLAUDE.md`, `CHANGELOG.md`, `README.md` word counts, and `skills/lanework/scripts/heal-descriptors.py` only if step 2 finds a write through a link.

## Risks

- **Side-by-side coverage**: this board's own healer stays v9 until an app build with v10 opens it. Until then smoke skips its side-by-side cases and says so. The build covers the gap by running smoke once with the app's v10 script as the board healer. No copy of that script is committed, because app-written fixtures come only from this board's history.
- **The lints follow links on purpose**: the lint scripts read through linked boards and lanes, and that stays. Only the healer changes.
- **Known gap on the app side**, the owner's to rule on there: the app's built-in heal signs its record with no back-quoted name, so the app and a script can still post two records.

## Done when

- Full smoke green.
- One smoke run with the app's v10 healer as the board healer: the side-by-side cases run and pass.
- The new cases cover every item in step 3.

## Not in scope

- The app's built-in heal and its record wording.
- How the lint scripts treat links.

## Recommendation

Approve as written. Port now and do not wait for the app to refresh this board's healer. It would ship in 0.14.0 with the guide v130 move.
