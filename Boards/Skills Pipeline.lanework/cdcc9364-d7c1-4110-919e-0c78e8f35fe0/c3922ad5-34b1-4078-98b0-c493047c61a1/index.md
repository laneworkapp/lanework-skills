---
schema: 1
kind: card
title: "Counsel checks a proposal before the owner's gate, replacing the undefined proposal reviewer"
order: 10240
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:11:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
modified: {at: 2026-12-05T00:11:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
---
## What this is

Nothing independent reads a proposal before it reaches the owner's gate, so the owner is its first reviewer. `work/references/team.md` carries a placeholder row, **proposal reviewer**, marked "not defined yet".

Builds separate the maker from the checker (fixer, reviewer). Proposals do not. Anthropic's harness write-up gives the reason the split matters: agents "reliably skew positive when grading their own work".

## The shape proposed

No new role. Counsel already holds the card on the top tier, so counsel does the check:

- Shaping finishes -> the session sends the proposal back to the same counsel agent, by name.
- Counsel reads it against its own record and the board's bar for a proposal, and replies either that it is ready or with what to change. One round, then a second; after that the open point goes to the owner as an ask.
- A recused card gets no check. A session on the top tier consults no one, so it checks its own shaper's proposal before the move to Proposed.
- The placeholder row leaves the roster.

## Files

- `skills/work/references/counsel.md` (§ Back, or a new short section)
- `skills/work/references/team.md` (drop the placeholder row)
- `skills/work/templates/counsel-prompt.md` if the consult prompt needs a second stage
- `README.md` § Sizes

## Open calls

- Whether the check posts a record on the thread or only replies to the session. A record is durable; a reply is cheaper.
- Cost: one more top-tier turn per shaped card. Not measured.

## Done when

- `counsel.md` says when the proposal goes back and what counsel returns; `team.md` has no undefined row.
- `tests/smoke.sh` passes. Prose only: read once against the guide.

Depends on the counsel change (0.15.0). Source: the role review in the counsel session, 2026-12-04.
