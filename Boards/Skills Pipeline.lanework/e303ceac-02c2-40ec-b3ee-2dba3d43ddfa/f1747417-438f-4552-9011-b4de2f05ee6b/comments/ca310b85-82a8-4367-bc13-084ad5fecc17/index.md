---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:56:27Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:56:27Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**EVIDENCE: `watch-boards.sh --check` is built on `build-fswatch-check` at 03508390; the scoped smoke run is green, 40 passed.**

- **Measured, FAIL-BEFORE**: `--only merge` on unchanged source: all four new `--check` rows red (`not a board` naming the state file or `--skills`, where the row wants exit 2 with the usual message or exit 0). Attached: smoke-before-merge.txt.
- **Measured, PASS-AFTER**: `--only static,watch,merge` (the line `tests/scope.sh main` prints): `smoke: 40 passed`, exit 0. The four rows are ok 39; the usage-text case with the new `[--check]` pattern is ok 18. An earlier run of the same line died in `merge-retired` cleanup (`rm: Directory not empty`) before reaching the new rows; the rerun passed it (ok 34), so that was a flake. Attached: smoke-after.txt.
- **Measured**: `tests/check-sizes.sh` 67 rows, 0 wrong; `tests/scope.sh --check` exit 0; `zsh -n` clean. A real `--check` run on a throwaway board: with `fswatch`, exit 0, silent, no state file; with `PATH=/usr/bin:/bin`, `needs fswatch (brew install fswatch)`, exit 2.
- **Not run**: the full suite, and the `braces` section (the lead's).
- **Owed after rebase**: recount `README.md` § Sizes (watch total 2,583 here) with `wc -w`; the Add Context and `build-sweep-rules` branches change the same rows.
