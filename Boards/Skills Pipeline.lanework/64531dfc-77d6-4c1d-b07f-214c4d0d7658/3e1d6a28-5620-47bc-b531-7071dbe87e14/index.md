---
schema: 1
kind: card
title: "Cut the skill text: delete what scripts enforce, pin a guide floor, split, budget, then tighten"
order: 23552
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T12:35:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
waiting: {for: anyone, since: 2026-12-05T15:49:22Z, comment: 41794f65-b189-4fbc-b6b5-2ec7e12bcd51}
modified: {at: 2026-12-05T15:49:22Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
The skill text an agent loads is 33,000 words across nine skills (`work` 10,060, `lanework` 7,325). Make it describe the wanted behavior in the most concise way, in structure and in copy style. Word count is a measure, not the target: no cut that removes copy with value. Owner's direction in chat, 2026-12-05.

## Work, in order

1. **Catalog the inefficiencies** across all nine skills: duplication, script internals narrated, history and provenance, a rule stated both ways, one thing in several representations, rare cases inline with the common path, overloaded sentences, text restating the in-board guide.
2. **Pilot on `work/references/writing.md`**: rewrite it against the catalog, for the owner to judge side by side.
3. **Apply skill by skill**, each rule in one place (one topic, one file).
4. **Script messages and checks** that let prose go: the three messages and the linted-only rules in the audit record.
5. **Pin a minimum guide version**, if ruled: branches for older boards go.
6. **Script headers → usage and exit codes.** `docs/scripts/` holds the long form.

## Gate

Smoke proves scripts, not that an agent still follows a shortened rule. A small set of scenario prompts, run on sonnet against the text before and after, gates each cut.

## Done when

- Every rule is stated once, in the file that owns it.
- Each skill's word count before and after is on this card, as a measure.
- Scenario runs show no rule lost.
- `tests/smoke.sh` green.

## Open calls

- Minimum guide version to pin (step 5): 130, the current stamp, or lower.
- ~~Per-file budget: the number.~~ **ruled 2026-12-05: no word budget.**

## Not in scope

What agents write when using the skills (record and chat length): a separate card.
