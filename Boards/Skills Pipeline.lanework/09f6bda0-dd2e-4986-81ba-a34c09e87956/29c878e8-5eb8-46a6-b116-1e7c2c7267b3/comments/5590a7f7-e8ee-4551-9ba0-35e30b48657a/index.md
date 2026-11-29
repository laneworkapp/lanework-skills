---
schema: 1
kind: comment
in-reply-to: 91eca9dc-def4-4e40-99bc-228dd0d19ded
created:  {at: 2026-11-29T00:10:59Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T00:10:59Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: a lane being deleted by hand, uncommitted, has its card moved to the trash when an older commit once deleted the same lane path. 7 notes.

- **Stance**: adversarial (the brief: data loss, and the pass now changing boards git merged cleanly)
- **Round**: 1
- **Card**: [Merge: a card added to a lane the other side removed stays hidden](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29c878e8-5eb8-46a6-b116-1e7c2c7267b3)
- **Branch**: `lane-added` at `d2d75c63` (read off the branch), merge-base `2e5855a0`

All runs are on throwaway repos built with the head of `tests/merge-case.sh` (base board, clones A and B, driver installed), plus probe cases, old code = `2e5855a0`, new = `d2d75c63`, each from `git archive` into scratch. No board in this repo was touched.

**Blocking**

1. `skills/merge/scripts/lanework-merge.py:995 @ d2d75c63` "`'--diff-filter=D', *hist`": `lane_deleted` asks whether any commit ever deleted the lane's `index.md`, not whether the latest change to that path is a delete. Scenario (measured, probe f3b): a lane is deleted and committed, then re-created with the same uuid (a `git revert` does this) and a card F2 is committed into it; later a person runs `git rm` on the lane's `index.md` only, staged and not committed. No operation is in progress. New: "Placed out of a deleted lane: "F2" to the trash: its lane was deleted. Staged, not committed: commit it. Other changes were already staged (1 path)...". F2 is moved to `.trash/`, restamped by the merge signer, and gets the comment "Its lane was deleted on the other side". Old: "nothing to resolve", tree unchanged. That is the case decision 1's commit condition exists for ("keeps the pass away from ... a lane a person is deleting by hand and has not committed"), and it moves a card on a board the pass should leave alone. Fix: count the lane as deleted only when the latest commit that adds or deletes the path is a delete, e.g. `git log -1 --format=%H --name-status --no-renames --diff-filter=AD <hist> -- <path>`, and require status `D`. Measured on a scratch copy: with that change, f3b leaves the card alone, f1 to f3 and f5 are unchanged, f4 still places the card, and `merge-case.sh laneadd` exits 0. Add f3b, f1 (a lane folder that never had an `index.md`) and an uncommitted hand delete to `laneadd` as negative rows. Today no row guards them (Note 1).

**Notes**

1. Test adequacy (measured): two mutations of the guards survive `laneadd` with exit 0. `lane_deleted` returning `'HEAD'` when no commit deleted the lane (so a lane that never had an `index.md` would be acted on) survives, and so does dropping its `tracked(repo, p)` check. Probes f1, f2a and f2b show the code itself behaves today, but nothing in smoke would catch a regression. The four behaviour mutations went red: `earlier_place` always None ("XM is not back in Ideas"), no restamp on arrival ("N: not restamped"), no lane prune in `place_gone` ("a folder is left for the deleted lane APPROVED"), and `keep_beside` a no-op ("not kept as index.local.md").
2. `lanework-merge.py:1317 @ d2d75c63` "`commit the move first`": the two-homes case leaves the card hidden. The report says "Not re-homed: 50efd6d7 (git and the disk disagree on where the card is: commit the move first)", and the board fails validation with exit 1 (measured, c9: an untracked copy of N's `index.md` in Ideas; c8: a hand-made `.trash/N/index.md`). The exit is honest and nothing is lost: every file was untouched. But the card is named only by a uuid prefix, not its title, the report never says the card is still hidden in a deleted lane, and committing does not help. That second `index.md` is exactly the decision-3 hand-made file when it sits at `.trash/<card>`. So in the git-finished path, keep-beside never runs for `index.md`, and the card stays hidden. This is within the frozen spec (decision 1, two homes), but the wording deserves a follow-up: name the title, say the card is still hidden, and name both folders.
3. `lanework-merge.py:1049 @ d2d75c63` "`if os.path.exists(os.path.join(repo, q)):`": when a placement has a file already at the destination, that file is skipped and the source file stays. Case k3 (measured): X goes back to live Ideas, and a person's untracked file sits at `Ideas/X/comments/<Q>/index.md`. The person's file survives, the tracked comment stays in the deleted lane's folder, and the result is `duplicate-identity`, "FAILS validation", exit 1. Case k2 (measured): a same-bytes copy sits at `.trash/N/comments/<NC>`. The tracked source stays in the deleted lane, and validation fails with exit 1 on every rerun. No text is lost in either case, but the report says nothing about why. `rules.md:81` says "Same bytes or same `created` ... → overwritten", which holds in `process_card` but not in `place_gone`, where the file is skipped and the source is left behind.
4. Whole board deleted on one side, a card added to one of its lanes on the other (measured, d1). New: the card is moved into the deleted board's `.trash/`, restamped, a merge comment is written, and the report says "Placed out of a deleted lane: "N new" to the trash ... Acme Pipeline.lanework has no validator." Old: "nothing to resolve". No loss, but this is churn inside a board that no longer exists. Suggest requiring the board's `index.md` on disk before placing.
5. A lane deleted long ago with a card later committed into its folder (measured, f4): the card goes to the trash on the next no-op run, restamped, with "Its lane was deleted on the other side". That is the Risks section's intent. The comment's "on the other side" is wrong when no merge was involved.
6. Performance (measured): a no-op pass on a repo of 301 commits with a 300-card board and no deleted lane takes 0.49 / 0.46 / 0.50 s old against 0.57 / 0.54 / 0.84 s new. The report is identical and the status stays clean.
7. Changelog sentence is present in the fixer's record. The closing record must carry it (Done-when 12).

**Checked**

- **Context**: card read whole (Decided 1 to 3, Scope, Risks, Done when), then the diff, then fixer record `91eca9dc`. Its "Different from the card" list:
  - Hand-made `index.md` at the trash path of a helper-moved card → two homes, not moved: within decision 1 as written, but see Note 2 (the card stays hidden).
  - Rules placed in Limits and under Pass: acceptable, since there was no overwrite entry and no Report section to replace.
  - NT restamped and commented as a trash arrival: consistent with decision 1 ("a trash arrival no tree had in `.trash/`") and with `process_card` for `.trash/<lane>/<card>`: acceptable.
  - Untracked card-folder files move with the card: decision 1 asks for this.
  - The "the lane folder `<name>`" fallback: matches decision 2's path relative to the board.
  - None is a scope change.
- **Correctness vs done-when** (measured, own probes):
  - added card N → `.trash/N`, restamped `session: "merge"`, one merge comment: merge HEAD=A (c1), merge HEAD=B (c2), `merge --no-commit` (c3), rebase B onto A (c4), rebase A onto B (c5), cherry-pick A's delete onto B (c6), cherry-pick B's add onto A (c7). All placed, `index-less identity folders 0`.
  - moved X back to live Ideas, not restamped: c1 to c7.
  - card whose earlier lane is itself deleted (X2 Done→Approved, Done removed on B, Approved on A): to the trash, restamped, one comment (c10).
  - rebase stopped partway on K with N placed during the stop, then `--continue` and a second run: both directions (c11, c12) end with N in the trash with one merge comment, K holding both edits, status clean, 0 index-less.
  - no-op report: "Placed out of a deleted lane: ... Staged, not committed: commit it." (c1, c2).
  - untracked draft in the card folder and a `scratch.txt` moved with N, byte for byte. An untracked `draft.txt` in the lane folder stays, named "Left on disk: the deleted lane "Approved" ...", exit 0 apart from my fixture's own invalid draft (c1).
  - several boards, one nested at `Sub/Dir/Nested.lanework`: only the nested board's card placed. The two other boards are hash-identical (f5).
- **Data loss** (measured): keep-beside in the helper path (k1). The hand-made comment became `index.local2.md` beside an existing `index.local.md` (kept). A hand-made `note.txt` became `note.local2.txt` beside an existing `note.local.txt` (kept). The card's own files are in place, and the report names both. The two-homes cases (c8, c9) left every file untouched. No case lost a byte.
- **Idempotence** (measured): file hashes plus `git ls-files -s` are identical across second and third runs in c1, c2, c8 and f5, and in every `laneadd` phase (its own check).
- **Old against new, no deleted lane** (measured): n1 (a merge stopped on K): stdout identical with timestamps stripped, same exit, same index paths; the only tree difference is the random uuid of the merge comment. n2 (no-op on a clean board): stdout, exit and tree identical. A lane folder that never had an `index.md` (f1), a lane being deleted by hand with `rm` and with `git rm --cached` (f2a, f2b), and a lane re-created with the same uuid (f3): identical. f3b differs: Blocking 1.
- **Project conduct**: `rules.md` adds one Placement row, one Pass sub-bullet and one Limits entry, each rule once, telegraphic. `SKILL.md` step 2 extended, not appended. Citations resolve (`cite_as` and `check-refs` green). Nothing about this repo's process under `skills/`. Separate commit, no board writes in it. No "assume Y" shapes.
- **Both paths**: merge, stopped merge, rebase both ways, cherry-pick both ways: all measured above. The fixer's "Not checked" items (rebase B onto A, cherry-pick of A's delete onto B, stopped rebase, two homes, non-`index.md` keep-beside, `.local2`) are now each measured.
- **Fail-before**: OWN RUN agreed. The branch's `tests/merge-case.sh` run against `2e5855a0` skills fails with "merge: N is not in .trash/ (./<Approved>/<N>)", the card's observable.
- **Test adequacy**: `laneadd` is named and listed like its neighbours (beside `lanegone` in `smoke.sh`). It has no negative rows: Note 1.
- **Blast radius**: diff = `lanework-merge.py` (+216/−42), `rules.md`, `SKILL.md`, `README.md` sizes, `merge-case.sh`, `smoke.sh`, as the Scope table expects. No unexplained churn.
- **Population**:
  - gates on the worktree, concurrent, both exit 0: `smoke.sh --only merge,label_kinds` ends "smoke: 42 passed (sections: merge, label_kinds)"; `smoke.sh --only static,headers,usage_guard,plugin,versions,cite_as,release_gate` ends "smoke: 28 passed (sections: static, versions, headers, release_gate, cite_as, usage_guard, plugin)". `braces` skipped.
  - the merge section runs all 14 `merge-case.sh` modes (merge, rebase, nodriver, clean, rebasemove, dirty, appside, delete, deleteadd, lanegone, laneadd, stamps, interrupt, reactions).
  - 6 mutations, 4 red, 2 survived (Note 1).
  - no `__pycache__` in the worktree or main checkout, worktree status clean.

**Hypotheses**, written before reading [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29c878e8-5eb8-46a6-b116-1e7c2c7267b3). 4 of 7 held.

1. "A commit deleted it" is history-wide, so an old delete plus a later re-creation fools it: held (Blocking 1).
2. The new history searches cost a git process per card on healthy boards: refuted. `lane_deleted` checks the disk first, and +0.08 s on 300 cards.
3. When a file is already at the destination, the helper skips it and leaves a tracked file in the deleted lane: held (Note 3). Nothing is lost.
4. Two homes leave the card hidden with a misleading reason: held (Note 2).
5. A rebase stopped partway double-restamps or double-comments on the second run: refuted (c11, c12: one comment).
6. A whole-board delete makes the pass write into a dead board: held (Note 4).
7. The `restore_deleted` refactor changes `deleteadd`'s results: refuted (mode green, and the old and new code paths read alike for restamp and the comment line).
