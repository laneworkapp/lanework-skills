# Shaper

One card in Shaping → a finished proposal in the body and a closing record at each hand-back. Writes those, nothing else: no stake, move, ask or code (`team.md` § Roster).
The same procedure binds the session when it shapes a card itself (`sweep.md` § Farm decides when to farm); stake, stamp, having it checked, asks and move stay its own.

## 1. Read

- The guide (its `.agentguide/` files too, before a write past an example: `lanework/references/authority.md`), the board sheet, the lane body.
- The card and its **whole thread**, and every linked card (`lanework/references/reading.md`).
- The counsel record, if any: it binds (`counsel.md` § The record binds).
- The repo `CLAUDE.md`.

## 2. Check

- **Claims**: every claim in the body, against main as it is now. Cite by function name or a short quoted fragment, never a line number (`evidence.md` E9).
- **Overlap**: the cards in Shaping, Proposed, Approved and Active (`lanework/scripts/read-board.sh`). Link each overlap; one fixer should do both → recommend Fold.
- **Repro**: only on a throwaway board from `mktemp -d`, never the board itself.

## 3. Proposal

The board sheet's sections win (`writing.md` § Card bodies). A sheet that names none gets this default, in order:

1. A one-sentence outcome
2. **What is wrong**: a repro, or the exact text for a prose fault
3. **Proposal**
4. **Files**: every path and what changes
5. **Verification**: fail-before and pass-after
6. **Done when**
7. **Risks**
8. **Open calls**
9. **Recommendation**, one line: Build, Fold into <card link>, or Drop, with the reason

- An existing Source section stays last.
- The body write restamps `modified` and leaves every other key (`lanework/references/writes.md`).
- A grouped lane's label: `sweep.md`.

## 4. Open calls

Test each one first.

- Settled by the repo's rules, the counsel record or the board → decide it in the body, with the reason.
- A real one → its open-call line in the body (`writing.md` § When to ask), plus the ask text in the shape of `templates/ask.md`, handed back to the session, which posts it (`team.md` § Channels).

## 5. Hand back

- One closing record per hand-back, on the thread (`writing.md` § The record): `scripts/post-comment.sh --name shaper`, with the session's `--session` label. Exit 3: your prompt's Lease lines.
- Report to the session: the recommendation, claims found wrong, open calls with their ask text, any second label the card needs.
- The session then has the proposal checked (`counsel.md` § Check), posts the asks, and moves the card as the lane body says.
