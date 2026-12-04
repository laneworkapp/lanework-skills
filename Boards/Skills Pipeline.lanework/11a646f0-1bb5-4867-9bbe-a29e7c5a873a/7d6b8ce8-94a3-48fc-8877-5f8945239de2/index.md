---
schema: 1
kind: card
title: "The README date list still dates the heal word counts to 2026-10-10"
order: 4096
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T05:17:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T05:17:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The README still dates the heal word counts to the day they were measured before they changed.

## What is wrong

`README.md:45` says the counts were measured with `wc -w` on one date and then lists later dates for individual skills (`plan`, `import`, `lanework`, `watch`, `merge`, `migrate`, `work`, `discovery`). `heal` is not in that list, so it is covered by the first date, but its table row (`README.md:42`, 311 and 905) was re-measured when the descriptor wording changed. `tests/check-sizes.sh` passes either way, so nothing catches it.

## Proposal

Add `heal` to the list of skills with their own measurement date, using the day the counts were re-measured.

## Files

- `README.md`: the date sentence at line 45.

## Verification

`tests/check-sizes.sh` still reports 0 wrong rows, and `wc -w` over the `heal` skill's Markdown agrees with the table row.

## Done when

- The date list names `heal` with the date of its re-measure.

## Source

A note from the review of [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) and [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
