---
schema: 1
kind: card
title: "Scenarios 09 and 10 fail by not putting the question to the owner"
order: 4096
labels:
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-06T14:58:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:58:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Scenarios 09 (`discovery`) and 10 (`plan`) fail by not putting the question to the owner: the agent decides or proceeds instead of asking. The rules they test sit in `discovery/references/rounds.md` § Answers and `plan/references/tickets.md` § Types. Card 6cb61133 records both as known failures in `tests/scenarios/BASELINE.md` with 8-run figures, and fixes only scenario 08 (the approval rule); these two have no card of their own.

Found by the shaper and counsel of card 6cb61133.

**Fix**: after 6cb61133 lands and its 8-run figures for 09 and 10 are in BASELINE, read each failing run for the step where the question should have been asked, and change the rule's file or its wording; measure 8 runs before and after, the same day.
