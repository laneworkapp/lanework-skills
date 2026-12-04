---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:04:55Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:04:55Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**FAIL-BEFORE: the new two-write case fails against the unchanged `%m` snapshot.**

- **Command**: `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only watch`, at 550aedc4 plus only the new test block, twice.
- **Observable**: `two same-second same-size writes not both reported:` with 1 `CHANGED` line for the card where 2 are expected; section watch failed both runs (ok 1 passed, the new case is the failure).
- **Raw**: before1.log, before2.log in the fixer's scratch build folder.
