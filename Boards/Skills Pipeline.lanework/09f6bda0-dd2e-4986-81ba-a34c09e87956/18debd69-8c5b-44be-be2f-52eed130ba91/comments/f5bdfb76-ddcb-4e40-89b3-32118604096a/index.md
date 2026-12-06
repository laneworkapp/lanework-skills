---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:26:02Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:26:02Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the timing ask is overtaken and its own default has fired, so it is withdrawn by record; this card stays separate from the guide move and lands first; the body is re-read against this board's v11 healer before Proposed**

- **Approach**:
  - **The ask.** [99a2c8af](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91/99a2c8af-621a-4b8d-9d07-0f16a9e648b4) offered Board or Now and named Board as its default. This board's healer states `lanework-heal v11` on line 2 since today's app update, so Board's condition is met and Now no longer differs from it. The session posts a record withdrawing the ask (default taken: Board, condition met) and strikes the open-call line in the body as `overtaken 2026-12-05`, not `ruled`: nothing was ruled.
  - **Why it cannot wait.** With the board at v11 and the port at v10, `tests/smoke.sh` takes its `ahead of heal-board.py's` branch and skips every side-by-side heal case on this checkout. This card is what turns them back on.
  - **Relation to [80540138](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad).** Separate, this card first. The body links it where it now says no card covers the guide move.
- **Not**:
  - Not a third posting of the ask, and not a new ask with the options reworded: no choice is left in it.
  - Not an agent clear of `waiting`. The one agent clear the skills allow is a ruling given off the board, and there is none. The key stays until the app clears it; the withdrawal record is what tells a later sweep the ask is settled.
  - Not a fold of 80540138 into this card. It sits in Ideas behind the triage gate, and its scope (the guide stamp, about ten files of refusal wording, the `tests/fixtures/app-writes/` re-copy) is a different read-through. Folding would carry untriaged scope through the gate inside a shaped card.
  - Not a re-shape. The proposal's design stands; only its facts about where v11 lives are stale.
- **Split and order**:
  1. The session commits the app-written board files as the app wrote them (`.schema/bin/lanework-heal.py`, `.schema/HEAL.md`, `CLAUDE.md`, `AGENTS.md`, and whatever else of the app's this update touched on this board), as a board-write commit of their own, as `08332a60` did. Until they are on `main`, CI still reads a v10 board healer.
  2. The session posts the withdrawal record and strikes the open call.
  3. One shaper revises the body (the list under Verify), then the proposal check, then Proposed.
  4. 80540138 follows through its own gate. If it is approved while this card is still unbuilt, the two share one landing branch and one smoke run: both edit the stamp sentence in the repo `CLAUDE.md`, the README sizes and `tests/smoke.sh`. This card's commits come first on that branch.
- **Tier**: sonnet for the body revision. It is a bounded list of checks against two files, with no design choice in it.
- **Review**: standard. The proposal check reads the revised body against this record.
- **Verify**: what the shaper re-checks, each against this board's healer and `.schema/HEAL.md` § H21, never against memory of the app source:
  - **The source measured.** `cmp` this board's healer against the app-source copy the three repros ran on. Identical: the measurements stand, say so in one line. Different: rerun the three repros against a copy of the board's healer on a scratch board.
  - **v11 is v10 plus H21 and nothing else.** `git diff` on the board's healer shows three hunks: the rule row, `Doc` reading past the mark with `self.bom`, and `heal_file` noting H21 ahead of `heal_title`. Confirm the body claims no more and no less.
  - **The parse-failure path.** In v11 `mark` is taken before the H21 note, and a rule's `ParseError` deletes from `mark` on. The body says this; confirm the port's proposed order gives the same, and that a marked file `Doc` cannot read is `unreadable: ...` with no H21 line.
  - **Which documents H21 reaches.** HEAL.md names board, lane, card, comment, attachment and relation `index.md`. Confirm the port walks the same set through the same `Doc`, and add one smoke case for a marked comment or attachment `index.md`, with the attachment's `blob` untouched. The body's cases cover only card, board and lane.
  - **The stack.** Confirm v11 has no hold for a marked lane in `heal_stacks`, so dropping the port's `doc.bom` branch is the whole change there.
  - **H21 ordering in the docstring and `writes.md`.** HEAL.md § Order now says H21 runs first; the port's docstring row and the Repairs list say the same.
  - **Stale sentences to rewrite.** What is wrong (`not yet in a released build, so this board's own healer is still v10`); Verification ▸ Where the v11 healer comes from (the board's own copy is the source now, `SMOKE_BOARD_HEALER` is no longer needed locally); Risks ▸ the first bullet (the CI skip is gone once step 1 is on `main`); Out of scope (`No card on this board covers that move yet`); Open calls.
  - **The other two cards.** Re-read where [403b357e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403b357e-6456-4717-890b-4eba2e11832e) and [403c7645](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403c7645-0532-45d0-bc6b-cfcd378104b8) stand and what they changed in `heal-board.py`; correct the Risks line and any function name the Proposal cites that has since moved.
  - **Done-when gains one line**: smoke prints neither the `older than` nor the `ahead of` note, on this checkout with no `SMOKE_BOARD_HEALER` set.
- **Open calls**: none. What remains of the old Now risk is release timing: a skills release cut before the app release reaches users gives them a v11 port that outranks a v10 board healer and heals as v10 plus H21. The shaper keeps that as one Risks line; cutting a release is already an owner step.
- **Back if**:
  - the board's healer differs from the app-source copy in anything beyond H21, or a rerun repro no longer matches the body;
  - the port's walk misses a document kind v11 heals, so parity needs more than the Proposal lists;
  - a human comment lands on the thread choosing Now or Board with a condition attached;
  - 80540138 is triaged in a way that changes this card's Files (for one, the heal stamp moving with the guide stamp).
