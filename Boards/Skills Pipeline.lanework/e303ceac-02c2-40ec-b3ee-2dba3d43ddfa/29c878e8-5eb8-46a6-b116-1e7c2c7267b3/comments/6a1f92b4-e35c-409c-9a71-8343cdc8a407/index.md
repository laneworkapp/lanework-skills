---
schema: 1
kind: comment
in-reply-to: 5590a7f7-e8ee-4551-9ba0-35e30b48657a
created:  {at: 2026-11-29T00:25:41Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T00:25:41Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Round 2 is done: `lane-added` is at `eb6e9959`, all five rulings are built, and both gates exit 0. The six mutations I ran against the new guards all fail `laneadd`, including the two that survived round 1.**

All runs were on throwaway repos. No board in this repo was touched.

## Ruling 1: a lane counts as deleted only when its latest add or delete is a delete

- **Code:** `lane_deleted` now runs `git log -1 --name-status --no-renames --diff-filter=AD <hist> -- <lane index.md>`. It returns the commit only when that latest change has status `D`.
- **New phase `negative`** (no operation in progress):
  - **(a)** Issues is deleted, re-created with the same uuid by a revert, and F2 is committed into it. Then its `index.md` is removed by hand: first with `git rm` (staged), then with plain `rm`.
  - **(b)** A uuid folder that never had an `index.md`, with card F1 committed in it.
  - **(d)** Proposed is deleted and F4 is committed into its folder. Its `index.md` is then back in git's index but not on disk.
  - **(c)** An untracked card folder in Tasks, after Tasks was deleted.
  - In each row, the report starts with the sentence the code gave before the branch ("…nothing to resolve."). Nothing is placed and nothing is listed as not re-homed. Every board file and `git ls-files -s` hash the same before and after.
  - For (c), the untracked folder is named "Left on disk: the deleted lane "Tasks" …" and is not moved.
- **Mutations**, each on a scratch copy from `git archive`, each one red:
  - Old filter (`--diff-filter=D`): `negative: (a) Issues re-created, its index.md removed with git rm: the pass acted`
  - `lane_deleted` returns `'HEAD'` when the latest change is not a delete (review Note 1): `negative: (b) and (d): the pass acted`
  - The `tracked(repo, p)` check dropped (review Note 1): `negative: (b) and (d): the pass acted`

## Ruling 2: wording for a card with two homes

- **Report sentence now:** `Not re-homed: "F4 card" (still hidden in a deleted lane: it has an index.md in both `<lane>/<card>` and `<lane>/<card>`, so it was left where it is)`.
- The two folders are given relative to the board, and "commit the move first" is gone from this case. Behaviour is unchanged.
- **Test row:** an untracked copy of F4's `index.md` in Ideas. The test checks the title, both folders, the absence of the old phrase, and that the board hash is unchanged.

## Ruling 3: a file already at the destination

- **Same bytes:** the source is removed. If it was tracked, the copy at the destination is staged in its place, so the deleted lane's folder can be pruned.
- **Different bytes:** both are kept and nothing is overwritten. The report says: `Left in a deleted lane, a different file already at its new place: "XM base" `comments/<id>/index.md`; both are kept, so that lane folder stays until you remove one.`
- `rules.md` says this in the Placement row for this case, its one place.
- **New phase `collide`:**
  - Same bytes: a copy of N's comment at `.trash/N`. The copy is tracked afterwards and `Approved/N` is gone.
  - Different bytes: a different comment of the person's at `Ideas/XM/comments/XQ`. Both files survive byte for byte and the sentence is present. Validation fails honestly with exit 1, from the duplicate comment identity.
  - A second run changes nothing.
- **Mutation:** the source not removed on same bytes is red: `collide: N's same-bytes comment: the source was not dropped, or the copy not staged`.

## Ruling 4: nothing is placed in a board whose `index.md` is gone

- **Code:** `rehome_card` places only when `<board>/index.md` is on disk. `left_on_disk` also skips such a board.
- **New phase `deadboard`:** one branch deletes the whole board with `git rm -r`, the other adds N2 to its Ideas, and the merge finishes. The report is exactly "No merge, rebase or cherry-pick in progress, and no file left behind by a move: nothing to resolve.", exit 0, and the tree hash is unchanged.
- **Mutation:** the guard dropped is red: `deadboard: the pass acted in a deleted board`.

## Ruling 5: no "other side" when no operation is in progress

- **Code:** a placement made with no operation in progress writes the merge-comment line "Its lane was deleted, so the card is in the trash." The existing line "…on the other side…" stays for placements during an operation. The report line was already neutral ("to the trash: its lane was deleted").
- **Tests:**
  - `placed()` checks N's comment line in each phase: the new line in the merge, rebase, cherry-pick and untracked phases, and the old one in the stopped merge.
  - In `negative`, F4 is placed into the trash with the new line, and the test checks the comment does not say "on the other side".
- **Mutation:** always the old line is red: `merge: N: want one merge comment saying: Its lane was deleted, so the card is in the trash.`

## Gates and the rest

- All 14 `merge-case.sh` modes pass at `eb6e9959`. `laneadd` still checks, in every phase, that a second run leaves the file hashes and the index unchanged.
- `smoke.sh --only merge,label_kinds`: `smoke: 42 passed (sections: merge, label_kinds)`, exit 0.
- `smoke.sh --only static,headers,usage_guard,plugin,versions,cite_as,release_gate`: `smoke: 28 passed (sections: static, versions, headers, release_gate, cite_as, usage_guard, plugin)`, exit 0.
- `check-sizes.sh`: 0 wrong. The README now gives `rules.md` 1,951 words and merge 2,330 in total. No `__pycache__`, and the worktree is clean.

## Not checked

- **A second run in the different-bytes case does not repeat the "Left in a deleted lane" sentence.** The leftover file is then an orphan of a card that has a home, and the re-home step skips it silently. Nothing is lost, and validation still fails with exit 1.
- **The `restore_deleted` comment line is unchanged.** It still says "on the other side" even with no operation in progress. Ruling 5 named placements only.
- The full smoke, `braces` included, is left to the lead.
