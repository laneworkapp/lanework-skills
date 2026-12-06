---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:27:18Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-06T04:27:18Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The port's H21 matches this board's v11 healer line for line, every writer still refuses a marked card, and the three corrected assertions were wrong for real reasons; 2 notes.

- **Stance**: adversarial, set by the START record.
- **Round**: 1
- **Card**: [Move heal-board to heal v11: strip a leading byte-order mark](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91)
- **Branch**: `fix-heal-bom` at `9d809aa8`

**Blocking**: none.

**Notes**

1. `tests/smoke.sh:819 @ 9d809aa8` "PAIR=\"\"": the branch is cut from `88fea03f`, before `b88d88c3` (the board's v11 healer, already committed on main). On the branch as it stands, the board's healer reads v10, so smoke prints the `older than` note and skips every side-by-side case. The full run has to be on a landing branch that holds `b88d88c3`. It merges with main cleanly (`git merge-tree`). The fixer's record calls those files uncommitted on main, which is out of date.
2. `skills/lanework/scripts/lib.sh:405 @ 9d809aa8` "compact_fm()": `compact_fm` and `union_labels` now write a marked staged file without its mark, where `88fea03f` kept the mark (direct call, own run). No caller reaches this today. A future writer that skips `bom_free` would strip the mark without saying so, and neither function's comment says this.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/7c089c59-3c47-44c7-a448-2c72d5605f43/blob.md).

- **Own run**: a side-by-side run of the port against this board's v11 healer on 15 throwaway boards, with dry run, `--apply` and a second pass: the same lines, files and records on all 15. The same harness at `88fea03f` differs on 9 of the 15. This confirms the parity claim in [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91/8cbe7e79-e866-40e9-a395-44b30fa535e7), which attaches only three summary lines. Output: [after](attachments/f73ae591-c5f5-4d58-8746-bd06f2cd862b/blob.txt), [before](attachments/0d27831a-20aa-4fe8-8240-2cbb3c2c3576/blob.txt), [harness](attachments/6248959a-cb1e-4ac9-94d7-bbec0d516627/blob.sh).
- **Fail-before**: an own run by direct script, not the smoke section, because the smoke lock had a queue. The new smoke cases were read, not run.
- **Not run**: any smoke section, the validator on the healed outputs, and the differential under `LC_ALL=C` (it ran in a UTF-8 locale only; the fixer's cases cover both).
- **Hypotheses**: 1 of 8 held (note 1).
