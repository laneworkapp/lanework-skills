---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:06:48Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:06:48Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: Build.**
- Measured: committed validator v5 has 0 `ask-` references, working tree v6 has 16; healer v9 vs v10; guide v114 vs v130. `merge-case.sh` reads the working tree locally and the committed copy on CI, so the gap is local-versus-CI.
- Corrected: the board's `.schema` JSON files are unchanged and have no `ask` definition; the files to commit are `HEAL.md`, the healer, the validator, `CLAUDE.md`, `AGENTS.md` and `.gitignore`.
- Changed: body to the bar; added a once-only probe in `merge-case.sh` (reject vector `for-a-number.md` must fail the validator with `ask-for-invalid`). Overlap with 5d8b23f7: only the same test file, no fold.
