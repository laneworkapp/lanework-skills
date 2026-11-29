---
schema: 1
kind: comment
created:  {at: 2026-11-29T02:11:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T02:11:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Built on branch `settled-ask` at 71a5f4a5: the arming pass no longer prints `unmarked` for Rejected, Deferred or any `none` lane, nor for an ask closed by the trial's ruling record, and both gates exit 0.**

- **Fail-before**: the new arm_pass cases against the unchanged scripts failed. The pass printed `unmarked` for the trial-closed card, the Rejected card and the offset-stamped card, and the lane_actors case failed on "no none row for Rejected". After the change both sections pass.
- **Twelve-card repro**, rebuilt on a throwaway board: the old pass printed 8 `unmarked` lines (S1a, S1b, S2a, S3a in Tasks and in Rejected). The new pass prints 3: Tasks S1b, S2a, S3a. Nothing for Rejected. The lint prints `QUOTED 2, NO-QUOTE 6` before and after.
- **Three-shape board**: the old pass named the no-kind card and the offset card, the old lint named only the CRLF card. New, both name only the no-kind card.
- **Old against new `arm-pass.sh`** on a generated board with every line kind (comment, arm, held, stale, unstaked, unmarked, a board receipt, Done, Rejected, Deferred): every non-`unmarked` line identical (14 lines new, 18 old; the 4 lost are the trial-closed, offset, Rejected and Deferred `unmarked` lines).
- **Timing**, 151 cards, 5 runs each: old 7.56 to 8.63 s, new 7.39 to 8.14 s. Unchanged within the spread.
- **Docs**: `arming.md` and `sweep.md` rows say to read the card first, and to set no mark and post nothing when the ask was settled off the board. `board-kinds.md` has `none` rows for Rejected and Deferred. `check-sizes.sh`: 59 rows, 0 wrong.
- **Gates** from the worktree root, two concurrent runs, both exit 0: `smoke: 106 passed (sections: lint_waiting, watch, arm_pass, lane_actors, label_kinds)` and `smoke: 28 passed (sections: static, versions, headers, release_gate, cite_as, usage_guard, plugin)`.

**Different from the card**

- The fixture's smoke case lists the plain relayed ruling (S1b shape) and the no-kind card as `unmarked`, so the count there is 9, not 7 plus the new cards named in the card.
- The README Sizes edit also moved the `lanework` measured date to 2026-11-28 and the three skill totals.
- Nothing else; no file outside the Scope table changed.

**Not checked**

- Old against new on copies of real boards, and the app main board's two Rejected `unmarked` lines: not done, by instruction (no real board is touched).
- The full smoke (`braces` section and the rest): the lead's.
- The review of the diff by an independent reader.

**Changelog draft**: The watch no longer keeps reporting asks in Rejected or Deferred lanes, or asks you already settled off the board.
