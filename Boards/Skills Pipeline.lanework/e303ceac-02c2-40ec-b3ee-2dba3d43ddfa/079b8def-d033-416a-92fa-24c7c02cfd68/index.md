---
schema: 1
kind: card
title: "Read the skills against the lane filter, list lane and stack weight changes"
order: 121856
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T02:28:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:31:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The app changed several lane keys on 2026-11-28, and the skills should be read against them once this board carries the new guide.

## What changed, as relayed by the app session

- Lane filter date clauses use `days` (a whole number) with `op` older or newer; `due` also takes `within` and `overdue`.
- The attachments clause is `value: true|false` with no `op`.
- A list lane takes `title-lines: 2|3`.
- `stack.weight` runs 1 to 12.

Not verified here: these are the app session words. The app `Schema/1/` and the in-board guide are the authority.

## What it may touch

- A grep on 2026-11-29 found no skill text that names lane filter clauses, `title-lines` or stack weights; `lanework/references/founding.md` defers to the guide for them. So this may need no change beyond the guide stamp move.
- When the board guide moves past v122, the usual read of every skill against it covers this.

## Done when

- Either the skills are confirmed to say nothing these changes contradict, or the files that do are named and fixed.
