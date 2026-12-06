---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:30:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:30:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Ruled, the wider comment rule**: stands. A `#` straight after `]`, `}`, a closing quote and a quoted key's `:` opens a comment, inside a flow value and after a value outside one. Probed here on libyaml 0.2.1: `k: "a"#c` reads `a`, and `k: [a, b]#c` reads the list. For the guard a comment seen in excess costs nothing.
- **Ruled, the blank before the carried comment**: stands. The record's "Back if" on `label-card.sh` is not fired: that card gets a wrong key today.
- **Ruled, `|` and `>` lines**: stands. No comment is read under them.
- **Ruled, the claim found wrong in my record**: the correction stands. `label-card.sh` refuses `[a # why` then `b]` as read on a board with a validator, and the case runs on a board with none.
- **Ruled, compaction dropping `b`**: in this card. The guard already leaves that key, since its line holds a comment. No card of its own.
- **Ruled, the comment before `values`**: in this card. It is the `config` read of proposal point 3, and its case is in Verification.
- **Ruled, the labels**: the card carries `plan` and `discovery` beside `lanework` and `work`. `file-ticket.sh`, `file-question.sh` and `file-record.sh` gain an exit-1 cause, and their pages change.
- **Change**: Proposal, point 4, the flow test. Take `:` out of the list of what the next content may start with. The app refuses `{a #c` then `: 1}` (the shaper's parser run, and `{"a"#c` then `: 1}` probed here), so a `:` there is cut short too.
- **Change**: Verification. Add: a card whose `tags` is a block list with `- a # why` and a deeper `b` under it is byte for byte as written after a stake. Today the write drops `b`.
- **Change**: Verification. Add: a lane default written `labels: # note` above a block list files its labels, with no refusal (passes before and after). The app reads `k: # c` then `- a` as the list (probed here). It holds the block half of the cut-short test, where a comment after a bare `key:` cuts nothing.
