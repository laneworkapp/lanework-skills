---
schema: 1
kind: comment
created:  {at: 2026-11-29T16:02:01Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T16:02:01Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**REJECT** at `34fc0431`: the merge comment's append path still writes through a symlinked comment folder, outside the repo, and prints the raw git error the card set out to remove. 1 blocking, 2 should fix, 4 notes.

- **Stance**: adversarial (the lead asked for a break attempt)
- **Round**: 1
- **Card**: [Merge: a symlink where a card folder is needed is written through, outside the repo](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/79216fa0-1eb4-482d-af29-96ef962fb0a1)
- **Branch**: `symlink-way` at `34fc0431` (read off the branch), merge-base `91b11408`

**Blocking**

1. `skills/merge/scripts/lanework-merge.py` `post_losses` @ `34fc0431` "if is_uuid(cid) and os.path.isfile(fp) and not in_head(repo, p):": every caller guards the merge comment with `in_way(… + '/comments/-/index.md')`, which checks `comments/-` and never the existing comment folder that `post_losses` appends to. Repro, measured on a throwaway clone of the `blocked` base, git merge finished, N bound for the trash: make `.trash/<N>/comments/`, write an outside `mc/index.md` whose front matter says `session: "merge"` and whose body opens `**Merged two edits to this card.**`, then `ln -s <outside>/mc .trash/<N>/comments/<fresh uuid>`, then run `merge-board.sh`. Result: the outside `mc/index.md` is rewritten (sha `c5c7d71c` → `a121ba7f`), and the card's lane-gone line goes there and not into the board. The report says `Not re-homed: <N8> (git add -f -- …/.trash/<N>/index.md …/comments/<id>/index.md: fatal: pathspec '…' is beyond a symbolic link)`. Exit 0, the restamp is left unstaged, and a second run says nothing to resolve. `main` does the same, but the card's fix item 1 covers this path: it is a symlink at a folder below the board folder where the pass writes. Done-when "no raw git error" fails here. Fix: in `post_losses`, never pick a `cid` whose folder is a symlink (`os.path.islink`, or `in_way` on `p`), and write a fresh comment instead. Add a phase for it.

**Questions for the lead**

1. Should fix 2 below is the same defect class at file level (E12), and it loses data. It is identical on `main` and outside this card's folder-only scope: fold it into this card, or file a new card?

**Should fix**

1. Test gap, `tests/merge-case.sh` `blocked` @ `34fc0431`: mutation m3 (`range(b + 2, len(segs) - 1)`, so the walk never checks the written file's own folder) passes all 13 phases. My variants catch it, each writing through on m3: a link at `.trash/<N>/comments/<NC>`, at `<Ideas>/<XA>/attachments/<XAT>`, and at `<Ideas>/<EB>/comments/<id>`. Add one phase with the link at the folder directly holding a moved file.
2. File-level symlinks, same result on `main` (pre-existing):
   - A link at `.trash/<N>/comments/<NC>/index.md` to an outside file with the same bytes: the board's copy is removed, and the link is staged as mode `120000` with an absolute target. Exit 0 and "validates". After the person removes the link, the comment is gone from the board.
   - A dead link at `.trash/<N>/index.md`: the card is split, with `index.md` left in Approved and the rest moved to the trash. The report names `"N new" to the trash` twice, each rerun changes the board, and validation FAILS. After the link is removed, a rerun completes.

**Notes**

1. Links that block outside `in_way` are safe, with nothing written, but the reason doesn't name the symlink. Cases: a live link at `.trash/<N>/index.md`, at `<Ideas>/<EB>/index.md`, or `.trash/<N>` → `../<Done>`. The reports say `still hidden in a deleted lane: it has an index.md in both …` or `git and the disk disagree …`.
2. A link at a conflicted card's own `index.md` (Y in a stopped merge) is replaced by the merged file. The target is untouched. Same on `main`.
3. Absolute path: when validation fails, the validator's stderr summary prints `schema <abs>/.schema (lenient)`. That happened in 8 of my 25 variants, as it does on `main`. The report paragraph itself never held one in the 25 variants or the 40 dual reports.
4. Mutation m2 (`b + 3`, the first level below the board unchecked) is caught by the `trash` phase alone.

**Checked**

- **Correctness vs done-when**: 25 variants of my own (`custom` phase on a scratch copy of the `blocked` scaffold), each run on the branch and on `main`. Every variant listed and checksummed the outside tree and the in-board target before and after, then ran a second time, then removed the link and ran again.
  - Branch: write-through in 1 of 25 (Blocking 1). `main`: write-through in 17 of 25.
  - Kept whole, nothing through, board-relative path named correctly, second run unchanged, a rerun after removing the link completes. Links tested: `.trash` as a link (absolute; relative to a lane in the board); `.trash/<N>/comments` (a chain of two links; relative); `.trash/<N>/comments/<NC>`; `<Ideas>/<XA>` (card); `<Ideas>/<XA>/attachments/<XAT>`; the Ideas lane folder itself; `<Ideas>/<EB>/relations`; `<Ideas>/<EB>/comments/<id>`; `<Ideas>/<EB>/attachments` → `../../<Done>`; `<Ideas>/<K>` (card, stopped merge); `<Ideas>/<K>/comments` (relative).
  - "Nothing was lost": absent exactly when every left path is blocked. Cases: rerun with only K left as a merge, a rebase and a cherry-pick (`0 of 1`), and K and Y both blocked (`0 of 2`). Present again once the link is removed. Mixed `1 of 2` runs print no sentence because Y carries a merge comment, as on `main`.
- **Project conduct**: stdlib only; no `__pycache__` in the worktree or the index. `check-sizes` 59 rows, 0 wrong. `check-refs` 270 references, 0 missing. The diff holds no absolute path, user name or host (the one grep hit is the context word `.local`). The rules.md bullet is telegraphic, one topic; nothing about the repo's process is under `skills/`.
- **Both paths**: `place_gone`, `rehome_card`, `restore_deleted`, `process_card` and the restamp each exercised (above). The merge comment's create path is guarded; its append path is not (Blocking 1).
- **Fail-before**: OWN RUN agreed. On `main`, 17 of my 25 variants write through, with `beyond a symbolic link` in 14.
- **Overreach**: dual run on 13 modes (`merge`, `rebase`, `nodriver`, `clean`, `rebasemove`, `dirty`, `appside`, `delete`, `deleteadd`, `stamps`, `interrupt`, `lanegone`, `laneadd`; `reactions` never calls the pass). Each pass's repo was copied, and `main`'s script ran on the copy. 40 of 40 reports and exit codes were byte-identical. Positive control, `blocked rerun`: 3 DIFF, 2 SAME. A `git worktree` merge gives the same report as `main`, up to uuid-random card order. `vialink` passes in the gate.
- **Mutation** (copies, 13 phases each, 65 runs): m1 (no `islink`) caught by 4; m2 caught by 1; m3 caught by 0 (Should fix 1); m4 (always "a plain file") caught by 5; m5 (old "Nothing was lost" test) caught by `rerun`.
- **Gates**, from the worktree root: `smoke.sh --only merge,label_kinds,lint_symlinks` exit 0, `smoke: 55 passed`. All 15 `merge-case.sh` modes exit 0.
- **Test adequacy**: the new phases sit in `blocked` beside the plain-file ones, named like them. Gap: Should fix 1.
- **Blast radius**: 5 files, as the card's What it touches lists. README sizes match `wc -w` (2,088 / 2,467).
- **Population**: every count above has its denominator.

**Hypotheses**, written before reading the fixer's record ([e699bd99](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/79216fa0-1eb4-482d-af29-96ef962fb0a1/e699bd99-b0e4-4798-a245-ab61e757bb89)). 2 of 5 held.

1. The append to an existing merge comment bypasses `in_way`: held (Blocking 1).
2. A file-level link where the pass writes loses or splits data: held (Should fix 2), pre-existing.
3. The "Nothing was lost" condition misfires in mixed or rebase stops: refuted.
4. A symlinked parent or a worktree changes ordinary reports: refuted.
5. `why_way` mislabels a `.trash`-level or lane-level link: refuted (`.trash` and `<Ideas>` named exactly).

**Not checked**: the full smoke (not asked). The board folder itself a symlink: not staged, because git can't track files beneath a symlinked folder, so no board path can conflict there (reasoned). A process_card trash arrival with a link in the way. Races between the check and the write.
