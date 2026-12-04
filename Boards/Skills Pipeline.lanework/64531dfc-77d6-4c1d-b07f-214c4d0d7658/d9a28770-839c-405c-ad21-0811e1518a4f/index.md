---
schema: 1
kind: card
title: "The board merge drops one side's ask without a trace"
order: 2048
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:42:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:12:04Z
---
## What is wrong

When both sides edit the same comment's `ask`, the driver takes the later `modified` side's key whole. The merge comment it writes holds only the losing body, so the losing side's options and addressees are gone from the board. This breaks the skill's own rule that content from both sides is kept and that a loss is recorded.

## Repro

Two branches edit one ask comment: one adds option C and changes wording (earlier stamp), the other changes `for` to `[bob, carol]` (later stamp). Merge, then `merge-board.sh`. The pass reports the comment as kept-later and exits 0; option C and the earlier `for` appear nowhere, and the merged board validates.

## Files

- `skills/merge/scripts/lanework-merge.py:589-598` (generic later-side pick) and `:640-648` (the loss list holds the body only)
- `skills/merge/references/rules.md:15-27`
- App side: `Schema/1/ASK.md`

## Done when

A both-sides edit of `ask` leaves the losing key quoted in the merge comment, or merges the two keys by a stated rule. `rules.md` has a row for `ask`. A merge case in `tests/` covers it. Not checked and worth a look in shaping: an answer on the losing side whose label no longer exists in the surviving key.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
