---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:13Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:13Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**The fault reproduces: a Proposed lane whose title line has a trailing `# gate` comment is left out of the dry run without a word.**

**Decided**: `title()` and `order()` drop a trailing YAML comment as YAML does. The dry run names the lanes outside the matched set on one info line.
**Rejected**: a skip line per unmatched lane, because lanes outside the set such as Rejected and Deferred are there on purpose and would add noise to every run.
**Evidence**: On a founded pipeline board with `title: "Proposed"   # gate` and an empty body, the board's validator reported 0 failures. `heal-descriptors.py` printed `0 changes in 0 files`. The same board without the comment printed `lane Proposed: fill-body`.
