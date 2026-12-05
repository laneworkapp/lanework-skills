---
schema: 1
kind: card
title: "A researcher role: a read-only agent that posts a sourced answer on the card"
order: 11264
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:11:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
modified: {at: 2026-12-05T00:11:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
---
## What this is

Some cards are blocked on a fact, not a decision: what other tools call a thing, what an API accepts, what a competitor charges. Today the session looks it up inline, and the findings stay in chat or are lost when the session ends.

## The shape proposed

A **researcher**: a read-only agent that takes one question, answers it from outside sources, and posts a sourced record on the card.

- Spawned by the session (or the lead) with one question and the card.
- Reads the web and the repo; writes nothing but its record on the thread, stamped `researcher`.
- The record: the answer first, then findings, each with its source link, then what it could not confirm.
- Decides nothing. What the findings mean for the card is the session's call, or counsel's.

Most useful on boards that hold no code (marketing, blog, tutorials), where the open call is often a fact.

## Files

- `skills/work/references/team.md` (roster row)
- new `skills/work/references/researcher.md` and a record template under `skills/work/templates/`
- `skills/work/references/companions.md` (stamp names), `tiers.md` (its tier)
- `skills/work/SKILL.md`, `README.md`

## Open calls

- Tier: sonnet by default, or set per question.
- Whether this belongs in `work` or is already covered by a board's own instruction sheet naming a research skill.
- Privacy: the prompt must tell the agent to send nothing about the owner or the project to outside services beyond the search terms.

## Done when

- The role has a roster row, a procedure file and a record template, cited from `SKILL.md`.
- `tests/smoke.sh` passes. Prose only: read once against the guide.

Source: the role review in the counsel session, 2026-12-04, where the naming question was settled by exactly this kind of lookup.
