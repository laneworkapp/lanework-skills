---
schema: 1
kind: card
title: "Answer an Add Context click on a record, and never count it as covering an open ask"
order: 15360
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:59:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T20:21:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
The app may gain an **Add Context** action on an agent record: a click posts one human comment, `in-reply-to` the record, with the fixed body `Context: Add the context this record leaves out`. The skills need a rule for answering it, and their scripts must not read it as an answer to an open ask.

- **App side**: [Add a button on a record that asks an agent for more](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/86259630-d837-4d60-906c-eaac38d9bd2b), on the app board. Being shaped there, not approved. Its body is the authority on what a click writes.
- **Filed at the request of** the Lanework App Watch session, 2026-12-05. Not an owner instruction.

## What the skills would do

- **Answer**: a session watching the board replies with a record, `in-reply-to` the human's comment: the context the record it points at leaves out, from what the body, the thread and the commits hold and the record only links. A request, never a ruling or a pick. Same handling as a Recap click (`work/references/writing.md` § Recap), which this extends.
- **Never covers an ask**: the click clears `waiting` in the app, as any human comment does. With an open ask on the card, the answering session sets `waiting` again (the Recap re-post rule).
- **Scripts**: `watch/scripts/arm-pass.sh` and the sweep's "Ask, no mark" row (`work/references/sweep.md`) treat a later owner comment as covering the ask. A comment with exactly that body, replying to an agent comment with no `ask` key, must not count.
- **Order of release**: the skills release with this rule goes out first, the app release with the action after. Before it, a watching session reads the line as an option pick.

- **Touches**: `work/references/writing.md` § Recap, `work/references/sweep.md`, `watch/scripts/arm-pass.sh`, any reader in `lanework/scripts/lib.sh` they share, their `docs/` pages, the guide stamp when the app's guide bullet lands.
- **Done when**: smoke cases in `arm_pass` and `lint_waiting`: an Add Context click after an open ask leaves the ask open and reported; the same body replying to an ask, or to a human, is read as an ordinary comment.

## Open calls

- Nothing to decide until the app card is approved: the fixed body and who is offered the action may still change there.
