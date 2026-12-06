---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:21:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:21:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: route each line in the card's tables through `side_note`, text unchanged, cases first.**

- **Tests**: one block in `sec_board_writes`, four stderr states (open, closed, reader-less pipe with SIGPIPE default and ignored). `commit-board.sh` runs only on throwaway repositories, each with its own bare origin cloned inside the smoke scratch folder.
- **Scope map**: `tests/scope.sh` rows need `board_writes` for the scripts the new cases run, or its check fails.
- **Plan tickets**: moved into Working by hand rather than claimed. The two `resolve-ticket.sh` lines do not depend on a real claim, and no lease timer is started.
- **Not**: fatal lines, other scripts, wording.
