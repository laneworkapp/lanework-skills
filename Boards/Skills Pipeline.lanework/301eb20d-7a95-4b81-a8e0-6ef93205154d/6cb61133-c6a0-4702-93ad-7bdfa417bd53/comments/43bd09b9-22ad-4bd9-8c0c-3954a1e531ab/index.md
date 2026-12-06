---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:56:36Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:56:36Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the text half folds into row 3 of the text cut; this card waits for it, then measures and fixes the baseline rule.**

- **Approach**: the row 3 branch (`row3-work`, `c6fb32eb`) already puts the rule on the build path: the hub's Build line, `sweep.md` (both Approved rows and step 1 of building a card), `fixer.md`, `lead.md` dispatch, and "a recommended option rules nothing" in `writing.md`. This card edits none of those files: a second branch on the same lines only makes a conflict.
- **What stays on this card**, after row 3 lands:
  1. `lanework/references/board-kinds.md`, Approved row: "the owner moves a card in, which is the go-ahead" is the one line on the path that says the opposite. It gains the qualifier (a go-ahead for what is ruled) with a pointer to `work/references/writing.md` § When to ask. Row 3 does not touch this file. The card takes a second `Skill` label, `lanework`.
  2. Scenario 08, 8 runs on sonnet, on that text.
  3. `tests/scenarios/BASELINE.md`: the verdict rule, and the 8-run figures for 08, 09 and 10. "No known baseline failures" no longer holds.
- **Verdict rule**: 3 runs screen, 8 runs decide. A scenario whose rule a change touches, or that failed a 3-run pass, is run 8 times; pass is 7 of 8. Before and after are measured the same day: unchanged text went from 3 of 3 to 1 of 8 within one day, so a figure from another day is no baseline.
- **Not**: a refusal in `start-card.sh` for a body with an unruled open call. Bodies write open calls as an inline line or as a section; a script that reads one shape gives false assurance on the other.
- **Not**: chasing the morning's 3 of 3. At a true rate of 2 to 3 in 8 it happens by chance about one time in 20 to 60. The same-day rule makes the answer unneeded.
- **Split and order**: row 3 lands first. Then one worker here. Scenarios 09 and 10 are other skills' rules (`discovery`, `plan`): a card of their own, listed as known failures in the baseline meanwhile.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: 08 at 7 of 8 or better on `main` with row 3, beside a same-day 8 runs of the commit before row 3.
- **Open calls**: none
- **Back if**: 08 stays under 7 of 8; row 3 lands without the hub, `sweep.md` or `fixer.md` lines; a failing transcript shows the agent read the hub's Build line and built anyway.
