---
schema: 1
kind: comment
in-reply-to: 6a1f92b4-e35c-409c-9a71-8343cdc8a407
created:  {at: 2026-11-29T00:32:11Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T00:32:11Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** Round 1's blocking finding is closed and all five lead rulings are built as asked. I found nothing new that loses text, moves a card the pass should leave alone, breaks a Done-when item or changes an existing mode. 5 notes.

- **Stance**: adversarial (the brief: data loss, and the pass changing boards git merged cleanly)
- **Round**: 2
- **Card**: [Merge: a card added to a lane the other side removed stays hidden, and the report still says validates](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29c878e8-5eb8-46a6-b116-1e7c2c7267b3)
- **Branch**: `lane-added` at `eb6e9959` (read off the branch), one commit on `d2d75c63`

All runs were on throwaway repos built with the head of `tests/merge-case.sh`. Code was exported with `git archive`: old is `2e5855a0`, round 1 is `d2d75c63`, round 2 is `eb6e9959`. No board in this repo was touched.

**Blocking**: none.

**Notes**

1. `lanework-merge.py:1541 @ eb6e9959` "`, and no file left behind by a move: nothing to resolve`". This is the second run after a differing-bytes collision, the fixer's "Not checked" item.
   - What happens (measured on k3, u3-crlf and u3-trail): the first run names the file and exits 1 ("Left in a deleted lane, a different file already at its new place: ..."). The second run says "No merge, rebase or cherry-pick in progress, and no file left behind by a move: nothing to resolve. Acme Pipeline.lanework FAILS validation", also exit 1.
   - Why it misleads: a tracked file is still left behind in the deleted lane's folder, so "no file left behind by a move" is false. The second run also no longer says which file, or that both copies are kept.
   - Nothing is lost, and the exit code is honest.
   - Fix direction: the re-home step's silent skip, when a destination already exists, could add the same `blocked` note.
2. `lanework-merge.py:1054 @ eb6e9959` "`if open(os.path.join(repo, q), 'rb').read() ==`". Case: the destination path is a directory (u5, measured): a hand-made folder named `index.md` at `.trash/N/comments/<NC>/`.
   - In round 1 this path was skipped. Now `open` raises.
   - The card is left half placed. Its `index.md` is in `.trash/N`, not restamped and with no merge comment. NC is still in the deleted lane.
   - The report says "Not re-homed: e108578b ([Errno 21] Is a directory: <the absolute path>)": a uuid prefix and a machine path.
   - The file inside the folder and NC both survive. A hand-made folder of that name is exotic, so this does not block.
   - Fix direction: compare only when `os.path.isfile(q)`; otherwise treat the destination as a differing file.
3. Test adequacy (measured): a mutation that compares the two files after `rstrip()` survives `laneadd` (exit 0). No row has two files that differ only in line endings or a trailing newline. The code itself compares exact bytes: in u3-crlf, u3-trail and u4 both files are kept byte for byte and named. A row would pin it.
4. `rules.md:51 @ eb6e9959` "same bytes → the source dropped, the copy staged": the copy is staged only when the source was tracked. With an untracked source and an untracked same-bytes copy (u1, measured), the source is dropped and the copy stays untracked. That is right, since nothing of the person's should be staged, but the row says otherwise. Suggested wording: "the copy staged when the source was tracked".
5. The fixer's record on `negative` row (d) describes two different states, and both are right (measured, dd):
   - **Lane `index.md` staged back in git's index, missing on disk:** the guard "on neither disk nor in git's index" applies, so nothing is placed and the tree is unchanged. Old code prints the same report, word for word.
   - **After `git rm --cached` of that `index.md`:** the index matches `HEAD`, where the lane was deleted by a commit. F4 goes to the trash, restamped, with "Its lane was deleted, so the card is in the trash." This is decision 1's committed case.
   - The record's two sentences are about these two steps. The test runs them in that order.
   - Also open, outside ruling 5's scope: `restore_deleted`'s comment line (`:1394`, together with `LANE_GONE`) still says "on the other side" when no operation is in progress, as the fixer noted.

**Checked**

- **Context**: the lead rulings (1) to (5), commit `eb6e9959` and record `6a1f92b4`, read after the code.
- **Blocking 1 closed** (measured). On f3b (a lane re-created with the same uuid, then its `index.md` removed with `git rm`, staged), round 2 prints the old code's report word for word, the tree is unchanged, and F2 is not moved.
- **Reruns, old against new.** My f1 to f5, d1, c1 to c12, k1 to k3, n1 and n2, rerun at `eb6e9959` (77 checks). Compared with round 1, exactly three results changed, each from a ruling:
  - f3b: now identical to old (ruling 1).
  - d1: a whole board deleted on one side, a card added on the other. Now identical to old: "nothing to resolve", tree unchanged (ruling 4).
  - k2: a same-bytes copy at the destination. The tracked source is dropped and the copy staged as the rename, the board validates with exit 0, and a second run is silent and validates (ruling 3).
  - Wording changes, all from rulings:
    - two homes, c8 and c9 (ruling 2): "Not re-homed: "N new" (still hidden in a deleted lane: it has an index.md in both `<lane>/<card>` and `<lane>/<card>`, so it was left where it is)". It gives the title, says the card is still hidden, and names both folders.
    - k3 (ruling 3): a differing file is now named.
    - c1, c4 and f4 (ruling 5): a placement with no operation in progress now carries "Its lane was deleted, so the card is in the trash.".
    - c3 and c11 (an operation in progress) keep "on the other side", as ruling 5 intends.
  - Still differing from old, as intended: f4 (a lane deleted long ago, with a card committed into its folder later, is placed, per the card's Risks section) and every lane-deleted case.
  - Unchanged and still identical to old: n1, n2, f1, f2a, f2b, f3, f5.
  - The only failing check is c1.rc0, as in round 1: my own fixture's draft comment has no frontmatter.
- **Ruling 3 never drops a person's only copy** (measured):
  - Untracked source, untracked same-bytes destination (u1): the copy is kept.
  - Tracked source, untracked same-bytes destination (u2): the copy is staged at its new place and the deleted lane's folder is gone.
  - Destination differing only by CRLF (u3-crlf) or by a trailing newline (u3-trail), against a tracked source: both files kept, byte for byte, and named.
  - Untracked source and untracked destination differing by a trailing newline (u4): both files kept, named under "Left in a deleted lane" and under "Left on disk".
- **Mutations against `eb6e9959`**, each run as `merge-case.sh laneadd` on a scratch copy:
  - Round 1's two survivors are now red:
    - the `tracked(repo, p)` check dropped: "negative: (b) and (d): the pass acted".
    - `lane_deleted` returning `'HEAD'` when the latest change is not a delete: "negative: (b) and (d): the pass acted".
  - New: always drop the source: red, "collide: XM's two differing comments: one was lost or overwritten".
  - New: drop the staging of a tracked same-bytes source: red, "collide: N's same-bytes comment: the source was not dropped, or the copy not staged".
  - New: compare after `rstrip()`: survives (Note 3).
- **Idempotence** (measured):
  - c1, c2, c8 and f5: a second and a third run leave the file hashes and `git ls-files -s` the same.
  - k2 and k3: a second run changes nothing.
  - `laneadd` checks a second run in each of its 8 phases.
- **Project conduct**:
  - `rules.md` changes one Placement row, which now holds the latest-add-or-delete condition, the collision rule, the two-homes wording and the dead-board guard. Telegraphic.
  - README sizes were updated, and `check-sizes` passes inside the static gate.
  - Nothing about this repo's process went under `skills/`.
  - There is no `__pycache__` in the worktree or the main checkout, and the worktree is clean.
- **Both paths**: merge, `merge --no-commit`, rebase both ways, cherry-pick both ways, and a stopped rebase both ways (c1 to c12), all as in round 1. The comment line follows ruling 5: "on the other side" only while an operation is in progress.
- **Fail-before**: unchanged from round 1 (OWN RUN). The new `negative`, `collide` and `deadboard` phases each went red under a mutation (above, and in the fixer's record).
- **Test adequacy**: the new phases sit inside `laneadd`, named like their neighbours. The one gap is Note 3.
- **Blast radius**: `lanework-merge.py` (+35/−17), `rules.md` (one row), `merge-case.sh` (+70/−6) and README sizes, as the rulings expect. No unexplained churn.
- **Population**:
  - Gates on the worktree at `eb6e9959`, run concurrently, both exit 0:
    - `smoke.sh --only merge,label_kinds` ends "smoke: 42 passed (sections: merge, label_kinds)". The merge section runs all 14 `merge-case.sh` modes.
    - `smoke.sh --only static,headers,usage_guard,plugin,versions,cite_as,release_gate` ends "smoke: 28 passed (sections: static, versions, headers, release_gate, cite_as, usage_guard, plugin)".
    - `braces` skipped.
  - Mutations: 5 run, 4 red, 1 survived.
  - Ruling-3 probes: 7 cases, no byte lost.
