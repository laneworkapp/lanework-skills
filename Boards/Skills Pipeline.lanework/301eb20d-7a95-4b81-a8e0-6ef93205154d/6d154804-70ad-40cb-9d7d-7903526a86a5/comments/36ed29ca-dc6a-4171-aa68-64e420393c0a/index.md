---
schema: 1
kind: comment
created:  {at: 2026-12-02T12:28:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:28:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
SHAPED. The body now carries the proposal: drop a leading byte-order mark in `fm_value`, one function in `lanework/scripts/lib.sh`, with one smoke case.

Measuring it narrowed the fault I filed: a marked file reads wrong only under the C locale (a scheduled job, CI), and reads correctly in a normal UTF-8 terminal. Low risk, no open questions. Moved to Proposed for review.
