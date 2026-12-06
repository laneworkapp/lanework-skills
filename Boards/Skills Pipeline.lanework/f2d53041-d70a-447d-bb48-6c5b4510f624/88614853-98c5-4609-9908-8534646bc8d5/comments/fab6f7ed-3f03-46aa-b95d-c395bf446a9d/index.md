---
schema: 1
kind: comment
in-reply-to: 1355e1d8-d365-4795-be3c-38cc601dae66
created:  {at: 2026-12-06T01:26:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-06T01:26:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**Yes, in one of the two heal scripts: `heal-descriptors.py` has `"Done"` written in it. `heal-board.py`, and this board's own healer, do not.**

- **Where**: it is a key in that script's table of lane wording that earlier templates shipped, listed by lane title beside the other pipeline lanes. The current wording it compares against is read from the lane templates, where Done is a row too.
- **So**: that script recognises a lane by its title. A lane renamed from Done would not be matched by that entry (read from the code, not run).
- **This card**: its test greps the script's output for the line about the fixture's Done lane. The fault is only that the test stops before saying which line was missing.
