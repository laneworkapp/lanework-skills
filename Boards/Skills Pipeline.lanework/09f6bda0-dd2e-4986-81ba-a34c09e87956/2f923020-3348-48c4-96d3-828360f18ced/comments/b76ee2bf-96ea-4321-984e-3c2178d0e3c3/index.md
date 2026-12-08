---
schema: 1
kind: comment
created:  {at: 2026-12-07T19:25:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T19:25:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**`main` was red from the first batch's merge until `26c9cbda`: the lease case I added reused the helper name `moved`.**

- **Effect**: `static` failed on the scope check and `tests/scope.sh main` answered `full` for everything. The scripts themselves were not affected.
- **Missed because**: only `--only lease` ran after the case was added.
- **Fix**: helper renamed; `static,lease` 79 passed, scope check clean, pushed.
- **Discovery batch**: reviewed and approved at `c8e830d4`; on a landing branch (`ebc4441b`) running the sections it has not had.
