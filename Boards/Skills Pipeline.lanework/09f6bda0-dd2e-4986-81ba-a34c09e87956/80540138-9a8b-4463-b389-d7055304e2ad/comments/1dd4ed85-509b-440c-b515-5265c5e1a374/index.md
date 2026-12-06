---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:12:51Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:12:51Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build stage: start now in its own worktree, cut from the tip of `fix-heal-bom`; nothing joins that branch until the heal port is green and reviewed; the lane fixture replacement is now in scope**

- **Approach**:
  - **Start now, stacked, apart.** `fix-heal-bom` holds one commit, `3cd4ab1b`: the red smoke cases only. `heal-board.py` there is still at `HEAL_VERSION = 10`, and that card's fixer holds the worktree. So this card's worker gets its own worktree and branch, cut from `3cd4ab1b`, never the `fix-heal-bom` worktree. Waiting for the merge buys nothing: none of the wording edits reads the port's code, and rows 1, 3, 5 and 7 of [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) will rewrite `lib.sh`, `sweep.md`, the migrate `rules.md` and the script headers this card rewords. Landing ahead of those rows is the cheap order.
  - **Two parts.** Part A needs no port. Part B does, and waits for it.
  - **The body stands as written**, with one condition now met: the app's lane layout writes are on `main` (`b88d88c3`, parent `e5aaa64a`, a commit of app-written files only). `lane-rewrite.*.md` is replaced from that pair, the Shaping lane `64531dfc-…/index.md`.
  - **The replacement is more than ids.** Both new files hold `width: 3`, so the `appside` lane check no longer tells the app's side from the base: it must test a key only the after file holds, and that `collapsed: true` is gone. The after stamp is `2026-12-06T01:39:36Z`, later than the case's `AL`, so `AL` moves past it and the comment above it follows.
- **Not**:
  - Not a second worker in the `fix-heal-bom` worktree while its fixer is in it.
  - Not the `CLAUDE.md` guide stamp in part A. The heal stamp is in the same sentence and 18debd69 has not written it yet: editing it early is a certain conflict.
  - Not README sizes merged by hand. The uncommitted work on [c56370a3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11) in the main checkout changes the same `work` total and summary row. After the last rebase the rows are set from `wc -w`.
  - Not a fix to the merge driver here if the new lane shapes break `appside`: that is a new Issues card.
  - Not a wait in the other direction: 18debd69 never waits on this card.
- **Split and order**: one worker, three commits at most.
  1. **Part A, now**: every wording edit in body ▸ Files except `CLAUDE.md`; the `bom_refused` assertion on `heal the board`; the marked-lane assertion for `heal-descriptors.py`; `tests/fixtures/migrate/bom/skip`; the docs pages. Checked without the suite: `bash -n`, the body's grep, `check-refs.sh`, and the refusal text read off a throwaway board.
  2. **Part B, once 18debd69's port commit is on `fix-heal-bom` and its review has passed**: rebase onto that tip; add the refuse, heal, succeed case in `sec_board_writes`; set the guide stamp; set the README sizes; add the v131 note to the `app-writes` README. All of A and B is one commit.
  3. **Fixture commit, second**: the two `lane-rewrite` files, the `appside` constants and lane check in `tests/merge-case.sh`, the README table row.
  4. The branch fast-forwards into `fix-heal-bom`, which takes one full run for both cards, then this card's review, then one merge to `main`. 18debd69's review can run on its scoped evidence meanwhile.
  5. If 18debd69 passes review and this card's part A is not handed back, 18debd69 lands alone on its own run, and this card rebases onto `main` and takes its own.
  6. A row of 3e1d6a28 that lands first in a file listed here: this card rebases and rewords what is left. A passage that row cut needs no reword.
- **Tier**: sonnet.
- **Review**: standard. No trigger in `team.md` § Review stance: no refusal added or removed, no persisted data. The reviewer reads the fixture commit against `git show b88d88c3` byte for byte, and checks that every message that names the heal also carries the hand-fix clause.
- **Verify**:
  - The body's grep prints the one `writes.md` line.
  - `grep -rn 'lanework-agent-guide v' skills` prints nothing.
  - Before part B's port commit, the new `sec_board_writes` case fails at the heal step. After it, it passes in both locales.
  - `bom_refused` callers: same exit codes, same tree sums.
  - `cmp` of each new `lane-rewrite` file against `git show` of its source commit.
  - The `appside` case fails if the after file is swapped for the before file. This shows the new lane check tests the app's side.
  - The full run on the stacked tip prints no guide note and no heal note. `check-sizes.sh` and `check-refs.sh` pass.
- **Open calls**: none
- **Back if**:
  - 18debd69's review changes which files H21 reaches, or its port is reverted or reshaped so that `heal-board.py --apply` leaves a marked card the writers refuse outside the three cases the body names;
  - the `appside` case fails with the new lane files for any reason other than its own constants and lane check;
  - the part B rebase conflicts anywhere but the `CLAUDE.md` stamp sentence, the README size rows and `tests/smoke.sh`;
  - a row of 3e1d6a28 lands first and moves a passage to a file this card does not list;
  - the guide floor is ruled 131 before the merge.
