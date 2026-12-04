---
schema: 1
kind: card
title: "The merge may fail a board on retired keys it did not write"
order: 180224
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:55:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card stops the merge pass from failing a board over retired keys that were already on it before the merge, so it fails only on a `DEPRECATED` line its own writes brought in.

## What is wrong

The pass in `skills/merge/scripts/lanework-merge.py` validates every board it touched and counts the board failed when `'DEPRECATED' in out`, anywhere in the validator's output. A retired key on any card of the board, one neither side touched in this merge, fails the whole board. `merge-board.sh` then exits 1, skips signing the board, and the skill reports that the board fails validation. The guide says to leave such a key as written and heal it apart.

Repro, run on a throwaway repo: a board from the pipeline templates with the Skills Pipeline board's `.schema`, card X with `author: owner` (validator on the base: one `DEPRECATED ... #/properties/author`, `failures 0`), card Y edited on both sides, the driver installed, `git merge side`, then `merge-board.sh <repo> --model test`:

```text
DEPRECATED Acme Pipeline.lanework/<lane>/11111111-.../index.md: deprecated at #/properties/author ...
deprecated  1
failures    0 over 0 of 12 documents
Board merge (merge): 1 unmerged board path resolved. ... Acme Pipeline.lanework FAILS validation (12 documents). ...
merge-board exit: 1
```

Card X is byte for byte as committed (`git diff HEAD` on it is empty). The control, the same repo with no `author:` line: `Acme Pipeline.lanework validates (12 documents)`, exit 0. The same failure when the retired key sits on the card both sides edited: the merge keeps `author: owner` as written and still exits 1.

## Proposal

- The pass fails a board on a validator failure (non-zero exit), or on a `DEPRECATED` line that neither side's commit had. Lines are read as lines that start `DEPRECATED `, not as a substring anywhere in the output.
- **The sides**: `HEAD`, plus `MERGE_HEAD`, `REBASE_HEAD` or `CHERRY_PICK_HEAD` when an operation is in progress (the heads the pass already reads). With no operation, `HEAD` alone.
- **Only when needed**: the side runs happen only when the after-run prints a `DEPRECATED` line, so a clean board costs nothing more. Each side's board is extracted with `git archive <rev> -- <board>` into a temporary folder and run through the same validator path as the after-run. A side without that board contributes no lines.
- **Comparison**, the rule of `deprecated_new` in [487cca07](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d), widened from one card to a board: each line is keyed by its document's path inside the board, with the lane segment dropped for anything inside a card (a move on one side does not make a line new), plus its text from `deprecated at` on, with numbers in pointers read as `N`. Compared as a multiset: a line is new when the after-run has more copies of it than either side.
- **Report**: a board with only pre-existing lines reads `validates (N documents); K retired keys were already on it, left as written (heal-board.py folds them)`, exit 0, and is signed as usual. A new line keeps today's `FAILS validation`, exit 1, the validator output on stderr.
- `skills/merge/references/rules.md`: the "validates after every merge" rule and the Pass bullet say retired keys already on either side are left and do not fail the pass.

## Overlap

- [487cca07](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d) (Approved) fixes the same rule in `move-card.sh` and `label-card.sh`, with `deprecated_new` in `lib.sh` and the validate line in `skills/lanework/references/writes.md`. The merge cannot call it: `lanework-merge.py` is Python and self-contained (`install` copies it into the clone's git dir). It ports the comparison and keeps the same normalisation, so both say "new" for the same line.
- [d9a28770](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f) (Active) edits `merge_doc` in `lanework-merge.py`, `rules.md` and `tests/merge-case.sh`. Different function, same files.
- [cf082d44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc), [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f) and [cc107d32](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4) do not touch the merge: no overlap.

Build order: after d9a28770 lands (shared files), and after 487cca07 so `rules.md` can cite its `writes.md` line.

## Files

- `skills/merge/scripts/lanework-merge.py`: the validate step of `resolve`, and the docstring's `resolve exit 1` line.
- `skills/merge/references/rules.md`: line 11's rule and the Pass bullet.
- `tests/merge-case.sh`: a new mode, `retired`.
- `tests/smoke.sh`: one line in `sec_merge` running it.

## Verification

`tests/merge-case.sh <dir> retired`, each on its own scratch repo:

- The repro: a retired key (`author`, `iconColor`, bare `icon`) on an untouched card, a both-sides edit on another: exit 0, `validates`, the retired-keys note, the board signed, the retired card unchanged.
- The retired key on the card both sides edited, and on a card one side moved to another lane: exit 0.
- A rebase of the same history: exit 0.
- Positive control: a stand-in validator that prints one extra `DEPRECATED` line for the working-tree board only (not for the extracted sides): exit 1, `FAILS validation`.
- The existing merge-case modes pass unchanged; `tests/smoke.sh` passes; the repro rerun on a throwaway repo exits 0.

## Done when

- The repro exits 0 and reports the board validates, with one note naming the retired key.
- A `DEPRECATED` line on neither side still fails the pass with exit 1.
- The smoke cases above pass.

## Not covered

- The driver (`driver` mode) runs no validator: nothing to change there.
- An uncommitted local edit that adds a retired key, carried into the merge as ours, is on neither commit and still fails the pass. The user wrote it, and the failure names it.

## Risks

- Two extra validator runs and two `git archive` calls on a board that already carries a retired key. Nothing more on a clean board.
- A new line identical to one already on the same document is masked. The merge only writes keys as one side wrote them, so it cannot come from the merge.

## Recommendation

Build, after d9a28770 and 487cca07: the fault is real and reproduced, and the fix narrows one condition without new machinery.
