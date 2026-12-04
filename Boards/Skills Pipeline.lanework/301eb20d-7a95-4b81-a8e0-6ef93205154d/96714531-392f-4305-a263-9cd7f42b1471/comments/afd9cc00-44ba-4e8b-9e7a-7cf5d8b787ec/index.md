---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:06:44Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:06:44Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: Build, with ed717d37 folded in.**
- Checked: both scripts match the session exactly (`ses == "merge"`, `s != "merge"`); the blocks use only `merge` and `Lanework Pitwall`, so a prefix or case-fold match passes by reading. Real-then-merge is handled by both scripts (`st_sess` keeps the earlier real comment).
- Changed: body to the bar; added a `Merge` (case) near-miss beside `merged`; named the scratch-copy mutant repro; folded the `row()` fix of ed717d37 in (same two smoke blocks, one fixer).
- Not run: the 14 of 14 and 43 of 43 counts (no smoke run allowed here).
