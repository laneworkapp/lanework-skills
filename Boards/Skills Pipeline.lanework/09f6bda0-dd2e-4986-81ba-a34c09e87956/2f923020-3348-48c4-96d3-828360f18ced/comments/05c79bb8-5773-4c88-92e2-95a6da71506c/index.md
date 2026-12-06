---
schema: 1
kind: comment
created:  {at: 2026-12-06T17:19:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T17:19:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: part 1 of the plan (counsel record e7ce9885): the module, the shape file, fixtures, the smoke section and the `lib.sh` wrappers, with no behaviour change.**

- **Scope**: `skills/lanework/scripts/frontmatter.py` (recognizer: accepted or refused with rule id and line, each top-level key's line span; values read by the transcribed validator reader moved out of `ask-key.py`), the shape file, accepted and refused fixtures (one per rule, including `indent` and `blank-line`), one smoke section, and `lib.sh` wrappers that no script calls yet. Parts 2 to 4 are separate STARTs.
- **Verify**: the sections `tests/scope.sh main` names, plus the new section. Accepted, app-written, founded and template fixtures pass the gate with values equal to the validator's reading; every refused fixture is refused under its rule id. Red before, green after.
- **Where**: worktree `.claude/worktrees/gate-part1`, branch `gate-part1`, off main. Rebases onto the 388cb34b and ed1f335f landings before its own landing.
