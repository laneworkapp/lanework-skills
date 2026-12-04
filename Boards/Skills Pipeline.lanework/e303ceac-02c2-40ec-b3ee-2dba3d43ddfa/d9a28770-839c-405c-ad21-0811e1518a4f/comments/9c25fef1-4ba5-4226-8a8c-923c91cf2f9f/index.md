---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:25:41Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:25:41Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan and decisions (fixer, branch card/merge-ask).

- Test first: a new card AK with one `ask` comment in tests/merge-case.sh (every-row modes). Side A (earlier) adds option C and rewords the body; side B (later) sets `for: [bob, carol]`. Expected: later key whole in place, earlier key whole in the merge comment.
- Fix: an `ask` branch for comments in `merge_doc`, beside `title` and `rel`/`to`. The loss is recorded whenever the losing side's key differs from the kept one, so a later removal quotes the earlier edit and an earlier removal against a later edit loses nothing.
- Decision: the loss line is "The ask: kept the later key; the earlier is below." with the earlier `ask:` lines as the fenced text.
- Decision: rules.md gets one Content row; README § Sizes for merge updated to match `wc -w` (rules.md 2,168, total 2,547).
