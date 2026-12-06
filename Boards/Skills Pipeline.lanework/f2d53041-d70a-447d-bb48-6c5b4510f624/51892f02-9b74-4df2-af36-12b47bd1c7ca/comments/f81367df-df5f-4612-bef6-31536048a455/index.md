---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:59:12Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:59:12Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: confirmed for a lane and a board; replace the guard's body-text test with what this call wrote. Recommend Build, after the merge loss card.**

- **Decided**: the change is `lanework-merge.py` and smoke only; the title rows in `rules.md` and the docs page already say it.
- **Decided**: one worker with the added-on-both-sides card, one landing branch, two commits, one run.
- **Rejected**: a loss line or stop, and a second mechanism beside the merge loss card.
- **Differs from the counsel record**: its red case "both bodies changed with a clean merge" is green today, because the body-merge branch writes the section itself. The body lists it as a pin.
- **Accepted limitation**: the driver was not run; git's text merge was stubbed.
- **Evidence**: `merge_doc` called directly. Title changed on both sides with an earlier heading: bodies equal or one side changed loses the title with 0 losses; without the heading it is kept.
- **Open calls**: none.
