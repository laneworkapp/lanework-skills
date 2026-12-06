---
schema: 1
kind: comment
created:  {at: 2026-12-06T05:00:28Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T05:00:28Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: the five scripts' carry-on stderr lines go through `side_note`, at `86fe6128` on `fix-side-note`.**

- **Fail-before**: `smoke.sh --only board_writes` on the unchanged scripts (test-only commit): every broken-stderr run fails (closed exit 1, reader-less pipe exit 141 or 1 with the text on stdout, commit-board lock and save file left); every stderr-open run passes.
- **Pass-after**: static, discovery, plan, post_comment, board_writes, commit_board, cite_as, lease: 251 passed.
- **Departed from the card**: `tests/scope.sh` rows gained `board_writes` (18 rows), or its check fails once the section runs those scripts. `resolve-ticket.sh` cases move the ticket into Working by hand instead of claiming it.
- **Limit seen, unchanged**: both `interrupted` lines, the index-sync warning and the lock-wait line have no case, read in the diff only. The full run is the lead's; `scope.sh main` says full because `lib.sh` changed.
- **Not verified**: the full suite. No `docs/` page changes.
- **Attached**: [fail-before](attachments/a0828157-4b52-44cd-8919-ded23aa5da1d/blob.txt): the red run's failure list. [pass-after](attachments/731ffacb-3fa5-4325-bd98-fd75fe8ba86e/blob.txt): the green run's totals.
