---
schema: 1
kind: comment
created:  {at: 2026-11-29T16:41:05Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T16:41:05Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**APPROVE** at `45bc0718`: in my 44 variants nothing is written through a link, nothing is staged as a symlink, nothing is lost, and no raw git error prints. 0 blocking, 1 should fix, 3 notes.

- **Stance**: adversarial
- **Round**: 2 (re-review of `34fc0431..45bc0718`)
- **Card**: [Merge: a symlink where a card folder is needed is written through, outside the repo](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/79216fa0-1eb4-482d-af29-96ef962fb0a1)
- **Branch**: `symlink-way` at `45bc0718` (read off the branch)

**Blocking**: none. Round 1's Blocking 1 is fixed. My repro (`othercomment`: an outside merge comment linked at `.trash/<N>/comments/<id>`) now leaves the outside tree byte-identical and prints no error. N goes into the trash with a fresh in-board merge comment.

**Should fix**

1. `lanework-merge.py` `disk_homes` @ `45bc0718`, `"real = lambda f: os.path.isfile(f) and not os.path.islink(f)"`. A card home behind a symlinked `index.md` is no longer seen, and no longer named either. The pass then writes a second whole copy beside it. Measured; on `main` both cases are skipped and named.
   - `eb_lanelink`: EB is deleted whole on one side, a comment is added on the other, and a person's link sits at `<Done>/<EB>/index.md` pointing to a copy of EB's index.md.
     - Report: `Restored whole against a delete: "EB base" (6 files)`.
     - The board then holds EB in Ideas and the linked one in Done: duplicate identity, FAILS validation, exit 1. The link is not named.
     - `main` says `Not re-homed: <EB8> (git and the disk disagree …)`.
   - `eb_trashlink`: the same with the link at `.trash/<EB>/index.md`.
   - `xa_trashlink`: a link at `.trash/<XA>/index.md` points back at `../../<Approved>/<XA>/index.md`.
     - XA is placed into Ideas, and the link is left dangling: duplicate identity, exit 1, not named.
     - `main` skips it and names both homes.
   - In all three, nothing is written through or deleted, the card is whole, and a second run changes nothing. After the link is removed, a rerun gives a clean, valid board.
   - Not data loss. But it is the "treated as missing, then duplicated" case, and it breaks the `rules.md` claim that a symlink in the way is "named in the report … on every run".
   - Fix: when another home holds a symlinked `index.md`, skip or leave unrestored with a `a symlink \`…\` stands …` reason rather than proceed.

**Notes**

1. `xa_srclink`: the card's own `<Approved>/<XA>/index.md` is replaced by a link.
   - Safe: nothing is moved or written.
   - The reason reads `it has an index.md in both \`<Approved>/<XA>\``: one path after "both", and the symlink is not named.
   - Exit 0 while the card stays hidden in the deleted lane. `main` moved it.
2. `k_stray`: an untracked link anywhere inside a conflicted card leaves the card unmerged, even at a file the pass never writes (`<K>/attachments/<u>/blob.png`). It is named, and the merge completes once the link is removed.
   - Reasoned, not run: a card with a committed symlink would be left unmerged on every run, since `in_way` hits the card's own path. That is consistent with the card's Accepted line, and `lint-symlinks.sh` flags such boards.
3. `rehome_card`, a link at an orphan's destination (accepted): REASONED, not run. `os.path.lexists(dst)` makes it `continue` before any move or write, so the orphan stays where it is. Nothing is written through or lost.

**Checked**

- **Correctness vs done-when**: 44 variants, each run on the branch and on `main`, with the same checks as round 1, plus tracked files missing from disk and entries staged `120000`. The 25 from round 1, plus 19 new:
  - merge comments: comment `index.md` itself a link; two merge comments, one linked; a link below a real merge comment;
  - file-level links: dead link at a comment's `index.md`; same-bytes and dead link at an attachment `blob.png` of a placed card; same-bytes link at a placed card's `index.md`; same-bytes link at a restored card's relation `index.md`, attachment `blob.png` and `index.md`; a stray link in a restored card's comment folder; same-bytes link at a conflicted card's `index.md`; a stray link inside a conflicted card;
  - the `disk_homes` hunt: 6 cases, including the 3 under Should fix 1.

  | Measure | Branch (of 44) | `main` (of 44) |
  |---|---|---|
  | Writes through a link | 0 | 18 |
  | Entries staged `120000` | 0 | 2 |
  | Raw git error, Errno or traceback | 0 | 15 |
  | Tracked file missing from disk | 0 | 0 |
  | Second run changes the board | 0 | 1 |

  - The one branch "target changed" (`xa_trashlink`) is the deleted Approved lane emptied by ordinary placement, as on `main`.
  - In the 42 variants with an undo step, every rerun after the link is removed exits 0 with nothing unmerged.
  - With a comment `index.md` itself a link, a fresh in-board merge comment carries the line. With two merge comments, the real one is appended to and the linked one is untouched.
- **"Nothing was lost"**: 9 reports where every left path is blocked ("0 of 1" as a merge, a rebase and a cherry-pick; "0 of 2"): none carries the sentence. 7 of 7 reruns after a full resolve ("0 … resolved") carry it, as on `main`.
- **Overreach**:
  - Dual run (each pass's repo copied, `main`'s script run on the copy), 13 modes: 40 of 40 reports and exit codes byte-identical. One `deleteadd` attempt broke in my harness (`cp` lost a `.git/objects` folder mid-copy); a rerun gave 5 of 5 SAME.
  - Positive control, `blocked rerun`: 3 DIFF, 2 SAME.
  - A `git worktree` merge matches `main`. `vialink` passes.
- **Mutation** (copies, 19 phases each, 152 runs): every one of 8 caught.

  | Mutation | Phases that catch it |
  |---|---|
  | m1, no `islink` | 10 |
  | m2, `b + 3` | 1 |
  | m3, `len(segs) - 1` | 6 |
  | m3b, no file-level check | 3 |
  | m4, always "a plain file" | 10 |
  | m5, old "Nothing was lost" condition | 1 (`rerun`) |
  | m6, `post_losses` without `in_way` | 1 (`linkmc`) |
  | m7, `disk_homes` reverted | 1 (`linkindex`) |

- **Gates**, from the worktree root:
  - `smoke.sh --only merge,label_kinds,lint_symlinks`: exit 0, `smoke: 55 passed`.
  - All 15 `merge-case.sh` modes: exit 0.
  - `check-sizes`: 59 rows, 0 wrong. `check-refs`: 270 references, 0 missing.
  - No `__pycache__`, and no absolute path added in the diff.
- **Project conduct**: `rules.md` § Limits is accurate for every write path I measured, except the naming claim under Should fix 1. It is telegraphic, one bullet. README sizes match `wc -w` (2,117 / 2,496).
- **Fail-before**: OWN RUN. The fixer's new phases fail under m3, m3b, m6 and m7 as claimed, and `main` writes through in 18 of my 44 variants.
- **Test adequacy**: the 6 new phases sit in `blocked` beside the old ones.
- **Blast radius**: 4 files, the merge script's 25 lines added and 21 removed, as the record says.
- **Population**: every count above has its denominator.

**Hypotheses**, written before reading [a38c1e7d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/79216fa0-1eb4-482d-af29-96ef962fb0a1/a38c1e7d-0ac9-4e25-85ba-1965a4208068). 1 of 4 held.

1. The `disk_homes` change makes a card look missing, then restored or placed beside a linked home: held (Should fix 1, a duplicate with no loss).
2. The file-level `in_way` lets `place_gone`'s same-bytes branch still stage a link: refuted.
3. Skipping a linked merge comment loses the merge line: refuted. A fresh comment carries it.
4. Ordinary reports drift from `main`: refuted.

**Not checked**: the full smoke; a committed (tracked) symlink in a card (reasoned under Note 2); a link at an orphan's destination in `rehome_card` (reasoned under Note 3); races between the check and the write.
