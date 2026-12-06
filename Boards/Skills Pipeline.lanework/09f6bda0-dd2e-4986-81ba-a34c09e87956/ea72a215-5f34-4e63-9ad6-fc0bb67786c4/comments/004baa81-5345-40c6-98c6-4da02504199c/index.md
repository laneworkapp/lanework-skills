---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:49:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:49:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**START: building the Add Context rule and the three script changes on branch `add-context`, by a worker in its own worktree.**

- **Order**: `lib.sh` test first, then the three scripts with their smoke cases, then the text.
- **Lands**: one commit on `main` after the sections `tests/scope.sh` names pass.
