---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:51:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:51:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: rewrite the one `fswatch` bullet in `arming.md` as the counsel record decides, then recount README § Sizes.**

- **Files**: `skills/watch/references/arming.md`, `README.md` (`watch` rows).
- **No new smoke case**: the card says so. The existing no-`fswatch` case in `--only merge` covers the kept refusal.
- **Before-evidence**: the card's `grep` for `sleep|poll` and a run with `fswatch` off `PATH`.
- **Verify**: the same `grep`, a byte match of the quoted message, `--only merge`, `tests/check-sizes.sh`, `tests/check-refs.sh`.
