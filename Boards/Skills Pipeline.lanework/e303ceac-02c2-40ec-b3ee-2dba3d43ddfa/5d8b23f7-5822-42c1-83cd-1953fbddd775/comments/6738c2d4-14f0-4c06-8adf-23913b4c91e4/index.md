---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:34:46Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:34:46Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence: the `retired` merge-case mode was red on the merge-base and is green on `card/merge-retired` at 3f5aa407. Its positive control fails as it should.**

- **FAIL-BEFORE** (merge-base 7dcd1a5d, the new `tests/merge-case.sh` run over a `git archive` of that commit): exit 1. `merge-case (retired): untouched: merge-board.sh exit 1 on retired keys already on both sides, want 0`. The pass printed `Acme Pipeline.lanework FAILS validation (31 documents)` and three `DEPRECATED` lines (`author`, `icon` anyOf/1, `iconColor`) with `failures 0`. This is the card's observable.
- **PASS-AFTER**: `tests/merge-case.sh <dir> retired` exit 0. Untouched, edited, moved and rebase each print `validates (31 documents); 3 retired keys were already on it, left as written (heal-board.py folds them)`. The board was signed and the keys were kept as written. The untouched card shows no diff against `HEAD`, and the moved card matches B's byte for byte. Control (a stand-in validator adds one line for the working-tree board only): `FAILS validation`, exit 1.
- **Existing modes**: all 16 `merge-case.sh` modes exit 0, run one at a time. `tests/smoke.sh --only merge`: `smoke: 20 passed (sections: merge)`.
- **Docs**: `check-refs.sh` reported 288 references, 0 missing. `check-sizes.sh` reported 61 rows, 0 wrong (README `merge` `references/rules.md` 2,249, total 2,628).
- **Decided**: with K = 1 the note reads `1 retired key was already on it`. The body's wording is kept for K > 1.
- **Decided**: the side boards are pulled out of `git archive`, regular files only, because the validator skips symlinks anyway. The validator runs with the working tree's own schema, the same path as the after-run.
- Raw runs are kept off the board, in the fixer's scratch build folder: `fail-before.txt`, `pass-after.txt`, `modes.txt`, `smoke-merge.txt`.
