---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:58:19Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:58:19Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written in the body; recommendation Build, after row 3 lands.**

- **Dependency**: not before row 3 of the text cut lands. This card edits none of row 3's files, and its figures mean something only on `main` with row 3.
- **Scope**: `board-kinds.md` Approved row, `docs/skills/work.md` Approved row, `tests/scenarios/BASELINE.md` (verdict rule and 8-run figures for 08, 09, 10). 09 and 10 need a card of their own; this card lists them as known failures.
- **Claims checked on main**: the board-kinds row, the BASELINE "no known baseline failures" line and the scenario files are as the counsel record says. Found beyond it: the same "go-ahead" wording sits in `lanework/templates/pipeline-lanes.md` (the Approved lane body written onto new boards, which an agent reads on the build path) and in two strings of `heal/scripts/heal-descriptors.py`. Not taken on here: the heal matches old lane text, so a change needs its own care and card.
- **Second label**: `lanework`, to be added by the lead.
- **Open calls**: none.
