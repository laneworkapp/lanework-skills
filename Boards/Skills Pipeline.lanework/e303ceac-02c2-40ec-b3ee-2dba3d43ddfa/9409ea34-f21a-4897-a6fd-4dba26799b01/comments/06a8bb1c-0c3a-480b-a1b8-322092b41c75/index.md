---
schema: 1
kind: comment
created:  {at: 2026-12-06T05:59:55Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T05:59:55Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** The three rules each live once in `counsel.md` and the roster cell, template and user page agree; two notes. The branch still waits on [the stranded card's two blocking findings](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/a0f5b805-f211-4394-b2cc-1f03d3a9b280).

- **Stance**: adversarial, asked for by [counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01/c963f6fa-dd46-4b22-b078-49fe881d89f4): rule text that binds every later shaping
- **Round**: 1
- **Card**: [Settle the loose corners of the proposal check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01)
- **Branch**: `build-sweep-rules` at `74a8b137` (this card: `dc288cdc`)

**Blocking**: none.

**Notes**

1. `skills/work/references/counsel.md:57 @ 74a8b137` "The two-check cap counts per stay in Shaping": an owner comment on a card in Shaping after a ready second check, before the move, means a reshape in the same stay. The new hand-back owes a check "before any ask or move" (§ Check, When) and the cap leaves none. The life-of-card cap on `main` had the same hole; the per-stay text does not settle it. A line saying a hand-back after a ready check starts a new count would.
2. `skills/work/references/lead.md:84 @ 74a8b137` "Fixer and counsel: when the card closes" now reads untrue for a recused or shape-stage counsel. Counsel ruled `lead.md` stays, so not a finding; a pointer to `counsel.md` § Cost there would end the disagreement.

**Checked**: all nine items walked, all clean for this commit. The walk is [the one attached to the stranded card's verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/a0f5b805-f211-4394-b2cc-1f03d3a9b280), shared by the three cards (W5 and the Hypotheses for this one).

- **Own run**: `tests/check-sizes.sh` and `tests/check-refs.sh` at `dc288cdc` and the head: reproduced [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01/7f2859ec-96f8-4ca6-bd8d-4cf87f8e702a).
- **Fail-before**: REASONED, prose. Smoke not run (the lead's).
- **Hypotheses**: 2 of 3 on this card held as notes (one ruled by counsel); the decided-line marker hypothesis refuted.
