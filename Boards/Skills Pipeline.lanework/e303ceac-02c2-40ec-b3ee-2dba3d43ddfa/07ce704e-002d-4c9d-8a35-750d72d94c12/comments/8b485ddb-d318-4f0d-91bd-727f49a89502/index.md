---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:52:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:52:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `migrate-asks.py` names the real fault when it refuses, merged to main as `d3fb0c55`, `e6100fab`, `99d141e4` and `997e0e47` (reviewed as `2ff29891`, `e74bb3c1`, `92878097` and `9aa2ed25`, the same changes before clean rebases).**

- **What changed**: `skills/migrate/scripts/migrate-asks.py` tells an unreadable or incomplete `lib.sh`, a guide with no readable number (stamped twice included) and a board below the gate apart; `skills/migrate/SKILL.md` and `skills/migrate/references/rules.md` word the refusals; `README.md` Sizes; cases in `tests/smoke.sh`.
- **Fail-before**: on the earlier script `migrate` passed 13 and stopped at "migrate with no lanework/scripts/lib.sh: want exit 1", and in round 2 at "migrate on a guide stamped twice". After: `migrate` 14 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12/55d2df29-eea0-4c61-8399-eaba421d3b2f), APPROVE).
- **Gate**: full smoke on `1bab7b12`, the head of the five stacked cards, six groups in parallel: all six exit 0 (79, 134, 106, 167, 68 and 18 passed; 572 in all, 0 `not ok`). Main then moved by one board-only commit; the stack was rebased onto it with no difference outside `Boards/` and merged by fast-forward.
- **Left open**: stdout noise from a hand-broken `lib.sh` reads as no number, and the function check covers one function; filed in [migrate-asks refusal leftovers: stdout noise from lib.sh, a one-function check, an ok line](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399).
