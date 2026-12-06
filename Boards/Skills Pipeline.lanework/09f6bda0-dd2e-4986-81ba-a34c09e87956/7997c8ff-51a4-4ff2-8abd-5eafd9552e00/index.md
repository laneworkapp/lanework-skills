---
schema: 1
kind: card
title: "Catch a card that was shaped but never checked"
order: 20480
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:53:03Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:57:51Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:27:51Z
---
A sweep will find a card left in Shaping with its proposal written but its check, asks or move not done, and resume it there.

## What is wrong

On main, `work/references/sweep.md` § Inventory has one Shaping row, **Shaping to advance**: "Shaping, below the board's proposal bar". A session can end after the hand-back, after a `CHECK: change`, after a passed check with asks unposted, or after the ruling with the move unmade. Each leaves a card at the bar that no row routes. The triage report flags its lapsed lease but names no next step.

## Proposal

Per [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/12818600-ab2d-4558-975f-b944e25c7e8f): one new row beside **Shaping to advance**, prose only, no key, marker or script.

Row **Shaping, stranded**: Shaping, at the proposal bar, no live lease → resume at the first step still owed, but only on a card the stamps show is unmoved. The steps go in a short block under the table, written telegraphically:

- Read the card's stamps and thread **before any write**: a lease write replaces `modified`.
- `waiting` set → report. No move, no second ask.
- **Back below the bar** → **Shaping to advance**. Counted from the newest hand-back or `CHECK` record, any of:
  - a later owner comment that answers no ask;
  - `modified` later and with no `by`, unless an answered ask's open-call line is still unfolded (the owner's answer, not a bounce);
  - a later `**START:` (shaping began again and never handed back).
- **Not shown unmoved** → report it (at the bar, not moved); no check, fold or move. Either:
  - `modified` later than that record, with a `by` whose session is not the one on the newest hand-back record (`CHECK` records carry none);
  - a lapsed `claimed` from a session with no record on the thread.
- Else (`modified` not later, or later from that session: its renewals and fold; or the unfolded-answer case) the first that fits, then on down the hand-off order of `shaper.md` § 5:
  - newest `CHECK: change`, no later hand-back, a round left → shaper, then check;
  - no round left → its open points are open calls;
  - hand-back not checked → check (`counsel.md` § Check; its no-check cases apply);
  - open call with no ask → ask; answered and unfolded → fold (`writing.md` § Card bodies);
  - nothing owed → move as the lane body says.

Rounds are not restated: cite `counsel.md` § Check, Rounds. [The sibling card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01) has counsel's ruling that the two-check cap counts per stay in Shaping, so a later session continues the count. That replaces this record's fallback ("a new hand-back starts at round 1"), which it defers to the sibling.

A round-2 `CHECK: change` is covered because no `CHECK: ready` ever follows it; reading "checked" as "has a ready" would strand that card for good.

## Files

- `skills/work/references/sweep.md`: the row and its block. `counsel.md` and `shaper.md` are cited, not edited.
- `docs/skills/work.md`: the sweep sentence in § Sweeps and triage, and § Shaping.
- `README.md` § Sizes: recount last.

## Verification

Walk each case from the skill text alone. Before: on main no row routes the first six. After: each reaches one next step with one owning file.

1. Handed back, no check → check.
2. `CHECK: change`, nothing later → shaper, then the next round.
3. Second `CHECK: change`, asks unposted → asks.
4. `CHECK: ready`, asks unposted → asks.
5. Ruled, unmoved, both folded and unfolded → fold if owed, move.
6. Ready, no open calls, unmoved → move.
7. Live lease → row does not fire.
8. Owner bounce after a ready check, with a comment and without one → **Shaping to advance**, no move. Same after answered asks. A bounce with no comment, then an agent write with no `**START:` → report, no move.
9. Open ask, `waiting` set → report only.
10. Counsel recused, handed back → no check, on to asks or move.

Then `tests/check-refs.sh`, `tests/check-sizes.sh` and the sections `tests/scope.sh main` names. No script changes, so no smoke case.

## Done when

- `sweep.md` has the **Shaping, stranded** row, and all ten walks give the stated result.
- `docs/skills/work.md` says the same and § Sizes passes `tests/check-sizes.sh`.

## Risks

- Acting only on a shown-unmoved card has a cost: one a second session folded or checked and then abandoned is reported, not moved. So is one whose record carries a session label other than the lease's session id.
- Any owner edit after the check, a priority change included, costs a reshape and a check. That errs on the safe side.
- A top-tier session's own check leaves no record, so a later session checks again.
- Order: lands on one branch with [the sibling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01), that card's commit first. Rebase after [the card-writing cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11), which has uncommitted edits to `docs/skills/work.md` and `README.md`. Land before row 3 of [the skill-text cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14), else rebase onto its `sweep.md` and find the row by its label. [The guide v131 move](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad) is order-neutral.
- The five fixes in worktrees ([18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91), [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50), [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc)) so far touch only `tests/`: nothing here depends on them.

## Open calls

None.

## Recommendation

Build, landing with [the sibling card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01) after its commit. Sonnet; standard review for this part.

## Source

A note from the review of [Define the shaper role: a roster row and its own procedure file](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9).
