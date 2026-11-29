---
schema: 1
kind: card
title: "Healer: fit lane stack weights into 1 to 12, matching the app"
order: 3072
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-28T23:11:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T00:10:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The app's healer is getting a rule that fits lane stack weights into 1 to 12. The plugin's own healer, `skills/lanework/scripts/heal-board.py`, must give the same answers, and today it has no such rule.

## Not ready to build

The rule is not final on the app side. This card waits on two cards on the app's Lanework Pipeline board: 82b3d065 (the fit) and then 35c8f00b (the heal). The app session said it will send, once they land: the exact fit (closeness measure, tie-break, whole-number arithmetic), a shared table of cases as a fixture, the heal rule number and the heal version.

## The rule as relayed so far

- A lane's `stack.weight` becomes a whole number from 1 to 12. `stack` is a lane frontmatter map `{align, weight, break}`. It is not in the schema yet: lane stacking is still an experiment.
- Stacks are found the way the app finds them: lanes in board order, each lane's stack flag (`stack: {}`, `stack: true`, the older `stacked: true`), with `break: true` starting a new stack.
- A stack is fitted only when one of its weights is above 12. The fit prefers small numbers over precision (the owner ruled so on the app board): among weights within 1 to 12, any set that keeps every lane within 2 percent of its old share is close enough, and the smallest such set wins. With no such set, the closest set wins. 110 and 90 become 5 and 4; 86, 114 and 100 become 4, 6 and 5; 13 and 1 become 10 and 1. The 2 percent is the app session figure and may change.
- A stack already within 1 to 12 stays as written. A fitted weight of 1 removes the `weight` key. Only the weight value changes in each file. A second heal changes nothing.

## What it touches here, when it is ready

- `heal-board.py`: the new rule, and `HEAL_VERSION` moved to the app's new heal version.
- The heal stamp in the repo `CLAUDE.md`.
- Smoke: the shared table of cases as a fixture, and the side-by-side run against the board's own healer.
- Whatever reference file lists the heal rules.

## To decide when shaping

- Whether this ships together with the guide and healer version move, or on its own.
