---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:18:41Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T12:18:41Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The `order` sub-case now fails on the order assertion when the `order()` regex is set back to its pre-fix form, reproduced in the reviewer's own run, and passes on the branch; 1 note.

- **Stance**: adversarial (the lead's brief named an uncertainty to probe: a fail-before made with an uncommitted scratch revert)
- **Round**: 1
- **Card**: [The heal smoke order sub-case passes before the fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5288de-e98a-48d5-a7ff-a7def60484cf)
- **Branch**: `card/batch-2` at `fb1238ca` (this card: `fb1238ca`)

**Blocking**: none.

**Notes**

1. `tests/smoke.sh @ fb1238ca "LD=$(grep -n '^lane Done:'"`: under the file's `set -euo pipefail`, if the dry run has no `lane Done:` line (the template change the card's Risks names), the assignment itself fails and the section exits before the `[ -n "$LD" ]` check prints the dry run. Measured the shell behaviour under `/bin/bash` 3.2: the line after such an assignment never runs. The runner still reports `failed in section lane_actors`, so it is not a false pass, only a quieter failure than the Risks promise. A `|| true` on each assignment would let the message print.

**Checked**

- **Correctness vs done-when**: the sub-case empties Done only for `order`, and asserts the first `lane Proposed:` line comes before the first `lane Done:` line by `grep -n` line number, as the card's Proposal says; `quoted` and `plain` keep their one assertion.
- **Project conduct**: `tests/smoke.sh` only; plain commit message.
- **Both paths**: only the `order` half lacked a fail-before; `quoted` and `plain` already fail without the title fix (card's own reading; not rerun).
- **Fail-before**: OWN RUN, uncertainty (e): in the scratch worktree at the merge-base, the branch `tests/smoke.sh` checked out, `order()`'s regex in `heal-descriptors.py` replaced by `order:\s*(-?[0-9.]+)\s*$` (the replacement checked to hit exactly once), `--only lane_actors`: ok 1 to 16, then `order: want lane Proposed before lane Done (lines '3', '2'):` with `lane Done: fill-body` listed first. The `fill-body` assertion just before it passed (it is checked first). File restored by `cp` from a copy, scratch left clean. Agrees with FIXER RUN (`card4-fail-before.txt`). Without the revert, the same checkout passed ok 17, so the sub-case discriminates on the regex and nothing else.
- **Test adequacy**: inside the existing loop, guarded by `[ "${c%%|*}" = order ]`, in the loop's style.
- **Blast radius**: 5 lines in `tests/smoke.sh`, as planned.
- **Population**: `--only lane_actors` on the branch, 27 passed, 0 failed.

**Hypotheses**, written before reading the fixer's raw output. 1 of 3 held (as a note).

1. The sub-case might still pass with the old regex (Done not emptied, or the order compared by count): refuted, measured red.
2. A missing line under `pipefail` would exit silently: held, Note 1.
3. Emptying Done might break the later `--apply` and `validate`: refuted, the section is green.
