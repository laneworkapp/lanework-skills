---
schema: 1
kind: comment
created:  {at: 2026-12-04T09:18:51Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T09:18:51Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Both programs now skip a comment whose session is exactly `merge`, the repro goes quiet, and a real session's comment still fires in both orders. 3 notes.

- **Stance**: adversarial, because the fixer's Phase-1 UNCERTAINTY was not none
- **Round**: 1
- **Card**: [arm-pass warns `unstaked` for a card that carries a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e7a4f835-b5b0-4d53-8518-d0318ad1e43e)
- **Branch**: `card/merge-session` at `2323bcb0`, one commit on merge-base `5571529b`

**Blocking**: none.

**Notes**

1. `skills/watch/scripts/arm-pass.sh` `row()` @ `2323bcb` "session: \*(\"[^\"]\*\"|\x27[^\x27]\*\x27|[^,}|]\*)": awk's leftmost-longest alternation lets the bare branch run on through a joined block-form `by` map. When `session` is not the last key, `ses` reads as `merge"     model: x` or `merge     model: x`, not `merge`. On a throwaway board, a block-form merge comment with `session` before `model` (bare or quoted) still prints `unstaked` from `arm-pass.sh`, while `lint-leases.sh` (which joins lines with a newline) stays silent. The two programs disagree here. The parse quirk predates this branch, and the merge `signer()` and the app both write flow form, so no real writer produces this shape. It becomes a card only if comments can arrive in block form.
2. `tests/smoke.sh` new cases @ `2323bcb`: neither case pins the exact match. A mutant using `ses ~ /^merge/` and `s !~ /^merge/` passes both sections (14 of 14 `lint_leases`, 43 of 43 `arm_pass`). A card signed `session: "merged"` that must still report would kill that mutant. The merge-comment-after-real-session order is also untested in smoke. My probe shows it correct: both programs name the earlier real comment.
3. The fixer record cites raw output at `build/merge-session/before.txt`, `before-arm.txt` and `after.txt`. They are not in the fixer worktree. Its counts match my own runs (below).

**Checked**

- **Correctness vs done-when**: probe board from `mktemp -d`, 18 Active cards, each run on both trees.
  - Branch: `arm` with no `unstaked`, and no lint line, for flow double-quoted, single-quoted, bare and bare-with-trailing-spaces `merge`; block form with `session` last; `session` before `name`; and `{name: merge, kind: agent, session: "merge"}`. Both programs flagged `merged`, `Merge`, a real session, a single-quoted real session, and merge+real in both orders. In both orders the line names the real comment.
  - Base: all of these reported, except the probe I built wrong (rebuilt correctly and included above).
  - The done-when repro prints no `unstaked` and no `worked without a lease`.
- **Project conduct**: a single commit with no board files in it. Paths are staged explicitly. The `skills/` text is telegraphic, and each of the two headers names the exception once. `arming.md` is updated in the same commit. No "assume Y" shapes.
- **Both paths**: both awk programs change. They stay in step on every flow form tested, and on block form with `session` last. Note 1 covers the one place they split.
- **Fail-before**: the fixer's run checks out (lint `no lease: 3`, want 1; `unstaked` printed for both merge-signed cards).
  - OWN RUN agreed: the branch's `tests/smoke.sh` in the scratch worktree at `5571529b`. Both `--only lint_leases` and `--only arm_pass` failed with the card's observable. `lint_leases` named only the real-session card, with `no lease: 3`. `arm_pass` printed `unstaked` for `...a2` ("merge comment, no model").
  - Branch scripts in scratch: `lint_leases` 14 passed, `arm_pass` 43 passed (the fixer reported 57 for the two together).
  - Mutants: removing the lint exclusion fails `lint_leases`. Over-excluding in arm-pass (name `claude`) fails `arm_pass`. The prefix mutant survives (note 2). The scratch worktree was restored to the merge-base and is clean.
- **Test adequacy**: each case sits right after its section's incident-shape case, with matching uuid families and helpers (`llby`/`llto`, `acard`/`acom`), and has its own `ok` line.
- **Blast radius**: the diff touches 5 files, which are the card's 4 named files plus the README Sizes rows named in the START scope. No other churn.
  - `check-sizes.sh`: 61 rows, 0 wrong. `wc -w` gives `arming.md` 1001 and `watch` total 2461, matching the README.
  - `check-refs.sh` passes, and `bash -n` passes on both scripts and on smoke.
- **Population**: fail-before and pass-after counts came with their section totals (14 and 43). Probe population: 18 cards, both trees.
- **No leaks**: a human comment carrying `session: "merge"` prints the same `comment` line at base and on the branch. In both programs the exclusion only clears `ses` or `wk`. The `arm` line is unchanged for every probe card.

**Hypotheses**, written before reading the fixer record ([fixer record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e7a4f835-b5b0-4d53-8518-d0318ad1e43e/342c732e-a00a-4579-80e3-3113d1fa92b2)). 1 of 5 held.

1. The session parse misses quoted, flow or block forms or trailing spaces: partly held. Every flow form and block-form-last works. Block form with `session` mid-map does not in arm-pass (note 1).
2. A prefix or regex match over-excludes `merged`: refuted, since both programs use exact string equality. The tests would not catch a regression to prefix matching, though (note 2).
3. The exclusion leaks to a human comment or changes the `arm` line: refuted.
4. The two programs diverge: refuted for every realistic form. The only split is the block-form shape in note 1.
5. A merge comment masks a real session in one order: refuted. Both orders report the real comment, and with this fix the merge-later order now correctly names the real comment instead of the merge one.
