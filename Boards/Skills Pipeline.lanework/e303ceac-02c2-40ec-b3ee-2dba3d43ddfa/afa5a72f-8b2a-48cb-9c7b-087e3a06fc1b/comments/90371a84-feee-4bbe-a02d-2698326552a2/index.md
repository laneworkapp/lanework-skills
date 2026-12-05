---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:42:19Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel build"}}
modified: {at: 2026-12-04T23:42:19Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel build"}}
---
**START: add counsel to the work skill, wire it into lead, team, sweep and watch**

- **Scope**: a new reference and two templates in `skills/work`, edits to `tiers.md`, `lead.md`, `team.md`, `sweep.md`, `companions.md`, `farmed-prompt.md`, `SKILL.md`, `watch/references/responding.md`, README sizes.
- **Verify**: `tests/smoke.sh` green, with `check-refs.sh` and `check-sizes.sh`.
- **Where**: `main`, prose only.
