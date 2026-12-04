---
schema: 1
kind: card
title: "move-card --clear-waiting still works though writing.md says nothing clears it"
order: 176128
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:13Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T18:19:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card brings the scripts that drop a card's `waiting` in line with the rule that only the app clears it, apart from the owner's off-board-ruling trial.

## What is wrong

The guide says only the app clears `waiting`. `skills/work/references/writing.md` § The ask records the owner's one exception (recording an owner ruling given off the board) and ends with "Nothing else lets you clear it, `move-card.sh --clear-waiting` included". Yet the flag still exists and removes the key. `skills/plan/scripts/resolve-ticket.sh` drops `waiting` on every resolve, and on every ticket it unblocks, with no check that anyone answered. `skills/discovery/scripts/settle-question.sh` drops it too, but only after its lint finds owner words on the card (a human answer, or a quoted ruling record); otherwise it refuses.

Repro: `post-ask.sh` on a card, then `move-card.sh <board> <card> Done --model m --clear-waiting`: exit 0, the `waiting` key is gone. The resolve case is pinned by the existing smoke case "resolve-ticket.sh ... drops a block-form list waiting whole".

## Proposal

- **Remove `--clear-waiting`** from `move-card.sh`. Nothing under `skills/` passes it; only smoke does. A caller that still passes it gets the usual unknown-argument exit 2, which is loud.
- **`resolve-ticket.sh` stops dropping `waiting`**, on the resolved ticket and on the tickets it unblocks; it still drops `claimed`. In the plan flow `waiting` is already gone by resolve time when the owner answered: the app clears it on an answer on the card, and the trial's record clears it for an off-board ruling. So the drop only ever fired on an unanswered ask, the case the rule forbids hiding.
- **`settle-question.sh` keeps its drop** and is named in `writing.md` as the one script that applies the exception, because its lint refuses a clear with no owner words.
- `writing.md`'s last exception line becomes: nothing else clears it; `settle-question.sh` applies this rule and refuses without owner words.

Gating `resolve-ticket.sh` on the same lint as `settle-question.sh` was rejected: more code for the same result, since the plan flow settles `waiting` before resolving.

## Files

- `skills/work/scripts/move-card.sh`: drop the flag, its `CLEAR` variable and awk branch, and the header and usage text.
- `skills/plan/scripts/resolve-ticket.sh`: drop the `waiting` removal from `restamp()` and the header's two mentions.
- `skills/work/references/writing.md` § The ask, the trial's last bullet.
- `tests/smoke.sh`: the move-card case (around "waiting kept by default, dropped with --clear-waiting"), the resolve case (around "drops a block-form list waiting whole") and plan P5 ("waiting dropped with it") now assert the opposite; one new case below.

## Verification

- Smoke: `move-card.sh ... --clear-waiting` exits 2 and writes nothing; a plain move keeps `waiting` byte for byte.
- Smoke: a Working ticket wearing a block-form `waiting` resolves with `waiting` intact and `claimed` gone; an unblocked ticket keeps its own `waiting`.
- The settle-question cases pass unchanged.
- `tests/smoke.sh` whole, then the repro rerun on a scratch board: exit 2, `waiting` still there.

## Done when

- `move-card.sh` has no `--clear-waiting`, and `resolve-ticket.sh` never removes `waiting`.
- `writing.md` names `settle-question.sh` as the only script that drops `waiting`, under the trial.
- The smoke cases above pass.

## Risks

- A plan session that resolves a ticket whose ask nobody answered now leaves the mark on a Resolved card. That is the point: the ask is still open, and the mark shows it.
- A resolved ticket answered on the card but resolved before the app reloaded keeps the mark until the next load, which then clears it.

## Open calls

- ~~**Whether `resolve-ticket.sh` keeps clearing `waiting` when it closes a ticket.** The card as filed left this to the owner. Options: *Stop* (recommended): as proposed above, it stops, and `settle-question.sh` is the one script named in `writing.md` because it refuses without owner words. *List*: both closing scripts keep their clear and `writing.md` names both as allowed. The flag is removed either way: `writing.md` already rules it out.~~ **ruled 2026-12-04: Stop. `resolve-ticket.sh` stops clearing `waiting`, and only `settle-question.sh` may, as proposed.**

## Recommendation

Build: it makes code and `writing.md` agree with the guide by removing behavior, not adding any. No overlap with the other shaped cards.
