---
schema: 1
kind: comment
created:  {at: 2026-12-01T04:36:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-01T04:36:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** The five changes match guide v127 and every gate is green; no blocking findings, 3 notes.

- **Stance**: standard, re-measured
- **Round**: 1
- **Card**: [Guide v127: background is retired, the icon colour draws the edge](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/60c0cfae-ec71-42b2-aed4-16bc0d17a8a4)
- **Branch**: `guide-127` at `05c539972315401df7710cd4a6e9bae76bd418cd`

**Blocking**

none.

**Notes**

1. `tests/import-case.py:45` lists `background` among the known card keys. It is the import checker's key set, and the board schema (`card.json`, `lane.json`) still carries `background`. No skill writes it, so nothing contradicts v127. Leave it, or file a card if the owner wants the checker to stop accepting the key.
2. `tests/fixtures/app-writes/README.md`: "no app lane rewrite, card move or retitle" is true of the unstamped app form. Owner moves in that range (for example `406c15b1` to Proposed, then to Active) sit inside agent commits whose `modified` was restamped by the agent, so the app's own unstamped shape cannot be seen there. The conclusion (nothing to re-copy) holds. The wording could say "no unstamped card move".
3. The pipeline, design-loop, plan and discovery lane templates carry `color` on lane icons, so under v126 each lane now draws a top band in that colour. That follows from the guide and the existing "owner palette as written" rule in `lanework/references/writes.md`. Nothing to change; worth knowing when the founded boards are next seen in the app.

**Checked**

- **Correctness vs done-when**: all three done-when items hold.
  - No file under `skills/` tells an agent to write `background`. `grep -rn 'background:'` over `skills/` and `tests/` finds nothing. Every other `background` hit is prose (a background timer, a background job, background notifications, a background process in a comment).
  - The stamp reads `lanework-agent-guide v127`; the first line of the main checkout's board guide says v127.
  - The fixture README states what the v127 re-copy found.
- **Guide diff (v125 to v127), read from the app repo**: only `background` and icon-edge text moved. The icon `color` also draws a card's left stripe and a lane's top band. `background` is retired at every level, never written, left as written. Also changed: the Colors and icons palette sentence now says "works as an icon `color`" instead of "in either field". Nothing else.
- **Full read against the guide**: 99 files under `skills/` on the branch (lanework 20, work 27, discovery 19, plan 16, watch 6, import 4, merge 4, heal 3). I covered them with targeted searches (`background`, stripe, edge, tint, colour, palette, icon) plus a read of every hit's surrounding text. I did not read all 99 files line by line. Nothing contradicts v127; the hits that remain are the new `writes.md` clause, the lane-template icon tints, `heal-board.py`'s flat `icon`/`iconColor` fold (guide-independent), and unrelated prose.
- **`writes.md` clause**: "it also draws the card's or lane's edge. Never write `background`." matches the guide's "drawing the item's edge: a card's left stripe, a lane's top band" and "Write `icon.color`, never `background`". It is telegraphic, one sentence plus a three-word one, with no ambiguity.
- **`founding.md`**: the key list is now (board, lane, `config`, `icon`, `group`, `filter`). I read it against the guide's § Frontmatter and `.schema/board.json` and `lane.json`. `background` is dropped and nothing else is missing.
- **Stamp and versions**:
  - Repo `CLAUDE.md` v127; no guide version string under `skills/` (smoke `versions` section passes, 5 of 5).
  - `HEAL_VERSION = 9` in `heal-board.py`; line 2 of the board healer reads `lanework-heal v9`; `.schema/VERSION` reads `lanework-schema v1`.
- **Fixture README claims**:
  - Commit count: 36 board commits from `cf77db7a` to the branch base `0055e418`; 38 on `main` now, the two extra being fixer records on this card and `26889d6c`.
  - `c6da87dc`, `0ad4efc1` and `1e95a302` each add one owner comment of the `comment-posted.md` shape (quoted human stamp, `modified: {at: …}` with no `by`).
  - In the whole range, no card index carries an added unstamped `modified`, and no lane `index.md` changed. The only board-level `index.md` change is `244496e0` (label list), an agent write.
- **Gates, in the worktree**:
  - `tests/smoke.sh --only static,founding,merge,heal_board,heal_descriptors,versions`: 60 passed. The printed `failures 3 over 3 of 42 documents` is the validator output inside a deliberate merge-collision case, which then passes.
  - `tests/check-sizes.sh`: 59 rows, 0 wrong. The README rows (`lanework` 5,979, `founding.md` 467, `writes.md` 2,542) agree.
  - `tests/check-refs.sh`: 270 references, 0 missing.
  - The newer-guide note: I read the `versions` section output (my first run's tail was cut). It printed no note, as expected with stamp and guide both at v127.
- **Project conduct**: the diff has no absolute path, user name, host name or email. It touches 5 files, all named by the card; no churn. No board file is in the diff.
- **Both paths**: the lane and card edge both get the clause, and `background` is retired at every level; `founding.md` covers the board and lane keys, `writes.md` the icon rule.
- **Fail-before**: not applicable, a docs-only change with no new script behavior.
- **Test adequacy**: no new script behavior, so no new case is needed. The existing `versions` case guards the stamp.
- **Blast radius**: five files, matching the card's change list. The card's "full smoke" gate was not run by me, by instruction.
- **Population**: the commit range was measured as 36 at the base and 38 on `main`, both counted above.
