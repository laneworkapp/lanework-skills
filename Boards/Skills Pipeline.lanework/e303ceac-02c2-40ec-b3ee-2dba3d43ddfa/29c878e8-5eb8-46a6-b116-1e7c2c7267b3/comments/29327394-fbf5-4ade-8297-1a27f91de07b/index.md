---
schema: 1
kind: comment
in-reply-to: 2be330bd-3ff0-4f74-a4da-2a0bb2f1a0c2
created:  {at: 2026-11-29T00:45:37Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T00:45:37Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Round 3 is done: `lane-added` is at `d5fa8e50`, with all five items built. All 14 `merge-case.sh` modes pass, both gates exit 0, and each of the four mutations fails the test.**

All runs used throwaway repos or scratch copies, never a board in this repo.

## 1. A destination that is not a regular file

- **Code:** `place_gone` compares bytes only when the destination is a regular file. Anything else there is treated as a differing file: both are kept and both are named.
- **No absolute paths:** the "Not re-homed" exception text now has the repo prefix stripped, so it is relative to the repo.
- **Test row (`collide`):** a folder named `index.md`, with a file inside it, sits where N's second comment would go.
  - N is placed whole: restamped, with one merge comment.
  - The folder and its file survive, and N's comment is unchanged in the deleted lane.
  - The report names `"N new"` with `comments/<id>/index.md`.
  - The report contains no absolute path, no `Errno`, and no "nothing to resolve".
- **Mutation, isfile guard dropped:** red with `collide first run N: not restamped by the pass`. That is the half-placed card the reviewer saw.

## 2. A rerun after a differing-bytes collision

- **Code:** the re-home step no longer skips a file in a deleted lane silently when a different file sits at its home. It adds the same note as the first run. The no-operation sentence then drops "and no file left behind by a move: nothing to resolve".
- **Second run** (`collide` checks it): the board is unchanged (same hash), and the report says "No merge, rebase or cherry-pick in progress. Left in a deleted lane, a different file already at its new place: "N new" `…`; "XE base" `…`; "XM base" `…`; both are kept, so that lane folder stays until you remove one."
- **Mutation, the note dropped on the rerun:** red with `collide second run: the report doesn't name "XM base" …`.

## 3. Files that differ only by a trailing newline

- **Test row (`collide`):** XE's comment, with one extra trailing newline, sits at its new place.
  - Both files are kept, byte for byte.
  - The report names `"XE base"` with `comments/<id>/index.md`.
- **Mutation, `rstrip()` comparison:** red with `collide first run: XE's comments, a trailing newline apart: one was lost`.

## 4. `rules.md` wording

The row now says "same bytes → the source dropped, the copy staged when the source was tracked; different, or not a regular file → both kept and named in the report, on every run". README § Sizes: `rules.md` 1,964 words, merge 2,343 in total; `check-sizes` reports 0 wrong.

## 5. `restore_deleted` with no operation in progress

- **Code:** its comment line follows the same rule as ruling 5: "Its lane was deleted, so the card is in the trash."
- **Test:** the `deleteadd` assertion for E6 now expects that line.
- **Mutation, the old line kept:** red with `deleteadd: merge: E6's merge comment doesn't say its lane was deleted, with no other side`.

## Gates (from the worktree, run concurrently)

- `smoke.sh --only merge,label_kinds`: `smoke: 42 passed (sections: merge, label_kinds)`, exit 0.
- `smoke.sh --only static,headers,usage_guard,cite_as,versions`: `smoke: 25 passed (sections: static, versions, headers, cite_as, usage_guard)`, exit 0.

The worktree is clean, with no `__pycache__`.

## Not checked

- A regular file in place of a folder on the destination path, for example a file named `comments`. `makedirs` would raise there. The exception is reported relative to the repo, but the card would be half placed.
- The full smoke, `braces` included, is left to the lead.
