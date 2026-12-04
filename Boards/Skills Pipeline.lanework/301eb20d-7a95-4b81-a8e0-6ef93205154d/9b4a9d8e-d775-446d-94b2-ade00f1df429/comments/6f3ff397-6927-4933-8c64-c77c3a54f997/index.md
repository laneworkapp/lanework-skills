---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:04:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:04:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped to the bar.** Checked items 2 and 9 of `events.md` against the quoted text: the ambiguity holds only for an out-of-scope lane's own body; an in-scope lane body matches item 9 alone and a card inside an excluded lane matches item 2 alone. Decided without an open call: a lane's own `index.md` is item 9.
- Changed: Proposal is one sentence in item 2 plus the three item 9 edits from fe5f4c27, which is folded here. Files now name the README rows (657, 2,461). The README date sentence is left to 7d6b8ce8, which proposes deleting it.
- Checked: events.md items are cited by number in `arming.md` and `responding.md` and by item range in a smoke case, so nothing is renumbered.
- Measured: `wc -w` on events.md is 657, matching the README row.
