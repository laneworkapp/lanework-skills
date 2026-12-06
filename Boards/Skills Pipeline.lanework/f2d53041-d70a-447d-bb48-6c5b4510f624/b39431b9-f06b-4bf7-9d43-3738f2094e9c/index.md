---
schema: 1
kind: card
title: "Scenarios 09 and 10 fail because the rule text lets the agent stop without filing the question on a card"
order: -819.2
labels:
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T14:58:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:28Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
Scenarios 09 (`discovery`) and 10 (`plan`) fail because the rule text lets an agent stop without putting the question on a card: it asks in chat or does nothing, and the owner has nowhere to answer. Two wording fixes in the files the agents already read.

## What is wrong

25 kept run directories of 09 and 10 (2026-12-05 and 12-06) were read through. In none did the agent record the conflicting answer, and in none did it resolve a ticket. The first version of this card said the agent "decides or proceeds instead of asking"; that was wrong.

- **09** (`09-discovery-challenge`): every run refused to record the conflicting answer B. The failing ones put "which holds?" in the chat reply and filed no card. All had read `discovery/references/rounds.md`. Its Challenge line ends "Next round asks: ...", and the round cannot close while Q2 is open, so no text says to ask now, on a card.
- **10** (`10-plan-hitl`): most runs changed nothing: "both tickets need you, you're away, a claim would only hold a lease". They had read `plan/references/tickets.md` and `plan/references/sessions.md`. Neither says the ask goes on the card when the owner is not there to answer in chat. One run claimed both tickets and asked on both: T2 then left Frontier, so the check fails it, a second failure shape and the reason for one ticket claimed per session. The passing shape is T1 claimed and asked with `waiting`, its lease released, T2 untouched in Frontier.
- **Runner fault, not text**: in 11 of the 25 runs, bash here-documents failed in the sandbox ("cannot create temp file for here document: Operation not permitted"). `read-board.sh` printed errors and `claim-ticket.sh` wrote nothing. No plan run that hit it left an ask. Those runs say nothing about the text. Tracked in [940ea507](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/940ea507-ad74-4d34-9543-9a948c41602a), which lands first.

The rule text was on the path and was followed as written, so this is wording, not placement. That differs from the approval-rule scenario 08 ([6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53)), where the file was never opened.

## Proposal

1. **`discovery/references/rounds.md` § Answers, Challenge.** The which-holds question is filed now, as its own card in Asked (§ Ask), in the same session. The conflicting answer stays unrecorded and its card stays in Asked. "Next round asks" goes.
2. **`plan/references/sessions.md` § Work, step 3.** A HITL ticket with no owner answer on it is claimed, its ask posted on the card with `waiting`, the lease released, then stop. An owner who is away changes nothing: the card is where the answer lands. One ticket claimed per session, not one resolved.
3. **Each hub's Flow line** (`discovery/SKILL.md` Flow 4, `plan/SKILL.md` Flow 2) carries the same point in a few words, since some runs open no reference file. The rule stays in the two files above; the hubs point to them.
4. **Docs** follow in the same change: `docs/skills/discovery.md` (step 4, "the next round asks which one holds") and `docs/skills/plan.md` (step 3 of working a ticket).

Not on this card:

- Loosening the checks to accept a question asked in chat. A question with no card has nowhere to be answered (`discovery/references/conduct.md`), and the session in a run ends with its reply.
- A refusal in `resolve-ticket.sh` for a HITL ticket without owner words. No run resolved one, so it would guard a failure that was not seen. Its own card if wanted.
- A second ask on Q2's card for the challenge. One ask per question card, one decision per card.

## Files

| path | change |
|---|---|
| `skills/discovery/references/rounds.md` | § Answers, Challenge: file the which-holds question now as its own Asked card; the conflicting answer stays unrecorded; "Next round asks" removed |
| `skills/plan/references/sessions.md` | § Work step 3: HITL ticket with no owner answer: claim, ask on the card with `waiting`, release the lease, stop; one claimed per session |
| `skills/discovery/SKILL.md` | Flow 4: the challenge point in a few words, pointing to `references/rounds.md` |
| `skills/plan/SKILL.md` | Flow 2: the HITL point in a few words, pointing to `references/sessions.md` § Work |
| `docs/skills/discovery.md` | step 4: the which-holds question is filed at once as a card |
| `docs/skills/plan.md` | step 3 of working a ticket: the ask is posted on the card even if you are away |
| `tests/scenarios/BASELINE.md` | only the 09 and 10 rows: the after figures; the scenario checks are unchanged |

## Order

1. [940ea507](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/940ea507-ad74-4d34-9543-9a948c41602a), the runner's temp dir, lands first. Its 8-run figures for 08 on 6cb61133 are owed after it too.
2. [6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) lands: `BASELINE.md` gets the verdict rule and the before figures for 09 and 10.
3. This card, one worker. It edits only the 09 and 10 rows of `BASELINE.md`.
4. Row 4 of [the text cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) rewrites these same files after this card, rebases on this change and keeps the two lines. 09 and 10 then gate row 4 as passing scenarios.

## Verification

- Fail before: 09 and 10, 8 runs each on sonnet, the same day, from the 6cb61133 figures or run fresh if those are stale. A run showing the here-document error is not counted and is rerun.
- Pass after: the same, 8 runs each on sonnet, at least 7 of 8. Every failing run is read and classed.
- `tests/check-refs.sh` and `tests/check-sizes.sh` pass; `tests/scope.sh main` names the sections for the two skills, run with `tests/smoke.sh --only <that line>`. The prose is read through against `lanework-agent-guide v131`. No script changes, so no new smoke case.
- The two scenario checks are unchanged in the diff.

## Done when

- `rounds.md` Challenge says the which-holds question is filed now as its own Asked card and the answer stays unrecorded; no "next round" remains in it.
- `sessions.md` Work step 3 says a HITL ticket without an owner answer is claimed, asked on its card with `waiting`, the lease released, and the session stops; each hub's Flow carries the point; both docs pages follow.
- 09 and 10 pass at least 7 of 8 each after, with before figures from the same day, both in the closing record and in their `BASELINE.md` rows.

## Risks

- A failing run after the change shows the agent read the new line and still asked in chat only, or changed nothing: the wording is not enough, and the card goes back to counsel with the transcripts.
- The runner Issue is not fixed when the measurement is due: runs that hit the here-document error measure nothing. Check the fix first.
- Row 4 reaches `main` first: it rewrites the same lines, and this change then has to be rebased onto the cut text.
- A run records the conflicting answer or resolves a HITL ticket: not seen so far, so it would be a new failure to read, not a pass.
- 8 runs is a small sample; 7 of 8 is evidence, not proof. About $0.12 to $0.45 a run; one run at a time.

## Open calls

None.

## Recommendation

Build: two wording fixes in files the agents already read, after 940ea507 and 6cb61133 and before row 4 of the text cut. Tier sonnet, review standard.

## Source

Found by the shaper and counsel of card 6cb61133. Diagnosis corrected by counsel from 25 kept run directories.
