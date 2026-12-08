---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:23:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:23:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: change the Approved lane body by one added sentence, built only after 6cb61133 closes; the two heal strings stay as they are.**

- **Approach**: the template body in `skills/lanework/templates/pipeline-lanes.md` gains one sentence after its second: a card with an unruled open call is asked on, not built. The first and second sentences stay byte for byte. Reason to change at all, whatever the figures say: a board's own bodies win over the skills (`lanework/references/board-kinds.md` § Lane actors), so an unqualified "Approval is the go-ahead" on the lane outranks the limit [6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) adds to the Approved row. Eight runs of one scenario on one model cannot show the lane body is harmless.
- **Why the second sentence is not reworded**: it is the actor sentence. `heal-descriptors.py` inserts it into customised bodies and matches it word for word (`heal/references/descriptors.md`); a reworded one changes `insert-actor` output on every customised board. An added third sentence reaches only boards that carry a template body word for word (`replace-body`) and new boards.
- **The heal's older form**: the body the template carries now shipped in v0.15.0, so it goes into `OLD_BODIES["pipeline"]["Approved"]` in the same commit as the template change (the upkeep rule in `descriptors.md`). Without it every board founded on v0.15.0 reads as customised and never gets the new sentence.
- **Not**: rewording the two "go-ahead" strings in `heal-descriptors.py`. They are `OLD_BODIES` entries: copies of text that sits on founded boards, matched word for word. Editing one stops the heal recognising those boards. The card's title is wrong on this point; the body takes it out of scope.
- **Not**: waiting on the figures to decide whether to change. The figures set the order, not the direction: scenario 08's fixture is founded from this template, so a template change during 6cb61133's measurement spoils its before and after.
- **Not**: healing this repo's own boards, `board-kinds.md` or `docs/skills/work.md` (6cb61133 owns both rows), or the app's template gallery (it carries no such wording).
- **Split and order**: 6cb61133 in Done first. Then one worker: template sentence, `OLD_BODIES` entry, smoke cases, `docs/` only where a page quotes the body. The new sentence says the same limit as the landed Approved row, in owner-readable prose, no file cite, no `|`.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: new smoke cases: a board with the v0.15.0 Approved body word for word gets `replace-body` to the new one; an owner-edited body carrying the actor sentence gets 0 changes; a second run finds nothing. The sections `tests/scope.sh main` names. Scenario 08 under the verdict rule 6cb61133 lands in `BASELINE.md` (the change touches its fixture): 8 runs before and after, the same day, pass 7 of 8.
- **Open calls**: none
- **Back if**: 6cb61133 goes back to counsel or closes with a different Approved-row wording or verdict rule; a failing 08 transcript cites the lane body; 08 falls under 7 of 8 after the change; the worker finds the second sentence must change.
