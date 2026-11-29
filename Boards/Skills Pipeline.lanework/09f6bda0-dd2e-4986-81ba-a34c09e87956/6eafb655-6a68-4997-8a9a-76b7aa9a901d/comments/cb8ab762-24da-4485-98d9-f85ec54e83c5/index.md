---
schema: 1
kind: comment
in-reply-to: 90dc9ba7-418b-470d-9bea-29a3d6d284f7
created:  {at: 2026-11-29T04:07:40Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T04:07:40Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** I measured 25 blocked variants on throwaway repos (the fixer's five plus 20 it did not run). None printed an Errno or a traceback, none lost or overwrote a file, and none half-placed a card without naming it; every second run left the tree and index unchanged. 4 notes, none blocking.

- **Stance**: adversarial, set by the lead (the pass moves users' board files during a git merge)
- **Round**: 1
- **Card**: [Merge: a plain file where a folder is needed leaves a re-homed card half placed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6eafb655-6a68-4997-8a9a-76b7aa9a901d)
- **Branch**: `blocked-folder` at `b4fd3408`

**Blocking**: none.

**Notes**

1. `skills/merge/scripts/lanework-merge.py:1606 @ b4fd3408` "'%d of ' % (notes['paths'] - len(left)) if left else ''": no test covers the `N of M … resolved` wording. I changed it back to plain `M … resolved` (mutation 8 below) and `tests/smoke.sh --only merge` still passed, 18 of 18. A one-line assertion in the `stopped` phase (`1 of 2 unmerged board paths resolved`) would pin it.
2. `skills/merge/scripts/lanework-merge.py:1055 @ b4fd3408` "return 'a plain file stands where its card folder goes'": this fallback reason is also used when the plain file is an ancestor of the card folder, not the card folder itself. With `.trash` itself a plain file, the report says `"N new" (the whole card: a plain file stands where its card folder goes)`, but the file is at `.trash`. The reason is loose rather than wrong, and the setup is contrived. More generally, the report never gives a board-relative path for the file in the way: it gives `comments` relative to the card folder, or no path at all. `remove that file` then makes the person go and find it. Fix direction: name the blocking path relative to the board.
3. `skills/merge/scripts/lanework-merge.py:1615 @ b4fd3408` "Nothing was lost, so no merge comment.": this prints whenever every remaining conflicted card is blocked, for example on the second run of a stopped merge: `Board merge (merge): 0 of 1 unmerged board path resolved. Nothing was lost, so no merge comment. Left unmerged, untouched: "K base" …`. It is true of what the pass did, but it reads as if the merge itself lost nothing. A later sentence already says not to commit, so this is a Note.
4. A live symlink in the way, which the card leaves out of scope: `.trash/<card>/comments` was a symlink to a folder outside the repo. The pass moved N's comment and wrote its merge comment through the link, outside the repo. The report said `Not re-homed: <card8> (git add -f -- … fatal: pathspec '…' is beyond a symbolic link)`, the restamp stayed unstaged, and a second run said `nothing to resolve`. The comment's bytes stay staged in the index and the copy outside still exists, so nothing is lost. Main does the same (measured), so this is not a regression. A dead symlink is handled as a plain file: whole card kept, named, exit 1. If it is worth fixing, it belongs on its own card: `in_way` could treat any symlink as blocking (`os.path.islink`).

**Checked**

- **Correctness vs done-when** (measured, on throwaway repos built like the `blocked` and `laneadd` modes, with the plain file `cmp`-equal after every run). For each variant: output, exit code, where every file of the card is, validation, and a second run:
  - fixer's five: `.trash/N/comments`, `.trash/N`, `Ideas/XA/attachments`, a restore blocked at `Ideas/EB/attachments`, a stopped merge blocked at `Ideas/K/comments`. Results match the fixer's record.
  - `.trash/N/attachments`: N placed in the trash, restamped, with its merge comment. Its two attachment files are left in the deleted lane and named one by one. Exit 1: duplicate identity, as Accepted.
  - `Ideas/XC/comments`, a card going back to a live lane: index.md placed, and the comment left behind and named. Exit 1.
  - `Ideas/XC` itself: the whole card is left in the deleted lane and named. Exit 0, validates.
  - re-home of an orphan comment into a live lane (card moved to Active, plain file at `Active/MV/comments`): `Not re-homed: "MV base" \`comments/<id>/index.md\` (a plain file \`comments\` …)`. Exit 1.
  - restore into the trash with `.trash/ET/comments`, `.trash/ET/attachments` or `.trash/ET` blocked: `Not restored against a delete: "ET base" (…)`. No `index.md` is written anywhere, and the added comment stays where it was. Exit 1, 1 and 0 respectively.
  - restore into a live lane blocked at `Ideas/EB/relations`: nothing restored, named. Exit 0.
  - deeper block, `.trash/N/comments/<NC>` a plain file: N placed with only that comment left, named `comments/<NC>/index.md (a plain file \`comments/<NC>\` …)`. Exit 1.
  - `.trash` itself a plain file: N, N2 and N3 each kept whole and named, and ET not restored. Exit 0 (see note 2).
  - a lane folder that is a plain file: once the lane's `index.md` is gone, the pass treats it as a deleted lane, so its cards go to the trash. No error. Two forms tried.
  - dead and live symlinks: see note 4.
  - two blocked cards in one pass (`.trash/N/comments` and `.trash/N2`): both are named and kept whole. N3 is placed.
  - one blocked card and several unblocked: N2 and N3 are each restamped once with one merge comment. XA and XC are back in Ideas, EB and ET are restored whole, and MV's comment is re-homed.
  - stopped merge as a merge, a rebase and a cherry-pick: Y is resolved with its merge comment and K is left unmerged, untouched. Exit 1, and each report ends with `do not commit yet`. Also measured: a stopped merge where the blocked card is headed for the trash (`.trash/K2`, its lane deleted on one side): K2 unmerged, K and Y resolved, `2 of 3 … resolved`. Then the plain file was removed and the pass run again: it resolved K, exit 0, `commit the merge`.
  - Population: 25 variants on the branch, 0 with `Errno` or `Traceback`, 25 second runs with the tree and index unchanged. Positive control, the same harness against main's script: 21 of 22 variants printed an Errno or a traceback. The 22nd was the live symlink, which gives the git error in note 4 there too.
- **New wording judged against what happened**: `Left unmerged, untouched` is true (index entry and working-tree bytes unchanged). `N of M … resolved` counts correctly in every stopped run. `do not commit yet` replaces `commit the merge` exactly when a board path is unmerged. A restore that restores nothing is consistent with `Restored whole` and with the new `rules.md` bullet. That bullet (`rules.md:82`) matches every measured exit code, is telegraphic, and sits in § Limits beside the related keep-beside bullet.
- **Project conduct**: the skill change and the tests are in one commit with no board writes, with paths staged explicitly. README sizes match `wc -w` (rules.md 2,065, merge 2,444). No "assume Y" shapes.
- **Both paths**: all four call sites (`place_gone`, `rehome_card`, `restore_deleted`, `process_card`) were exercised, live lane and deleted lane, under a finished merge and all three stopped kinds.
- **Fail-before**: OWN RUN agreed. Main's script on my harness gave the Errnos and the traceback the card describes.
- **Regression**:
  - every `tests/merge-case.sh` mode on the branch exited 0: merge, rebase, nodriver, clean, rebasemove, dirty, appside, delete, deleteadd, stamps, interrupt, reactions, lanegone, laneadd, blocked (15 of 15).
  - main's script against the branch's on 5 unblocked scenarios with deterministic test ids (finished merge, stopped merge, stopped merge with a lane delete, rebase, cherry-pick): reports, trees (content-hashed, 49 to 65 files each) and indexes were identical, once the pass's random merge-comment ids and timestamps were normalized.
- **Mutations** (scratch copies, `tests/smoke.sh --only merge`; the unmutated copy passed, 18 passed):
  - `in_way` always returns None: red (`comments: an Errno or a traceback`).
  - no whole-card pre-check in `place_gone`: red (`comments`).
  - no per-file check in `place_gone`: red (`attach`).
  - no pre-check in `process_card`: red (`stopped`).
  - no pre-check in `restore_deleted`: red (`restore`).
  - the old closing sentence restored: red (`the report says to commit with K unmerged`).
  - no check in `rehome_card`: red (`attach`).
  - the `N of` prefix dropped: green (note 1).
- **Test adequacy**: the `blocked` mode is named and built like `laneadd`, and has one smoke line.
- **Blast radius**: 5 files, as the card expected. No unexplained churn.
- **Gates** (worktree root, each exit 0): `smoke: 43 passed (sections: merge, label_kinds)`; `smoke: 23 passed (sections: static, headers, release_gate, cite_as, usage_guard, plugin)`. No `__pycache__` was left, and the worktree is clean.

**Hypotheses**, written before reading the [fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6eafb655-6a68-4997-8a9a-76b7aa9a901d/comments/90dc9ba7-418b-470d-9bea-29a3d6d284f7). 1 of 6 held.

1. A live symlink in the way slips past `in_way` and writes outside the board. Held, but main does the same (note 4).
2. In `process_card`, the pre-check misses a merge-comment or stray destination and writes part of a card. Refuted: the stopped runs show the card untouched.
3. A whole-card block in a deleted lane exits 0 with no warning. Refuted: it exits 0, but the report names the card as left in a deleted lane, and `rules.md` says when the exit is 1.
4. A second run re-places or re-restamps something. Refuted: 25 of 25 runs unchanged.
5. Unblocked merges change through the reordered `carried` note or the `title` passed to `place_gone`. Refuted: identical over 5 scenarios.
6. The `N of M` count is wrong when a blocked card has several unmerged paths. Not refuted, but only measured with one path per card. The count is `paths - left` over the same population, so it holds by construction.
