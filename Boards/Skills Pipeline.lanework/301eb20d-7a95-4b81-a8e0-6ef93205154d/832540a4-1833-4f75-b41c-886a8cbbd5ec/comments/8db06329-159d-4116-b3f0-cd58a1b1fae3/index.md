---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:06:47Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:06:47Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: Build, narrow.**
- Checked: no shared state found. Scratch dir is per run; the case writes `merge-<mode>` only; the driver is set with local `git config`; the global git config has no merge, rerere or driver key; no clock or sleep in the case.
- Found: the merge step only asserts a non-zero exit with output discarded, so any git failure (not a conflict) stops later at the control with a misleading message. That is the likeliest cause, not shown.
- Changed: body to the bar; proposal is capture and assert `CONFLICT`, dump output, status and unmerged paths on a miss; fail-before uses a stub git. Evidence still needed: the merge output from a stopped loaded run.
