---
schema: 1
kind: card
title: "Define the shaper role: a roster row and its own procedure file"
order: 190464
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:11:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
modified: {at: 2026-12-05T13:53:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card gives the shaper what the fixer has: a roster row and a procedure file, so a shaped proposal meets one written bar whoever shapes it.

## What this is

Every card that reaches the owner's gate is shaped, but the shaper is the one role with a stamp name and no definition.

- `skills/work/references/companions.md` lists it among the role names: "subagents their role (`fixer`, `reviewer`, `shaper`, `counsel`)".
- `skills/work/references/counsel.md` binds it: "The session, the fixer and the shaper follow it."
- `skills/work/references/team.md` has no row for it, and no file says what a finished proposal holds. The bar is only in the board's own sheet ("A card is ready to build when its body names the files...") and the Shaping lane body ("scope, the skills and files it touches, risks and a recommendation").
- The only shaper instruction in the skill is a paragraph at the foot of `skills/work/templates/farmed-prompt.md` ("Shapers are the usual offenders..."), and it tells the shaper to post its own ask. That contradicts `team.md` § Channels: "a question only the owner can settle → lead → an ask ... one voice rings the bell".

The rules a shaper needs are otherwise spread out and already have homes: open calls and the ruling edit in `skills/work/references/writing.md` (§ When to ask, § Card bodies), the shaping START in `writing.md` § START, who moves a card out of Shaping in `skills/lanework/references/board-kinds.md`, and the grouped-lane label rule in `skills/work/references/sweep.md`. What has no home: the default sections of a proposal, checking the body's claims against the code, the overlap check against other cards, the Build / Fold / Drop line, and what the shaper hands back.

## Proposal

- **A roster row** in `team.md`, in the existing columns: shaper; 1 per card the session farms for shaping; spawned by the session, after counsel when below the top tier; lives until its proposal is checked; writes no code; no heavy builds; no worktree; stamps `shaper`; tier `tiers.md`, sonnet default, or the counsel record's. The **proposal reviewer** placeholder row leaves in the same edit (its replacement is [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1)). `team.md`'s opening line widens from "a coding campaign" to the roles a session spawns, so it stays the one roster (one topic, one file) rather than a second roster appearing elsewhere.
- **A procedure file**, `skills/work/references/shaper.md`, about 400 words, telegraphic. It holds only what has no home today and links the rest:
  - intro (2 lines): one card in Shaping → a finished proposal in the body and one record. Stakes nothing, moves nothing, posts no ask, writes no code. The same procedure binds the session when it shapes a card itself (`sweep.md` § Farm decides when to farm).
  - `## 1. Read`: the guide, the sheet, the lane body, the card and its whole thread, every linked card, the counsel record if any (binds), the repo `CLAUDE.md`.
  - `## 2. Check`: every claim in the body against main as it is now, by function name or a short quoted fragment, never a line number (`evidence.md` E9). Overlap: the cards in Shaping, Proposed, Approved and Active (`lanework/scripts/read-board.sh`), each linked, Fold where one fixer should do both. A repro only on a throwaway board from `mktemp -d`, never the board itself.
  - `## 3. Proposal`: the board sheet's sections win (`writing.md` § Card bodies). A sheet that names none gets the default: a one-sentence outcome first, then What is wrong (a repro, or the exact text for a prose fault), Proposal, Files (every path and what changes), Verification (fail-before and pass-after), Done when, Risks, Open calls, Recommendation (one line: Build, Fold into a card link, or Drop, with the reason). An existing Source section stays last. The body write restamps `modified` and leaves every other key (`lanework/references/writes.md`). A grouped lane's label: `sweep.md`.
  - `## 4. Open calls`: each one tested first. Settled by the repo's rules, the counsel record or the board → decided in the body, with the reason. A real one → its open-call line in the body (`writing.md` § When to ask) and the ask text, in the shape of `templates/ask.md`, handed back to the session, which posts it (`team.md` § Channels).
  - `## 5. Hand back`: one record on the thread (`post-comment.sh --name shaper`, the session's `--session` label, since it works under the session's lease); exit 3 = lease lost, stop. Report to the session: recommendation, claims found wrong, open calls with their ask text, any second label the card needs. The session then has the proposal checked ([c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1)), posts the asks, and moves the card as the lane body says.
- **No shaper prompt template.** The fixer runs on `templates/farmed-prompt.md` plus `fixer.md`; the shaper does the same with `shaper.md`. The shaping paragraph at the foot of `farmed-prompt.md` becomes one line pointing at `shaper.md`, and stops telling the shaper to post the ask.

Decided here, not open:

- *Subagent on every card, or only when the session farms?* `sweep.md` § Farm already decides when work is farmed, and `shaper.md` binds whoever shapes, so both cases are covered without a new rule.
- *Do the rules already live in `writing.md` and `board-kinds.md`?* Partly, as listed above. `shaper.md` links those and states only the five things with no home.
- *Who posts the shaper's asks?* The session. `team.md` § Channels already routes owner questions through one voice, and the proposal check in [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1) can change the open calls, so the asks wait for it.

## Files

- new `skills/work/references/shaper.md`: as above.
- `skills/work/references/team.md`: the opening line; the shaper row; the proposal-reviewer row removed; `shaper.md` added to "Each role's procedure".
- `skills/work/SKILL.md`: a topics row, "shaping one card into a proposal (shaper) | `references/shaper.md`".
- `skills/work/references/sweep.md`: the Shaping-to-advance row and § Farm's prompt line cite `shaper.md`.
- `skills/work/references/counsel.md`: § The record binds cites `shaper.md` beside the shaper.
- `skills/work/templates/farmed-prompt.md`: the closing shaping paragraph replaced by one line citing `shaper.md`.
- `README.md` § Sizes: a `shaper.md` row and new counts for every changed file, the `work` total and the summary row.

`skills/work/references/lead.md`, listed before, never mentions shaping and is left alone. `companions.md` already lists `shaper` and is left alone.

## Verification

- `tests/check-refs.sh` and `tests/check-sizes.sh` pass, then `tests/smoke.sh` passes (it runs both).
- The § Sizes rows equal `wc -w` of each changed file.
- `shaper.md`, the `team.md` rows and the changed `farmed-prompt.md` line are read once against the board's guide (`lanework-agent-guide v130`): stamping, the ask and `waiting`, comments, body edits.
- `grep -rn 'proposal reviewer' skills` prints nothing, and no rule in `shaper.md` is restated from the files it links.

## Done when

- `team.md` has a shaper row in the same columns as the others and no undefined row.
- `shaper.md` exists with the five sections above and is cited from `SKILL.md`, `team.md`, `sweep.md`, `counsel.md` and `farmed-prompt.md`.
- No file tells a shaper to post an ask.
- `tests/smoke.sh` passes and the guide read is recorded on the thread.

## Risks

- A default proposal shape could override a board's own bar. Mitigated: the sheet's sections win, and the default applies only where the sheet names none.
- Moving the ask from the shaper to the session adds one hand-off. A session that forgets it leaves an open call with no ask, which `sweep.md`'s "Approved, unruled" row already catches at the next sweep.

## Open calls

None. The two listed before are decided above.

## Recommendation

Build, with [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1) folded in: both rewrite the `team.md` roster and the shaping hand-off, and the proposal check reads against the bar this card writes. [f8ccf948](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011) builds after, adding its row to the roster this card settles.

## Source

The role review in the 0.15.0 counsel session, 2026-12-04.
