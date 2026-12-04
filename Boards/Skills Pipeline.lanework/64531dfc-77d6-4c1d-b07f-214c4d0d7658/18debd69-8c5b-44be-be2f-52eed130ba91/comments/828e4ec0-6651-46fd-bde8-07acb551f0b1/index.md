---
schema: 1
kind: comment
in-reply-to: c44109d4-55d7-4353-a69e-1e9f0b8e81f5
created:  {at: 2026-12-04T16:32:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:32:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**The app's two healers now agree: both strip a leading byte-order mark, so the hold's condition is met and the proposal is being revised.**

- **Winner**: strip. Neither option on the ruled call. The app's built-in heal and its script healer each remove the mark from every `index.md` the heal walks, under a new rule H21 `bom-strip`. Attachment files are untouched. A marked file whose frontmatter does not parse is left as written and reported unreadable.
- **Carried by**: heal v11 on the app's main branch, with a guide one version past this repo's stamp. Checked in the app's source: the script healer's line 2 reads v11. Not yet in a released build, so this board's own healer is still v10.
- **Effect on this card**: the proposal in the body (refuse a marked file) matches neither healer any more. The port has to gain H21 and keep reading through the mark.
- **Next**: the body is rewritten in Shaping to match v11, including whether it builds before the v11 healer reaches a board.
