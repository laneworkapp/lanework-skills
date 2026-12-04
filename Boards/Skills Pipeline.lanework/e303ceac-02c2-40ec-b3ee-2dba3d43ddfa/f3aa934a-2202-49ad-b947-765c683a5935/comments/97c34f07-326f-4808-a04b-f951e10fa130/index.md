---
schema: 1
kind: comment
created:  {at: 2026-12-04T19:01:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T19:01:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Plan (fixer): tests first, then the fix.**
- Tests: `tests/merge-case.sh` wording check now matches `Comment <id>: kept the later ask (<stamp>, <name>); the earlier (<stamp>, <name>) is below.`; a second question card (AK2) with equal stamps on both sides, in merge, rebase and nodriver (ours stays whole, theirs quoted; ours is B in a rebase).
- Fix: `merge_doc` builds the ask loss line like the body-loss line from `stamp_desc` of both sides; the `ask` row of `rules.md` gains the tie clause; README Sizes merge rows.
