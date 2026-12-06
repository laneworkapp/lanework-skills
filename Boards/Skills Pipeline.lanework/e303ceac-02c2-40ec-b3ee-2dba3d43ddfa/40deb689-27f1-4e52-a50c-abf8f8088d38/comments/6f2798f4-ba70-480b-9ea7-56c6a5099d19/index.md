---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:57:01Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T10:57:01Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build the fold as the body has it, in three small hunks placed clear of the `guide-floor` branch**

- **Approach**: the shape record holds; neither of its Back-if lines fired. `main` at `1457fde0` still has the shape loop, the dedupe and the give-it-alone rule as that record read them, and `FORS` still feeds the key (`KA`), `waiting` and the old form's line 1 unchanged after the two landed cards. Scope is right as written: nothing to add, nothing to drop. Three hunks, each placed so `guide-floor` (which rewrites much of `post-ask.sh` and `sec_post_comment`) rebases over them without a conflict:
  - **Code**, `skills/work/scripts/post-ask.sh`: the fold inside the shape loop (the `ANY=""; for h ...` lines). The loop's `done` line, the dedupe comment under it, the dedupe line and the give-it-alone line stay byte for byte: `guide-floor` rewords that comment.
  - **Header**, same file: the lower-case sentence goes into the clause that describes `for` from `--for` (the line that opens `never both)`), not onto the repeated-handle sentence the body names. `guide-floor` rewrites that sentence and the lines above the `for` clause; the clause line and the one above it are untouched there.
  - **Docs**, `docs/scripts/work.md`: the `--for` row of the `post-ask.sh` inputs table. `guide-floor` does not touch that row or its neighbours.
  - **Smoke**, `tests/smoke.sh` `sec_post_comment`: one new block with its own fixture names and `ok` lines, between the `ok` that ends `post-ask.sh on an LF card with exact fences` and the comment that opens the not-UTF-8 cases. No edit to the `GateRepeat` block or its `ok` line: `guide-floor` changes both.
- **Not**: not the old-form case folded into another `ok`. It gets an `ok` line of its own, so `guide-floor`, which removes the old form and refuses a board below guide 130, can drop that one case whole at its rebase; the key-gate cases stay. Not a `lib.sh`, `writes.md` or `ask-key.py` edit. Not a `CHANGELOG.md` entry here: it is written at release.
- **Split and order**: one worker, one branch from `main`. Two commits: the smoke cases alone first (red), then the script, header and docs. May share a landing branch and its one run with another approved card that edits `post-ask.sh`. Lands before `guide-floor` rebases.
- **Tier**: sonnet
- **Review**: standard. No trigger holds: no persisted-data shape changes, only the case of one reserved word.
- **Verify**:
  - Red first, on the smoke-only commit, `tests/smoke.sh --only post_comment`: (1) `--for Anyone` and `--for ANYONE` on a v130 board: comment `  for: anyone`, card `waiting: {for: anyone,`, the typed spelling in neither file; (2) `--for Anyone` with two options on a board below the key gate: line 1 opens `@anyone`, `waiting` says `anyone`; (3) `--for Anyone --for anyone`: exit 0, one handle, `anyone`. The red log shows each of the three failing, not only the first: name every failing case before the exit, as the fence and UTF-8 cases do.
  - Green before and after, pins: `--for Anyone --for kim` exit 2 with the board byte-identical; `--for Kim` written `Kim`.
  - Before merge, the sections `bash tests/scope.sh main` prints on the branch. From the map row for `post-ask.sh` that is `static` plus `board_writes braces cite_as commit_board compact_form discovery filing_defaults founding headers label_kinds lane_actors lease lint_ask lint_leases lint_stamps lint_symlinks lint_waiting plan post_comment signature start_card usage_guard watch`. A smoke line added outside `sec_post_comment` turns it into `full`.
- **Open calls**: none
- **Back if**:
  - the fold needs a change to the `done` line, the dedupe or the give-it-alone line
  - `tests/scope.sh main` prints `full` or a section outside the row above
  - `guide-floor` lands on `main` before this branch: the old form is then gone and case (2) with it
  - a reader in the skills is found to compare `waiting.for` or `ask.for` to `anyone` by exact case and to pass today only on the typed spelling
