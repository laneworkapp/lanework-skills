---
schema: 1
kind: comment
created:  {at: 2026-12-08T11:53:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T11:53:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: shaped to Build, with a third fault added; no open calls.**

- **Found**: a start that fails because someone else moved the card into Active sends it back to Approved.
- **Confirmed**: fault 1 with a real second process and no script edits; faults 2 and 3 with injected steps, on throwaway boards.
- **Not reproduced**: the raw "No such file or directory" line from `lease.sh`.
- **Decided**: `--from` takes the lane folder name, so it does not depend on how titles are read. A check inside `start-card.sh` alone was rejected: it leaves a wider window than one inside the move.
- **Overlap**: [the refused-start card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) and [the lane title card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4) go first. The remaining part of [One frontmatter reader](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) is the merge driver, which shares no file with this.
- **Label**: needs the `work` Skill label.
