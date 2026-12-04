---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:04:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:04:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan (fixer)**: first of three commits on `card/migrate-labels`, ahead of [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8) and [the precomposed-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b).

- **Test first**: one new case at the end of `sec_migrate`, after the last `mg_check` use: copy the migrated board under `$T/mg`, rewrite one case's comment there with a tab in it, run `mg_check` on the copy with output captured and `|| rc=$?`; require rc 1, a `migrate case` line, a `$` line end, no `illegal option`.
- **Fail-before**: `--only migrate` with `cat -A` still in place; expected observable: the new case fails on `illegal option`.
- **Fix**: both `cat -A` in `mg_check()` to `cat -vet`. Then `--only migrate` green, `grep -n 'cat -A' tests/smoke.sh` empty.
