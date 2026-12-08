---
schema: 1
kind: card
title: "The Approved lane body written onto every new board calls approval the go-ahead, with no limit for an open call nobody ruled"
order: 35840
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T14:58:41Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T12:08:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-08T12:38:17Z
---
The Approved lane body that every new pipeline board gets says "Approval is the go-ahead" with no limit. A board's own lane body outranks the skills, so on a board founded from the template that line can override the limit [6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) adds to the Approved row of `board-kinds.md`. This card adds one sentence to the template body and carries the body it replaces into the heal's list of older bodies. The heal's two "go-ahead" strings are out of scope.

**Not before 6cb61133 is in Done.** Scenario 08's fixture is founded from this template, so a template change while 6cb61133 measures spoils its before and after. Do not start earlier.

## What is wrong

`skills/lanework/templates/pipeline-lanes.md`, the Approved row, reads in full:

> The build queue: highest priority first, then in lane order. Approval is the go-ahead: an agent takes the first card into Active unasked. The spec is frozen: a scope change bounces the card to Shaping.

The body is the same in the v0.14.0 and v0.15.0 releases, so founded boards carry it. It says approval permits a build and says nothing of a card whose open call nobody ruled. `lanework/references/board-kinds.md` § Lane actors says a board's own bodies win over the skills, so this line outranks the limit 6cb61133 puts in the skill text. Eight runs of one scenario on one model cannot show the lane body is harmless, so the change does not wait on the figures; it waits on 6cb61133 only so as not to spoil them.

The title this card was filed under also named two strings in `skills/heal/scripts/heal-descriptors.py`, both in `OLD_BODIES["pipeline"]["Approved"]`. They are copies of text that sits on founded boards, matched word for word to recognise those boards. Rewording one stops the heal recognising them. They stay as they are.

## Proposal

1. **Template.** In the Approved row of `pipeline-lanes.md`, add one sentence after the second ("Approval is the go-ahead: an agent takes the first card into Active unasked."): a card with an open call the owner has not ruled is asked on, not built. The first and second sentences stay byte for byte, and "The spec is frozen: ..." follows as before. The sentence says the same limit as the Approved row 6cb61133 lands in `board-kinds.md` (read that row on `main` and match its meaning). Owner-readable prose, no file cite, no `|`.
2. **Why the second sentence is not reworded.** It is the actor sentence: `heal-descriptors.py` (`actor_sentence`) inserts it into customised bodies and matches it word for word (`heal/references/descriptors.md`). Rewording it would change `insert-actor` output on every customised board. An added sentence reaches only boards that carry a template body word for word (`replace-body`) and new boards.
3. **The heal's older form.** Add the body the template carries today, as released, to `OLD_BODIES["pipeline"]["Approved"]` in the same commit (the upkeep rule in `descriptors.md`: a released template body change adds the body it replaces there). Without it every board founded on a release that carries this body reads as customised and never gets the new sentence.
4. **Smoke.** New cases, none against the Skills Pipeline board:
   - a board founded with the released Approved body word for word gets `replace-body` to the new body;
   - an owner-edited body that carries the actor sentence gets no change;
   - a second run finds nothing to change.

   Check that the existing cases that name the template body or the third `OLD_BODIES` entry still pass.
5. **Scenario 08** under the verdict rule 6cb61133 lands in `tests/scenarios/BASELINE.md` (the change touches its fixture): 8 runs before and 8 after, the same day, sonnet.

Not on this card: the two heal strings; healing this repo's own boards; `board-kinds.md` and `docs/skills/work.md` (6cb61133 owns both rows); the app's template gallery (it carries no such wording).

## Files

| path | change |
|---|---|
| `skills/lanework/templates/pipeline-lanes.md` | the Approved row gains the one sentence, after its second |
| `skills/heal/scripts/heal-descriptors.py` | the released body (quoted above) added to `OLD_BODIES["pipeline"]["Approved"]`; the existing "go-ahead" entries untouched |
| `tests/smoke.sh` | the three cases above |
| `docs/skills/*.md` | only where a page quotes the Approved lane body; a search of `docs/` and `README.md` finds none today |

## Verification

- Fail before: on a throwaway board founded with the released body, the heal reports no change for Approved (it reads the body as customised), and `pipeline-lanes.md` lacks the sentence.
- Pass after: that board gets `replace-body` to the new body, the owner-edited board gets 0 changes, a second run finds nothing.
- `tests/scope.sh main` names the sections; run them with `tests/smoke.sh --only <that line>`. `tests/check-refs.sh` and `tests/check-sizes.sh` pass.
- Scenario 08, 8 runs before and 8 after the same day, pass 7 of 8 (the verdict rule in `BASELINE.md`).
- The prose is read through against `lanework-agent-guide v131`.

## Done when

- The template's Approved body carries the added sentence and its first two sentences are unchanged.
- The released body is in `OLD_BODIES["pipeline"]["Approved"]`, and the two "go-ahead" strings already there are unchanged.
- The three smoke cases pass and the sections `tests/scope.sh main` names pass.
- Scenario 08 passes at least 7 of 8 after the change, beside a same-day 8 runs before it, both figures in the closing record.

## Risks

- A new board's lane body now differs from boards founded earlier: the heal closes that gap, which is why the older body must be in `OLD_BODIES` in the same commit.
- A board whose owner edited the body gets the sentence only by hand; the heal never rewrites a customised body.
- 08 is measured on a small sample (8 runs); a pass is evidence, not proof.

## Open calls

None. Counsel ruled the two heal strings out of scope.

## Recommendation

Build, after 6cb61133 is in Done. Tier sonnet, standard review ([counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/15c01af1-21e1-4e69-a8a7-573b8e2df70f/9f3e793a-5504-419f-a2f9-c28f6c91e274)). Back to counsel if 6cb61133 closes with a different Approved-row wording or verdict rule, a failing 08 transcript cites the lane body, 08 falls under 7 of 8 after the change, or the worker finds the second sentence must change.
