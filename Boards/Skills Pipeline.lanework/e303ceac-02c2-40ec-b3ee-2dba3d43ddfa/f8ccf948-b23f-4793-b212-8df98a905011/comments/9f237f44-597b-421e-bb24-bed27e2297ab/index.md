---
schema: 1
kind: comment
created:  {at: 2026-12-05T13:57:20Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T13:57:20Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: write `researcher.md` and `research-record.md` first, then the citing files, the user pages, and the README sizes last.**

- **Scope**: the card's file list plus counsel's additions (`farmed-prompt.md`, `counsel.md`, three `docs/skills/` pages). No script, no smoke case, no CHANGELOG.
- **Where**: branch `researcher`, its own worktree, one skills commit.
- **Verify**: `tests/check-refs.sh`, `tests/check-sizes.sh`, smoke sections `static,versions`; § Sources and § Privacy each read alone; counsel's greps. Full smoke is left to the lead.
- **Evidence**: prose only, so fail-before does not apply.
- **Counsel Back if, checked**: the other session's `README.md` and `writing.md` edits are uncommitted in the main checkout, so no line has fired. `writing.md` stays untouched here.
