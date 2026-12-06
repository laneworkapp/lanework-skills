---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:33:30Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:33:30Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: the body is proposal-ready. Recommendation: Build.**

- **Decided**: the body follows [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/65ec59b8-cd36-4fc3-83cf-abcb329bf7d4); the noisy-library bullet is reworded as a changed verdict, not a missed broken install.
- **Found**: on the system bash 3.2, `type a b` returns 0 when either name exists, in both orders. The two-function check needs one `type` call per function.
- **Found**: [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) (Approved) row 1 removes the gate functions `below_gate()` relies on. The body orders this card first.
- **Evidence**: `below_gate()` imported and run against modified copies of `lib.sh` on 4 throwaway guide folders (v129, v130, stamped twice, none). All three wrong verdicts in the body's table reproduced. No smoke run.
- **Accepted limitation**: a `lib.sh` lacking `guide_gate` still reads as no number on a board with no guide file or a twice-stamped guide.
- Open calls: none. No second label.
