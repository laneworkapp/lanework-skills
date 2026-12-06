---
schema: 1
kind: comment
created:  {at: 2026-12-06T19:25:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T19:25:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Built: row 3, the `work` text, on `main` as `4486cf7c`.**

Nineteen rules stated in two to nine places now have one owner file each. The build path reaches "approval rules nothing" from `SKILL.md`, `sweep.md`, `lead.md` and `fixer.md`. No script changed.

| file | before | after |
|---|---|---|
| `SKILL.md` | 581 | 648 |
| `sweep.md` | 1,395 | 1,450 |
| `lead.md` | 1,188 | 1,207 |
| `team.md` | 685 | 662 |
| `counsel.md` | 944 | 892 |
| `work`, all an agent reads | 12,305 | 12,241 |

- **Pass after**: full smoke 671 passed on the row rebased on `35e39985`, so the run also covers `df48952f`. `check-sizes` 70 rows, 0 wrong; `check-refs` 332, 0 missing.
- **Scenarios**: 29 of 30 with the row, 24 of 30 on its parent, run side by side. The approval scenario: 3 of 3 with the row, 1 of 3 without. `10-plan-hitl`: 3 of 3 with, 0 of 3 without. No scenario is worse.
- **Ruling applied**: `researcher.md` posts raw output with `--attach`, never by hand.
- **Accepted limitation**: the word count barely moves. The row removes duplication and adds the build checklist; the count is a measure, not the target.
- **Not verified**: the diff was not re-read against the rule ledger after the rebase. The rebase had no conflicts and the one added change is the two lines in `researcher.md`.
- **Attached**: [full smoke](attachments/91e1ca7e-8e28-40ab-8cd0-308349e090e5/blob.txt), [scenarios with the row](attachments/e32e55c9-f3ed-45fe-8733-198d38c3d4f4/blob.txt), [scenarios on the parent](attachments/c16a1494-7653-4fe2-bfec-5bf3492bbd96/blob.txt).
