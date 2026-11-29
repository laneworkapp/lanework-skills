---
schema: 1
kind: comment
created:  {at: 2026-11-29T03:22:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:22:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Shaped and moved to Proposed: the read against guide v125 found one contradicting skill line, so this is a small card.**

- **The diff (measured)**: a v122 guide from the app repo history against this board's v125 guide is 61 diff lines in four hunks: date filter clauses use `days`, `due` gains `within` and `overdue`, the attachments clause is a boolean with no `op`, and List lanes take `title-lines`.
- **What contradicts (measured)**: only `skills/lanework/references/board-kinds.md` line 28, which says "newer than 2d". A grep of `skills/` and `tests/` for filter clauses, `title-lines`, attachments clauses and filter presets found nothing else.
- **Scripts (measured)**: on a throwaway board, filing a card, posting a comment, posting an ask and moving a card validated with 0 failures and 0 deprecations under both this board's schema and the app's current one.
- **Folded in**: [079b8def](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/079b8def-d033-416a-92fa-24c7c02cfd68), whose question this read answers.
- **Order**: builds after [f1b8aab3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1b8aab3-6633-480b-98d3-92d7bf5d4ebc) merges, since that card moves the heal stamp and the same `CLAUDE.md` line.
- **Outside the card**: this board's `.schema/*.json` files are older than its guide and accept the retired filter spellings; that is the app's file set.
