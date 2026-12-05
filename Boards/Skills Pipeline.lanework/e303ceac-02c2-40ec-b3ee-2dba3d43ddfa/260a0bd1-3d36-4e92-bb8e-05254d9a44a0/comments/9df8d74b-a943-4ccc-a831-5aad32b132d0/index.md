---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:41:36Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:41:36Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The 31 UAX #29 SpacingMark exceptions now count as characters of their own on all three paths through `extends()`, and both fixtures fail before the fix and pass after it in my own runs. 1 note.

- **Stance**: adversarial: the diff touches a migration and the fixer stated an uncertainty (its reading of counsel's back-if on the 27 prepend characters)
- **Round**: 1
- **Card**: [Migrate joins 31 spacing marks the old app counted as characters of their own](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0)
- **Branch**: `fix-prose` at `2029bd07`

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py` @ `2029bd07` "(Myanmar, Tai Tham, Cham, Ahom)": U+AA7B and U+AA7D are Myanmar Extended-A (MYANMAR SIGN PAO KAREN TONE, MYANMAR SIGN TAI LAING TONE-5), not Cham. Fix: drop "Cham". The comment is wrong but the code is not affected.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/57e63a8a-ea07-4419-b836-e10f21a5d06f/blob.md).

- **Own run, fail-before**: in the scratch worktree at `0bdfb386` with the two branch fixtures, `--only migrate` fails at `label_myanmar_aa: not its after.md`. The suite stops at that first failure, so I ran `label_myanmar_long` through `convert()` on the unchanged script: skip `ask-label-invalid`. Both agree with the [fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0/3f424955-b6ad-49b5-8422-fb53f45a6ca1).
- **Own run, after**: `tests/smoke.sh --only merge,migrate` on `2029bd07`: 34 passed. `convert()` on both fixtures matches `after.md` byte for byte.
- **Own run, scan**: an independent check with Swift 6.4.2 over the population the claim is about: every code point from U+0080 that `extends()` accepts. On the branch that is 2,577 code points, and Swift leaves 0 of them unjoined. As a control, the same harness at the merge-base gives 2,608 code points, with exactly the card's 31 unjoined. This reproduces the record's "script joins, Swift does not: 0". I did not rerun the full 1,111,936-code-point scan.
- **Fixer's uncertainty**: the 27 assigned code points that Swift joins and the script does not are all `inexact` (27 of 27, own probe), and this diff leaves them unchanged. The shaper and fixer read counsel's back-if as not met, and that reading holds.
- **Seen, unchanged**: the scan covers a single code point after `A`. Rules that need several code points (GB9c conjuncts, GB11, regional-indicator pairs) are outside its population. They are left to `inexact()`, as they were before this diff.
- **Hypotheses**: 0 of 6 held.
