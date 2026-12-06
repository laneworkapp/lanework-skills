---
schema: 1
kind: comment
created:  {at: 2026-12-06T03:40:15Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T03:40:15Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build, wider than the card says: ignore `__pycache__/` in git, and make `usage_guard` skip what is not a file; the `compact_form` guard stays the one check that names a stray folder.**

- **Approach**: `__pycache__/` in `.gitignore`. `check()` in `tests/scope.sh` lists files with `--exclude-standard`, so the folder drops out of both modes; `tests/scope.sh` itself is not edited. Second, the `ug_s` loop of `sec_usage_guard` skips an entry that is not a regular file. Reason: one rule in one place; no other check may trip on the folder.
- **Claims to correct** (read on main, not run):
  - True: `scripts` in `check()` holds every listed `skills/*/scripts/*`, `*` crossing `/`; `open(...).read()` on a `.pyc` raises `UnicodeDecodeError`, uncaught. A decodable one would still be "a script no row matches".
  - Missing: scope mode calls `check()` too, so `tests/scope.sh main` dies with no line printed, against its "Never no run".
  - Missing: static is not alone. `sec_usage_guard` globs `*/scripts/*`, execs the folder, reports "exits 0, want 2". `sec_compact_form` fails on purpose ("a script left __pycache__ in the skill tree"); it still will, and the body says so.
  - Not affected: the syntax loops of `sec_static` (`*.sh`, `*.py`), `check-refs.sh`, `check-sizes.sh`. No `tests/check-docs.sh` exists.
- **Not**: skipping non-text files in the check. Alone it leaves the "no row matches" gap, and it would hide an unmapped binary under `scripts/`. Not loosening or removing the `compact_form` guard: it holds the scripts' `python3 -B` rule. Not deleting folders from the runner.
- **Split and order**: one worker, one branch. Depends on none of the five fixes in build. No open branch has a hunk in `sec_static` or `sec_usage_guard`; it may join any landing batch.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: two cases, each red before its fix, raw output attached.
  - `sec_static`, in the scratch repo `$SR`: a non-UTF-8 `skills/<skill>/scripts/__pycache__/x.pyc` → `--check` exits 0 and scope mode prints its line. Control: the same bytes under a name not ignored → `--check` fails.
  - `sec_usage_guard`: the loop over a scratch copy of the skills tree holding `scripts/__pycache__/` passes. Never a folder planted in the checkout; never a nested `smoke.sh` run (the run lock would wait on itself).
  - Every smoke edit inside those two functions → `tests/scope.sh` names `static,usage_guard`. A line outside a section → full is owed.
- **Open calls**: none
- **Back if**: a case needs a top-level helper or an edit to `tests/scope.sh`; another check is found to trip on the folder.
