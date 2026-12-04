---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:41:06Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:41:06Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The diff removes the flag and the resolve drop exactly as the card's body and the owner's ruling ask, the three flipped cases fail at the merge-base on the card's observable and pass on the branch, and there are 2 notes.

- **Stance**: adversarial; the diff touches persisted data (a card's `waiting` key on two writer scripts)
- **Round**: 1
- **Card**: [move-card --clear-waiting still works though writing.md says nothing clears it](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/acf5e31b-a1bf-4be2-bde6-58dd77e32c1f)
- **Branch**: `card/clear-waiting` at `66faab04`

**Blocking**: none.

**Notes**

1. `skills/work/references/writing.md:81 @ 66faab04` "`discovery/scripts/settle-question.sh` is the one script that drops it": `work/scripts/post-ask.sh` also deletes an existing `waiting` key (`fm && /^waiting:/ { drop = 1; next }`), though only to write the new ask's `waiting` in its place, so the mark never goes away. Read strictly the sentence is wrong about "drops"; "the one script that clears it" would be exact. Wording only.
2. `CHANGELOG.md:159 @ 66faab04` "Settling a question or resolving a ticket that waits on several people now clears its waiting mark completely": an old entry, correctly untouched, but the next release needs an entry saying a resolved ticket now keeps its waiting mark and `move-card.sh` no longer takes `--clear-waiting`.

**Checked**

- **Correctness vs done-when**: `move-card.sh` has no `--clear-waiting` (flag, `CLEAR`, awk branch, header and usage gone); `resolve-ticket.sh` `restamp()` no longer has the `/^waiting:/` drop and still drops `claimed`; `writing.md` § The ask names `settle-question.sh` as the one script and says it refuses without owner words. All three done-when items met.
  - Removed flag, measured through smoke: `--clear-waiting` exits 2 and the board's whole-tree `shasum` is unchanged (the `unknown argument` branch runs during argument parsing, before any staging or `--comment` post).
  - `restamp()` read, both forms: a flow-form `waiting` line matches no rule and prints as is; a block-form `waiting` after a dropped `claimed` block resets `drop` on its own unindented `waiting:` line, so its continuation lines print. Block form measured by the plan and P5 cases; flow form reasoned from the awk.
  - Callers: no `--clear-waiting` left under `skills/`, `README.md` or `scripts/`; in `tests/` only the new refusal case. No skill doc says resolve drops `waiting` (`plan/references/*`, `plan/templates/lanes.md`, `discovery/SKILL.md` read for it). `start-card.sh`, the only script calling `move-card.sh`, never passed the flag.
  - `settle-question.sh`: no diff under `skills/discovery/`; its own drop and lint unchanged.
- **Project conduct**: one skill commit, no board writes in it; header comments updated with the behavior; the `writing.md` citation uses `<skill>/<dir>/<file>`; README Sizes rows updated to `wc -w`. No "assume Y" shapes.
- **Both paths**: resolve has two writes (the resolved ticket, each unblocked ticket); both share `restamp()` and both are asserted to keep `waiting`. `move-card.sh` has one write path.
- **Fail-before**: OWN RUN agreed with the fixer's report: the branch's `tests/smoke.sh` against the merge-base scripts in the scratch worktree.
  - `board_writes`: exit 1, `--clear-waiting: want exit 2 and nothing written, got 0`.
  - `plan`: exit 1, `resolve/unblock wrong: resolved d90c69db -> Resolved (order 1024)` (the resolved ticket's `waiting` gone).
  - `lease`: exit 1, `plan resolve did not release (S-pa): rc 0`, with the printed card showing no `waiting` key.
  - Pass-after on the branch: `board_writes` 28 passed, `plan` 19 passed, `lease` 64 passed (case 56 is P5).
  - Not vacuous: the plan check compares the `waiting` block before and after (empty fixture refused up front); P5 counts exactly 4 `waiting` lines; the refusal check compares a whole-tree hash and the exit code.
- **Test adequacy**: the flipped assertions sit in the cases they replace, in the same sections, with `ok` lines reworded to match; the spec's "one new case" landed as an extra unblocked-ticket assertion inside the plan case, which covers the body's second verification bullet.
- **Blast radius**: 5 files, matching the card's Files list plus the README Sizes rows (`writing.md` 2,320, `work` total 8,955). `check-sizes.sh`: 61 rows, 0 wrong. `check-refs.sh`: 288 references, 0 missing. `bash -n` clean on both scripts.
- **Population**: sections run were the three the fixer touched (`board_writes` 28 cases, `plan` 19, 64); the full smoke is the lead's gate and was not run here.

**Hypotheses**, written before reading the fixer's evidence and plan comments for detail (their headlines were read with the thread). All 5 refuted.

1. `restamp()`'s `drop` state would now leak into a block-form `waiting` that follows a dropped `claimed` block: refuted, the unindented `waiting:` line resets `drop`.
2. A caller under `skills/` still passes `--clear-waiting` and would now exit 2: refuted by grep.
3. Another skill doc still says resolve clears `waiting`: refuted; only the old CHANGELOG entry does (note 3).
4. The flipped assertions pass vacuously (empty fixture, or `grep -c` under `set -e`): refuted, see Fail-before.
5. Keeping `waiting` on an unblocked ticket hides the mark in `frontier.sh`'s Frontier listing: refuted, its loop (`frontier.sh:41`) marks `(waiting)` in Frontier, Blocked and Working alike, though its header (`frontier.sh:6`) names only Working.
