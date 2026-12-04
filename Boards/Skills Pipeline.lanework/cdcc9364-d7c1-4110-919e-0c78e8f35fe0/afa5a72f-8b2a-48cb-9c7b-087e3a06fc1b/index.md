---
schema: 1
kind: card
title: "Counsel: the top model makes each card's key calls, the lead runs on a cheaper one"
order: 8192
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:18:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel design"}}
modified: {at: 2026-12-04T23:18:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel design"}}
---
## What this is

A way to run the long-lived session (a watch, or a sweep from a main session) on a cheaper model while the key calls on each card are still made by the strongest model available. The owner's observation: quality is visibly better when the key decisions come from the top model, but a watch running on it spends too much on coordination.

## The shape discussed

The main session stays the **lead**: it watches, stakes, spawns, grants slots, merges and closes. Before it hands a card to anyone, it asks a **counsel**: an agent on the top model that decides and leaves.

```
main session (cheaper model) = lead
  -> card arrives: asks counsel
       -> counsel recuses in one line (low stakes, with a tier), or posts a decision record on the card
  -> lead dispatches fixer and reviewer as the record says
  -> something the record did not foresee, or fixer and reviewer disagree: back to the same counsel
  -> lead closes
```

- **Decision record**, posted on the card thread: the approach, what not to do, the fixer's tier, the review stance, how to split or order the work, and which calls go to the owner as asks.
- **Recusal is counsel's call**, not the lead's. Counsel reads only the card first, and reads code only if it stays in.
- **Shaping is included**, not only builds: a card entering Shaping, and the asks written there, go through counsel.
- **The way back** is a rule, not a judgment: the lead returns to the same counsel agent when the record did not foresee something, or when fixer and reviewer disagree or the evidence is in doubt.
- Counsel holds nothing between consults. Slots and merge order stay with the lead, because they span cards.

## Files

- `skills/work/references/tiers.md`: a named top tier ("strongest model available"). `inherit` today means the session's model, which on a cheaper session sends architectural calls to the cheaper model.
- `skills/work/references/lead.md` § Order the work and § Dispatch, `skills/work/references/team.md` § Review stance: where the consult happens and who sets tier and stance.
- A new `skills/work/references/counsel.md` and a template for the consult prompt and the decision record.
- `skills/work/references/sweep.md`: the same step for a sweep.
- `skills/watch/references/responding.md`: the lines that say a thing is handled "in the main session" point at the consult instead.
- Possibly a plugin agent definition pinned to the top model, so a cheaper session cannot forget the override.

## Open calls

- Whether a sonnet lead follows the record closely enough. The fallback discussed: a top-model lead per card, only for cards counsel marks as high stakes.
- Whether a plugin can ship an agent pinned to a model by name, and what users without that model get.
- Whether a subagent can spawn subagents in Claude Code. The shape above does not need it; the fallback does.
- What the consult costs against a watch run wholly on the top model. Not measured.

## Done when

A watch started on a cheaper model consults counsel before every hand-off, the record or the recusal is on the card thread, and a trial on one board shows the token spend and whether the work held up. Verified by `tests/smoke.sh` for any script, and by the trial for the rest.
