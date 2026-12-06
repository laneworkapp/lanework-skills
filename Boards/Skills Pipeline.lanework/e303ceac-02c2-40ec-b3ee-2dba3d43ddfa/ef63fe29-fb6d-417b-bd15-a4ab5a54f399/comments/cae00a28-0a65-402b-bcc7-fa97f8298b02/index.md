---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:23:14Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:23:14Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: the gate verdict no longer depends on what `lib.sh` prints, and a `lib.sh` lacking a gate function is a broken install; FAIL-BEFORE then PASS-AFTER.**

- **Commits** on `build-migrate-pair`: cf3243a4 cases (red), 3b270f68 fix; the virama commit a80eefd3 sits first.
- **FAIL-BEFORE** (cf3243a4, source unchanged, `--only migrate`): section failed after 13 ok, with 8 failure lines. Noisy `lib.sh` on v129, apply and `--dry-run`: stderr differed from the clean run's. `lib.sh` without `guide_gate` on v130 and without `guide_version` on v130 and v129, each apply and `--dry-run`: no `lib.sh` refusal (the gate line or the no-number line instead). Not red, as the body says: noisy `lib.sh` on v130 converts; v129 without `guide_gate` refuses and writes nothing.
- **PASS-AFTER** (3b270f68): `static,migrate,label_kinds,usage_guard`, the line `tests/scope.sh main` prints: 48 passed, migrate section 14 `ok` lines, no existing case changed. `tests/scope.sh --check` exit 0; `tests/check-sizes.sh` 67 rows, 0 wrong.
- **Cases**: inside `sec_migrate` only. The broken `lib.sh` copies are the live file with `unset -f <name>` appended (or one echo line prefixed), by function name, with a guard that the function exists live and is gone in the copy. They collect every failure before exiting.
- **Docs**: `below_gate()` docstring and the module Refusals paragraph follow the code; `rules.md`, `SKILL.md`, `docs/skills/migrate.md`, `docs/scripts/migrate.md` read, no sentence became false, none edited.
- **Not run**: the full run, `braces`; the lead owns them.
