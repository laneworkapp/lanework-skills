---
schema: 1
kind: card
title: "Counsel: the top model makes each card's key calls, the lead runs on a cheaper one"
order: 40960
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:18:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel design"}}
modified: {at: 2026-12-04T23:42:19Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel build"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "fba9a872-a619-4f77-a44c-f3e1fbfb38ac"}
  until: 2026-12-05T00:12:17Z
---
## What this is

A way to run the long-lived session (a watch, a sweep, a build lead) on a cheaper model while each card's key calls are still made by the strongest model available. The owner's observation: quality is visibly better when the key decisions come from the top model, but a watch running on it spends too much on coordination.

## The shape

The main session stays the **lead**: it watches, stakes, spawns, grants slots, merges and closes. Below the top tier, it asks a **counsel** before it hands a card to anyone: an agent on the top model that decides and leaves.

```
main session (cheaper model) = lead
  -> card arrives: asks counsel
       -> counsel recuses in one line (low stakes, with a tier), or posts a decision record on the card
  -> lead dispatches fixer and reviewer as the record says
  -> something the record did not foresee, or fixer and reviewer disagree: back to the same counsel
  -> lead closes
```

- **Decision record** on the card thread: approach, what not to do, split and order, the worker's tier, the review stance, the check, open calls for the owner, and the conditions that send the work back.
- **Recusal is counsel's call**, not the lead's. Counsel reads only the card and the sheets first, and reads code only if it stays in.
- **Shaping is included**, not only builds.
- **The way back is a rule**, listed in the reference, not a judgment.
- Counsel holds nothing between consults. Slots and merge order stay with the lead.
- A session already on the top tier consults no one: it behaves as before.

## Files

- new `skills/work/references/counsel.md`, `skills/work/templates/counsel-prompt.md`, `skills/work/templates/counsel-record.md`
- `skills/work/references/tiers.md`: the `inherit` row becomes a named `top` tier
- `skills/work/references/lead.md`, `team.md`, `sweep.md`, `companions.md`, `skills/work/templates/farmed-prompt.md`, `skills/work/SKILL.md`: where the consult happens, the roster row, the stamp name
- `skills/watch/references/responding.md`: counsel before the stake and before farming
- `README.md` (the `work` row and § Sizes), `CHANGELOG.md`

## Decided

- No agent definition shipped in the plugin for now: counsel is spawned with the Agent tool's `model` set to the top tier, so the text works for users whose strongest model is opus.
- The counsel record is stamped `counsel` with no session label, so the lease lints do not read it as work on the card.

## Left for a trial, not this card

- Whether a sonnet lead follows the record closely enough. Fallback: a top-model lead per card, only for cards counsel marks as high stakes.
- What a consult costs against a watch run wholly on the top model.

## Done when

`counsel.md` and both templates exist and every file above cites them; `tests/smoke.sh` passes (it runs `check-refs.sh` and `check-sizes.sh`); the text is read through once against guide v130 for anything it contradicts. Prose only: no script changes.
