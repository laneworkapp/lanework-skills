---
schema: 1
kind: card
title: "Cut the skill text: delete what scripts enforce, pin a guide floor, split, budget, then tighten"
order: 10240
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T12:35:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
waiting: {for: anyone, since: 2026-12-05T12:36:20Z, comment: 4927c24c-385a-4a5b-b259-a9a06da319e1}
modified: {at: 2026-12-05T12:36:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
The skill text an agent loads is 33,000 words across nine skills (`work` 10,060, `lanework` 7,325). Cut it, by deleting rules before tightening wording. Owner agreed the approach in chat, 2026-12-05.

## Work, in order

1. **Drop prose a script enforces.** A rule a script already refuses or auto-fixes → remove from the reference; the script's message teaches it. Audit `work` first.
2. **Pin a minimum guide version.** Text and script branches for boards below guide 130, 117, 111, 105 → gone; older boards run `heal` and `migrate` first.
3. **Split the three largest files by task**: `lanework/references/writes.md` (2,687), `work/references/writing.md` (2,338), `merge/references/rules.md` (2,268) → common path and edge cases apart.
4. **Word budget per file in `tests/check-sizes.sh`**, so entries replace and stop appending.
5. **Script headers → usage and exit codes.** `docs/scripts/` holds the long form.
6. **Telegraphic pass on what remains**, last. Mechanical rules → fragments and tables; rules needing judgement keep full sentences.

## Gate

Smoke proves scripts, not that an agent still follows a shortened rule. A small set of scenario prompts, run on sonnet against the text before and after, gates each cut.

## Done when

- Each step's word count before and after is on this card.
- Scenario runs show no rule lost.
- `tests/smoke.sh` green.

## Open calls

- Minimum guide version to pin (step 2): 130, the current stamp, or lower.
- Per-file budget (step 4): the number.

## Not in scope

What agents write when using the skills (record and chat length): a separate card.
