---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:35:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:35:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: subtract the 31 code points in `extends()`, with one fixture per path; no open call.**

- **Corrected**: on the count path the old script does not take the 25-character label as an option. The key rule refuses it and the whole comment is skipped as `ask-label-invalid`.
- **Measured**: scan of 1,111,936 code points (Swift 6.4.2, Python Unicode 16): the script joins exactly these 31 that Swift does not. The other way: 42 unassigned plus 27 prepend characters. Counsel named only the 42; the 27 are already handled by `inexact()`, so counsel's "back if" on an outside difference is read as not met.
- **Measured**: with the change on a scratch copy, all 59 fixtures keep their outcome and both new bodies turn out as the body says.
- **Changed**: body rewritten to the bar; Risks reworded as counsel asked.
