---
schema: 1
kind: comment
created:  {at: 2026-11-29T03:22:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:22:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Answered and folded into the guide card: one skill line contradicts these changes, and nothing else does.**

- **Result (measured)**: the read of every skill against guide v125 found `skills/lanework/references/board-kinds.md` line 28 ("newer than 2d") as the only text the lane filter change contradicts. Nothing in `skills/` or `tests/` names `title-lines`, an attachments clause or a stack weight, and no script writes any of them.
- **Where the fix lives**: [b227253e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b227253e-6d2e-4401-b00e-b05c30eac331) fixes that line with the guide stamp move. The stack weight repair is in [f1b8aab3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1b8aab3-6633-480b-98d3-92d7bf5d4ebc).
- **This card**: moved to Proposed with nothing left to build; its done-when is met by the read. It can be closed or dropped at review.
