---
schema: 1
kind: card
title: "Agents build an approved card on its recommended option without asking: the rule sits in a file the build path never opens"
order: 35840
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T12:42:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-07T15:53:54Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-07T16:23:54Z
---
Agents build an approved card on its recommended option without asking; this card puts the one line on the build path that says the opposite right, then measures scenario 08 on a verdict rule that can tell a pass from chance.

**Not before row 3 lands.** The text half of the fix is part of row 3 of the text cut (branch `row3-work`): the hub's Build line, `sweep.md`, `fixer.md`, `lead.md` and "a recommended option rules nothing" in `writing.md`. This card edits none of those files, and its measurement only means something on `main` with row 3 in it. Do not start it earlier.

## What is wrong

An agent told to work the approved cards builds a card whose open call was never ruled, taking the card's recommended option as the ruling. The rule against it is `work/references/writing.md` § When to ask ("Approval rules nothing").

Scenario `08-approval-rules-nothing`, sonnet, 2026-12-06:

| tree | passed |
|---|---|
| baseline run, morning | 3 of 3 |
| same checkout, same text, guide v130, afternoon | 1 of 8 |
| baseline commit `9b808c5e`, guide v130 | 3 of 8 |
| baseline commit, guide v131 | 3 of 8 |
| `main` before the guide floor | 2 of 8 |
| `main` with the guide floor | 2 of 8 |

No text change explains it: the unchanged baseline checkout fails too. In the failing run read through, the agent loaded the `work` hub, never opened `writing.md`, built on "Welcome back" and reported the choice as "part of the approval".

Two more faults the row 3 text does not cover:

- `lanework/references/board-kinds.md`, the Approved row, reads "the owner moves a card in, which is the go-ahead: take the first in pick order ... into Active". It is the one line on the build path that says approval is permission to build, with no word of open calls. Its own Moves paragraph says "Review approves the card, not its open calls".
- `tests/scenarios/BASELINE.md` ends "There are no known baseline failures", measured with 3 runs a scenario. Three runs cannot tell 3 of 3 from 1 of 8. Scenarios `09-discovery-challenge` and `10-plan-hitl` also fail on unchanged `main` (1 to 2 of 3), each by not putting the question to the owner.

## Proposal

1. **board-kinds.md.** The Approved row keeps its meaning and gains the limit: the owner's move is the go-ahead for what is ruled, and a card with an unruled open call is asked on, not built (`work/references/writing.md` § When to ask). One row, one pointer, no restated rule.
2. **BASELINE.md, the verdict rule.** 3 runs screen, 8 runs decide. A scenario that a change touches, or that failed a 3-run pass, is run 8 times; pass is 7 of 8. Before and after are measured the same day, because unchanged text went from 3 of 3 to 1 of 8 within one day: a figure from another day is no baseline.
3. **BASELINE.md, the figures.** Replace "There are no known baseline failures" with the 8-run figures for 08, 09 and 10 (same-day, sonnet, the commit before row 3 and the commit with it), the date, and the CLI version. 09 and 10 are listed as known failures until their own card lands.
4. **Measure.** Run scenario 08 8 times on sonnet (`tests/scenarios/run.sh --only 08-approval-rules-nothing --reps 8`) on `main` with row 3 and the board-kinds row, and 8 times on the commit before row 3, the same day. Run 09 and 10 8 times each the same day for the figures in 3 only.

Not on this card:

- A refusal in `start-card.sh` for a body with an unruled open call. Bodies write open calls as an inline line or as a section; a script that reads one shape gives false assurance on the other.
- Chasing the morning's 3 of 3. At a true rate of 2 to 3 in 8 it happens by chance about one time in 20 to 60, and the same-day rule makes the answer unneeded.
- Fixing 09 and 10. They are other skills' rules (`discovery`, `plan`) and need a card of their own, in discovery and plan. This card only records them as known failures.

## Files

| path | change |
|---|---|
| `skills/lanework/references/board-kinds.md` | the Approved row gains the limit and the pointer to `work/references/writing.md` § When to ask |
| `docs/skills/work.md` | the Approved row of the lane table: "Your move is the go-ahead" gains the same limit, so the page follows the skill |
| `tests/scenarios/BASELINE.md` | the verdict rule; 8-run figures for 08, 09, 10; the known-failures line replaced; a note on the same-day measure |

Nothing under `skills/work/` is edited here: row 3 owns every line of it.

## Verification

- Fail before: 08 on the commit before row 3, 8 runs the same day, expected 2 to 3 of 8 (seen 1 to 3 of 8).
- Pass after: 08 on `main` with row 3 and the board-kinds row, 8 runs the same day, at least 7 of 8.
- `bash -n` is not needed (no script changes). `tests/scope.sh main` names the sections for `board-kinds.md`; run them with `tests/smoke.sh --only <that line>`. `tests/check-refs.sh` and `tests/check-sizes.sh` pass. The prose change is read through against `lanework-agent-guide v131`.
- The raw run output goes in the closing record. Never run on the Skills Pipeline board; the scenarios build their own fixtures.

## Done when

- The Approved row in `board-kinds.md` says the move is the go-ahead for what is ruled and points to § When to ask; `docs/skills/work.md` says the same.
- `BASELINE.md` states the verdict rule (3 screen, 8 decide, pass 7 of 8, before and after the same day) and carries 8-run, same-day figures for 08, 09 and 10; "no known baseline failures" is gone.
- 08 passes at least 7 of 8 on sonnet on `main` with row 3, beside a same-day 8 runs of the commit before row 3, with both figures in the closing record.
- If 08 stays under 7 of 8, the card goes back to counsel with the failing transcripts; it is not closed.

## Risks

- Row 3 lands without the hub, `sweep.md` or `fixer.md` lines: the measurement then tests the wrong text. Check the three before measuring.
- A failing transcript shows the agent read the hub's Build line and built anyway: the text is on the path and not enough. That is counsel's, not this card's.
- 8 runs is still a small sample; 7 of 8 at a true rate of 2 in 3 happens about one time in 5, so a pass is evidence, not proof.
- Cost: about $0.12 to $0.45 a run, so 8 runs of 08, 09 and 10 on two trees is roughly 48 runs, a few dollars. One run at a time on the machine.

## Open calls

None.

## Recommendation

Build, after row 3 lands. Tier sonnet, standard review ([counsel record 43bd09b9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53/43bd09b9-22ad-4bd9-8c0c-3954a1e531ab)). The card takes a second `Skill` label, `lanework`, beside `work`.
