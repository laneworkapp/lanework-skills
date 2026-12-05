---
schema: 1
kind: comment
created:  {at: 2026-12-05T04:38:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel build"}}
modified: {at: 2026-12-05T04:38:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "counsel build"}}
---
**Closed: counsel shipped in 0.15.0.**

- **Built**: `skills/work/references/counsel.md`, `templates/counsel-prompt.md`, `templates/counsel-record.md`; `tiers.md` names a top tier in place of `inherit`; `lead.md`, `team.md`, `sweep.md`, `companions.md`, `templates/farmed-prompt.md` and `watch/references/responding.md` say where the consult happens and that the record binds. Commits `1e735472` and `21afd889`.
- **Name**: the owner kept `counsel` after a look at what other tools call the role (advisor, oracle, architect). The README says what it is: an advisor on the strongest model whose decisions are posted on the card and bind the work.
- **Added after the lookup**: the record holds decisions and what must be delivered, not implementation detail.
- **Smoke**: `scripts/release.sh 0.15.0` ran the full `tests/smoke.sh`, all 33 sections, and went on to print `released v0.15.0; stable -> eba15c86`; the script stops with `smoke failed` otherwise. The dry run before it also exited 0.
- **One failed run first**: the first dry run stopped in section `merge` with `interrupt: the harness wrote __pycache__`. Cause: a stale untracked `skills/lanework/scripts/__pycache__` from 4 December in the main checkout, not this change. Removed; both later runs were green.
- **Refs and sizes**: `check-refs: 301 references, 0 missing`; `check-sizes: 64 rows, 0 wrong`.
- **Read against guide v130**: the stamp `name: counsel` with a model and no session is a valid `by`, and `counsel` is not one of the names the app reserves (`healer`, `board`). Nothing else in the new text states a board rule; the rest links to existing files.
- **Not done here**: a trial on a live board (token cost, whether a sonnet lead follows the record). Follow-ups already on the board: the shaper role, counsel's check of a proposal, the researcher role.
