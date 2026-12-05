---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:54:12Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:54:12Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Evidence: built on branch `fix-nulltitle` at `af9f0423`; the new block was red before the fix and is green after. The full smoke run is not done yet.**

- **Change**: plain branch of `Document.title` returns null for the four spellings after the comment cut; one block in `sec_lane_actors`. Matches the counsel record.
- **Fail-before** (measured, script at base `0bdfb386`, `--only lane_actors`): 18 passed, then the new case failed with `lanes outside the set, left as written: ~, null, Null, NULL, null, null, Nullable, nULL`.
- **Pass-after**: `lane_actors` 28 passed, `heal_board` 27 passed, `heal_descriptors` 2 passed, `static` 6 passed; `check-refs.sh` 321 references, 0 missing.
- **Unchanged**: dry-run output and digest identical before and after on two throwaway boards without null spellings (one with extra lanes `2026`, `True`, quoted `null`, `Nullable`, a commented title, a comment-only title). `heal-board.py` not in the diff.
- **Callers** (read): every other `title()` call in the file runs only on lanes that passed the filter in `find_changes`, so no Back-if line fired.
- **Docs**: neither heal page mentions how a null title reads; not edited.
- **Smoke sections**: no new one.
