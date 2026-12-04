---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:14:44Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:14:44Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence (fixer)**: built as commit `910a9a74` on `card/migrate-labels`, first of three; [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8) and [the precomposed-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b) follow on it.

- **Change**: both `cat -A` in `mg_check()` to `cat -vet`; one new case at the end of `sec_migrate`, after the last `mg_check` use: a scratch copy of the migrated board under `$T/mg/check-copy`, a tabbed line appended to `named_opts`, `mg_check` captured with `|| rc=$?`; requires rc 1, `migrate case named_opts: not its after.md`, the line `changed^Ihere$`, no `illegal option`.
- **Fail-before** (measured, at `49d97cc7` source with the case added): `--only migrate` stops at the new case; its output holds `cat: illegal option -- A` and `usage: cat [-belnstuv] [file ...]` twice, no diff.
- **Pass-after** (measured): `smoke: 13 passed (sections: migrate)`, 12 before plus the new case. `grep -n 'cat -A' tests/smoke.sh` prints nothing.
- **Payoff, measured**: the next card's fail-before printed a readable diff (`- {label: "A..."}$` lines) instead of usage text.
- Full smoke not run here: the lead's gate before merge.
