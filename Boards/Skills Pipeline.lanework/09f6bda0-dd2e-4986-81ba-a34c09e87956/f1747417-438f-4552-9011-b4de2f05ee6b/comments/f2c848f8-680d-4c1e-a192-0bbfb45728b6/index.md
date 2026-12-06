---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:54:53Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:54:53Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**COUNSEL: build now from `main`, one sonnet worker on its own branch; no branch in flight touches `watch-boards.sh` or `arming.md`, and the three shared files resolve by rebase and a recount.**

Build stage. Follows [the shape record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1747417-438f-4552-9011-b4de2f05ee6b/ac504233-bc38-4844-ae5a-1f6b1cace89a), which stands. Read from `main` and the nine build worktrees; nothing run.

- **Approach**: the body as written. `--check` exits 0 silent: no stdout, no stderr. `--check` anywhere but first is not parsed as the flag, as the usage line says.
- **Not**: waiting for [the Add Context card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ea72a215-5f34-4e63-9ad6-fc0bb67786c4). Its edits to `docs/scripts/watch.md` (`arm-pass.sh`) and `tests/smoke.sh` are in other sections.
- **Split and order**: one worker, tests first and red. Whichever lands second rebases:
  - `README.md` § Sizes: the `watch` total and summary row are also changed by the Add Context card, and the summary row sits beside the `work` row that `build-sweep-rules` changes. Never merge the numbers: recount with `wc -w`.
  - `tests/smoke.sh`: `build-merge-reader` appends at the end of `sec_merge`. The new cases go right after the no-`fswatch` case, not at the end.
  - The fix branches (`fix-heal-bom`, `fix-label-read`, `fix-restamp`, `fix-side-note`, `fix-utf8`), `build-guide-leftovers` and `build-migrate-pair`: other hunks of `tests/smoke.sh` only. No wait.
- **Tier**: sonnet
- **Review**: standard
- **Verify**:
  - The four `--check` rows of the body in `sec_merge`, each red on `main`. The stub `fswatch` leaves a marker if run: no marker, no state file, no `.skills` file.
  - The usage case in `sec_watch` runs only where `fswatch` is installed: run `watch` there, not `merge` alone.
  - The Monitor command line in `arming.md` § Monitor is byte for byte as before.
  - `tests/check-sizes.sh` after the last rebase, not before it.
- **Open calls**: none
- **Back if**:
  - a refusal can only be made after the first snapshot or the `.skills` write
  - the Monitor command line has to change
  - the Add Context build changes `arming.md` or the `watch-boards.sh` section of `docs/scripts/watch.md`
