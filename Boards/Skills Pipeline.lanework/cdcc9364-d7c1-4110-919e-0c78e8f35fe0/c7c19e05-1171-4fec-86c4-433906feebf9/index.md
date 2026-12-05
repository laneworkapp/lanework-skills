---
schema: 1
kind: card
title: "Define the shaper role: a roster row and its own procedure file"
order: 9216
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:11:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
modified: {at: 2026-12-05T00:11:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
---
## What this is

Shaping happens on every card that reaches the owner's gate, but the shaper is the only build-team role with no definition. It has a stamp name (`work/references/companions.md`) and the counsel text refers to it (`work/references/counsel.md`), yet `work/references/team.md` has no roster row for it and there is no procedure file. A shaper today runs off the generic farmed prompt.

## The shape proposed

Give the shaper what the fixer has:

- a roster row in `team.md`: count, who spawns it, how long it lives, its stamp, its tier
- a procedure file, `skills/work/references/shaper.md`: what it reads first, what a finished proposal holds, what it reports back, and when it stops and hands the lead an ask instead of guessing
- a prompt template if the farmed prompt does not carry enough

## Files

- `skills/work/references/team.md` (roster)
- new `skills/work/references/shaper.md`
- `skills/work/SKILL.md` (topics table)
- `skills/work/references/sweep.md`, `lead.md`, `counsel.md`: point at the new file where they mention shaping
- `README.md` § Sizes

## Open calls

- Whether the shaper is a subagent on every card or only when the session farms; a session may shape a small card itself.
- Whether its rules already live in `writing.md` and `lanework/references/board-kinds.md`, in which case the new file is a short flow that links to them (one topic, one file).

## Done when

- `team.md` has a shaper row and `shaper.md` exists and is cited from `SKILL.md`.
- No rule is stated in two files.
- `tests/smoke.sh` passes (check-refs and check-sizes included). Prose only: read once against the guide.

Source: the role review in the 0.15.0 counsel session, 2026-12-04.
