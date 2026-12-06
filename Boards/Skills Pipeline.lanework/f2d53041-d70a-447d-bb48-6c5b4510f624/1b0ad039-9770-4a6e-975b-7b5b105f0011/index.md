---
schema: 1
kind: card
title: "A stray __pycache__ folder fails static, usage_guard and tests/scope.sh"
order: 34816
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T02:56:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**A stray `__pycache__` folder under `skills/*/scripts/` makes three test checks fail or die: the `static` section, the `usage_guard` section, and scope mode of `tests/scope.sh`; the fix is to ignore the folder in git and to make `usage_guard` skip what is not a file.**

## What is wrong

A Python run without `-B` leaves `skills/<skill>/scripts/__pycache__/` behind. `.gitignore` lists only `.DS_Store`, so git counts the folder as a script. Three places trip on it (read on main, not run):

- `check()` in `tests/scope.sh` takes every listed file matching `skills/*/scripts/*` (`git ls-files --cached --others --exclude-standard`; `*` crosses `/`) as a script and reads each such script as text; that read raises an uncaught `UnicodeDecodeError` on a `.pyc` that does not decode. One that did decode would still be "a script no row matches". `sec_static` runs `tests/scope.sh --check`, so `static` fails. Scope mode (`tests/scope.sh main`) calls the same `check()`, so it dies with no line printed, against its "never no run" rule.
- `sec_usage_guard` globs `*/scripts/*`, execs the folder and reports "exits 0, want 2".
- `sec_compact_form` fails on purpose: "a script left __pycache__ in the skill tree". It guards the scripts' `python3 -B` rule.

Not affected: the syntax loops of `sec_static` (`*.sh`, `*.py` globs), `check-refs.sh`, `check-sizes.sh`. There is no `tests/check-docs.sh` on main.

Reported by the main session on 2026-12-05: three such folders (heal, merge, migrate) appeared in the main checkout after a run without `-B`, and runs there failed until they were deleted. Not reproduced for this filing.

## Proposal

- Add `__pycache__/` to `.gitignore`. `check()` lists files with `--exclude-standard`, so the folder drops out of both modes of `tests/scope.sh`, which is not edited.
- In the `ug_s` loop of `sec_usage_guard`, skip an entry that is not a regular file (`[ -f "$ug_s" ] || continue`). One rule in one place: no other check may trip on the folder.
- The `compact_form` guard stays as is. A run that includes `compact_form` still fails on a stray folder, on purpose: it is the one check that names it.

Not: skipping non-text files in `check()`. Alone it leaves the "no row matches" gap and would hide an unmapped binary under `scripts/`. Not loosening or removing the `compact_form` guard. Not deleting folders from the runner.

## Files

| path | change |
|---|---|
| `.gitignore` | add `__pycache__/` |
| `tests/smoke.sh` | `sec_usage_guard`: skip a non-file entry; one new case each in `sec_static` and `sec_usage_guard` |

No file under `skills/` changes, so no `docs/` page and no CHANGELOG entry is owed.

## Verification

Two new cases, each red before its fix, with the raw red and green output attached at build time.

- `sec_static`, in the scratch repo `$SR`: a non-UTF-8 `skills/<skill>/scripts/__pycache__/x.pyc` with `__pycache__/` ignored → `tests/scope.sh --check` exits 0 and scope mode prints its line. Control: the same bytes under a name not ignored → `--check` fails.
- `sec_usage_guard`: the loop run over a scratch copy of the skills tree (`GUARD_DIR`) holding `scripts/__pycache__/` passes. Never a folder planted in the checkout; never a nested `smoke.sh` run (the run lock would wait on itself).
- Sections: `tests/scope.sh` names `static,usage_guard` for edits inside those two functions; a line outside a section means the full run is owed.

## Done when

- With a `__pycache__/` folder holding a `.pyc` under a skill's `scripts/`, `tests/scope.sh --check` exits 0, scope mode prints its line, and `usage_guard` passes.
- The `__pycache__` line of `sec_compact_form` is unchanged in the diff.
- Each new case is red with its fix taken out, green with it.

## Risks

- An ignore rule keeps a stray folder from being staged, but `git status` no longer shows it, so `compact_form` is the only place that reports one.
- A case needing a top-level helper or an edit to `tests/scope.sh` is out of this card's plan: back to counsel.

## Open calls

None.

## Recommendation

Build. Tier: sonnet, review: standard. One worker, one branch. It depends on none of the five fixes in build (`fix-heal-bom`, `fix-label-read`, `fix-restamp`, `fix-side-note`, `fix-utf8`): no open branch has a hunk in `sec_static` or `sec_usage_guard`, so it may join any landing batch. Back to counsel if a case needs a top-level helper or an edit to `tests/scope.sh`, or another check is found to trip on the folder.
