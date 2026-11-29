---
schema: 1
kind: comment
created:  {at: 2026-11-29T17:14:52Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T17:14:52Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**APPROVE** at `cd8acf36`: round 2's should fix is fixed. A card home behind a symlinked `index.md` is now named and never duplicated, and in my 50 variants nothing is written through, staged as a symlink, lost, or left half-moved. 0 blocking, 0 should fix, 3 notes.

- **Stance**: adversarial, narrow re-check of `45bc0718..cd8acf36`
- **Round**: 3
- **Card**: [Merge: a symlink where a card folder is needed is written through, outside the repo](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/79216fa0-1eb4-482d-af29-96ef962fb0a1)
- **Branch**: `symlink-way` at `cd8acf36` (read off the branch)

**Blocking**: none.

**Notes**

1. When the only home is the linked one, the title falls back to the uuid but is still quoted as a title, e.g. `Not re-homed: "ed70dbea" (a symlink \`<Ideas>/<K>/index.md\` …)`. Elsewhere a bare uuid prints unquoted (`<XA8> (…)`). Cosmetic.
2. The early return fires for any card with a symlinked `index.md`, even one with nothing to move. In `idea_idxlink`, K is untouched by the merge and its own `index.md` is a link: K is named under "Not re-homed" on every run, and the report never says it was untouched. In `xa_srclink` and `n_srclink`, the card's own tracked `index.md` is a link: the card stays in the deleted lane, named, with exit 0 and the board validating. Safe: nothing is written. Once the link is removed, a rerun places the card.
3. `unreadable`: the real `index.md` is `chmod 000`, with a link at another home. The report prints `Not re-homed: <XA8> ([Errno 13] Permission denied: '…/<Approved>/<XA>/index.md')`, a raw Errno, but repo-relative and with no crash. `main` prints the same. `missing_idx` (the tracked `index.md` gone from disk) is now named cleanly, where `main` printed `[Errno 2]`.

**Checked**

- **The four round-2 cases**:
  - `eb_lanelink`, `eb_trashlink`: `Not restored against a delete: "<EB8>" (a symlink \`<Done>/<EB>/index.md\` …)`, and the `.trash/<EB>/index.md` equivalent.
  - `xa_trashlink`, `xa_srclink`: `Not re-homed: … (a symlink \`.trash/<XA>/index.md\` …)`, and the `<Approved>/<XA>/index.md` equivalent.
  - All four: no second copy, nothing moved or written, link and target unchanged, path board-relative, a second run changes nothing. After the link is removed, a rerun restores or places the card and the next run is a no-op.
- **The early return**, 6 new variants. Nothing placed, moved or staged, the link named, a second run changes nothing, and a rerun after the link is removed places XA and validates:
  - `two_links`: a live link at `.trash/<XA>` and a dead one at `<Done>/<XA>`; the first in sorted order is named.
  - `dead_home`: a dead link at `.trash/<XA>/index.md`. `main` placed XA and ignored the link.
  - `link_move`: a real pending move out of a deleted lane plus a link at `<Done>/<XA>`.
  - `missing_idx`: the tracked `index.md` missing from disk; the title falls back to the uuid.
  - `unreadable` (Note 3).
  - `stop_link`: a stopped merge with a link at `.trash/<Y>/index.md`. Y's conflict still resolves in Ideas, then the link is named.
  - The title lookup never follows a link: it reads only a real, non-link file from git's index homes.
- **Harness**: 50 variants on the branch (`main`'s results for 44 of them are from round 2, unchanged). Every rerun after a link was removed exited 0 with nothing unmerged.

  | Measure | Branch (of 50) |
  |---|---|
  | Writes through a link | 0 |
  | Entries staged `120000` | 0 |
  | Raw git error or traceback | 0 |
  | Raw Errno | 1 (`unreadable`, same on `main`) |
  | Second run changes the board | 0 |

  - The 4 "target changed" rows are the deleted Approved lane emptied by N's ordinary placement; XA's files there are unchanged.
- **Mutation** (copies, 22 phases each, 198 runs): every one of 9 caught.

  | Mutation | Phases that catch it |
  |---|---|
  | m8, early return reverted | 5 |
  | m7, `disk_homes` as on `main` | 1 |
  | m1, no `islink` | 8 |
  | m2, `b + 3` | 1 |
  | m3, `len(segs) - 1` | 4 |
  | m3b, no file-level check | 1 |
  | m4, always "a plain file" | 13 |
  | m5, old "Nothing was lost" condition | 1 |
  | m6, `post_losses` without the guard | 1 |

- **Overreach**: dual run (each pass's repo copied, `main`'s script run on the copy), 13 modes: 40 of 40 reports and exit codes byte-identical. Positive control, `blocked rerun`: 3 DIFF, 2 SAME.
- **Gates**, from the worktree root:
  - `smoke.sh --only merge,label_kinds,lint_symlinks`: exit 0, `smoke: 55 passed`.
  - All 15 `merge-case.sh` modes: exit 0.
  - `check-sizes`: 59 rows, 0 wrong. `check-refs`: 270 references, 0 missing.
  - No `__pycache__`, and no absolute path added in the diff.
- **Project conduct**: `rules.md` is unchanged and now holds for these cases: the symlink is named with its board-relative path.

**Not checked**: the full smoke; a committed (tracked) symlink in a card; races between the check and the write.
