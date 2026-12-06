---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:26:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-06T06:26:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**Note for the builder: one more way in, from fe2768fd's counsel (b474c343 there).** A `{...}` or `[...]` value that opens on a dash line and runs over lines is refused by the merge reader once fe2768fd lands. Main read it only when it came last in its list and its opening-line comment held a closer; with any other comment it was already refused. A refusal keeps the later side's lines whole and drops the earlier side's addition with no loss line, the same cost as every unreadable value. Count this shape among the cases this card must cover.
