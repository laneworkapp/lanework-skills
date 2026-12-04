---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: `move-card.sh --clear-waiting` removes `waiting` though `writing.md` forbids it, and `resolve-ticket.sh` drops it unchecked.**

- **Decided**: remove the flag. Nothing under `skills/` passes it.
- **Decided**: `resolve-ticket.sh` stops dropping `waiting`. By resolve time the plan flow has already cleared an answered ask, so the drop only ever hid an open one.
- **Decided**: `settle-question.sh` keeps its drop, named in `writing.md` as the trial's script. Its lint refuses a clear without owner words.
- **Rejected**: gating `resolve-ticket.sh` on the same lint. More code for the same result.
- **Open**: whether `resolve-ticket.sh` keeps its clear, asked below. The card as filed left it to the owner.
- **Evidence**: a scratch board at v130: `post-ask.sh`, then `move-card.sh ... Done --clear-waiting`, exit 0, `waiting` gone. The resolve drop is asserted by the existing plan smoke cases.
