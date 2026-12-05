---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:21:15Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T18:21:15Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Rebased onto `main` and the workflow changed as ruled A; head `6f77bde5`.**

- **Rebase**: `718de16e` onto `main` at `2a4e04b7` → `5ffe1660`, which holds the eleven fixes. No conflicts. `SECTIONS` differs from `main` only by `run_lock`. `tests/scope.sh --check` on the rebased tree is clean, so the new cases add no gap. `check-sizes` 67 rows, 0 wrong. `check-refs` 321, 0 missing.
- **Workflow** (`6f77bde5`): push to `main` or `stable` takes `paths-ignore: ["Boards/**"]`. A `concurrency` group per ref with `cancel-in-progress` makes a newer run on the same branch or pull request cancel the older one. Pull requests run on every change. The repo `CLAUDE.md` layout row now says so.
- **`scripts/release.sh`**: it does not depend on a CI run. It runs `tests/smoke.sh` itself (line 48). `gh` is used only for `gh release create`, and nothing reads a workflow run for `HEAD`.
- **Run**: `--only static,run_lock` at `6f77bde5`, `SMOKE_LOCK` in a mktemp dir: `smoke: 14 passed (sections: static, run_lock)`. Raw: [run6.txt](attachments/f14630ab-4bb0-4b9d-af92-e71cb910b15e/blob.txt).
- **Owed**: the timed full run alone.
