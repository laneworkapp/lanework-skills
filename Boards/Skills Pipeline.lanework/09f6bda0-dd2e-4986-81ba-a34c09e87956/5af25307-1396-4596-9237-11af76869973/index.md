---
schema: 1
kind: card
title: "Scripts outside lib.sh misread a file that starts with a byte-order mark"
order: 5120
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T12:38:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:23:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T14:53:55Z
---
Found by the reviewer of [A card or lane file that starts with a byte-order mark reads with no title and no order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d154804-70ad-40cb-9d7d-7903526a86a5), and left out of that card, which is scoped to `lanework/scripts/lib.sh`.

## What is wrong

28 places in 17 scripts find the frontmatter with their own match on line 1. On a file that starts with a byte-order mark the match fails: under the C locale for most (a scheduled job, CI), in every locale for a few. Only a file saved by an outside editor can carry a mark; the app and the scripts never write one, the app refuses such a file, and the board's validator fails it by name.

Measured on throwaway boards, one marked file at a time, in both locales:

| harm | what happens | scripts |
|---|---|---|
| 1 | A held lease reads as lost: a false Lease lost comment is posted, the agent is told to stop, and `list` hides the lease. C locale. | `lanework/scripts/lease.sh`, and through it `start-card.sh`, `resolve-ticket.sh`, `post-comment.sh` |
| 2 | The owner-answer gate is skipped: a question settles without an answer and keeps its `waiting`. A marked card in every locale, a marked ask under C. | `discovery/scripts/settle-question.sh` |
| 3 | A lint reports clean on a file with a real fault, or reports a fault that is not there. C locale. | `work/scripts/lint-leases.sh`, `lint-stamps.sh`, `lint-waiting-clears.sh`, `lint-ask.sh` |
| 4 | A ticket resolves and moves but keeps its claim. UTF-8 locale. | `plan/scripts/resolve-ticket.sh` |
| 5 | A write is refused or half-lands with "no frontmatter", which does not name the cause. `post-ask.sh` posts the ask and leaves `waiting` unset. | `move-card.sh`, `label-card.sh`, `post-ask.sh`, `lease.sh`, `heal-board.py`, `heal-descriptors.py`, `lanework-merge.py` |

Already right: `migrate-asks.py` skips a marked comment and names the mark.

## Impact

Rare, since it needs an outside editor to save a board file with a mark. When it happens the two worst rows act on the board wrongly without saying why, and the lints that should catch a broken file are the ones blinded by it.

## Proposal

One rule for every script: **read through the mark, never write to a marked file, and say so by name.**

- **Read**: one shell helper in `lanework/scripts/lib.sh` and one Python reader, each dropping a leading mark, replace the 28 separate matches. Listings, leases, lints and gates then see a marked file as the app would see it without the mark.
- **Write**: a script about to change a marked file refuses with a message that names the mark and the fix (save the file without it), and writes nothing. The app refuses the file anyway, so a write to it helps nobody.
- **Report**: `lint-stamps.sh` gains one finding, a board file that starts with a mark, so a sweep surfaces it.

The other way, considered and not recommended: refuse marked files everywhere, reads included. It is less code, but a single marked card would then break `read-board.sh` and every lint for the whole board.

## Files under `skills/`

- `lanework/scripts/lib.sh`, `lease.sh`, `heal-board.py`
- `work/scripts/move-card.sh`, `label-card.sh`, `post-ask.sh`, `start-card.sh`, `lint-ask.sh`, `lint-leases.sh`, `lint-stamps.sh`, `lint-waiting-clears.sh`
- `discovery/scripts/settle-question.sh`
- `plan/scripts/frontier.sh`, `claim-ticket.sh`, `resolve-ticket.sh`
- `heal/scripts/heal-descriptors.py`, `merge/scripts/lanework-merge.py`, `migrate/scripts/migrate-asks.py`
- `work/references/sweep.md`: one row for the new lint finding

Plus smoke cases in `tests/smoke.sh`: one per row of the table above, each on a marked file in both locales.

## Risks

Medium, from breadth: 17 scripts, among them the lease and merge code. Each change is small and mechanical, and every script already has smoke cases that must stay green. `lint-ask.sh` and `post-ask.sh` are being rewritten on [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5), so this builds after that card merges. `heal-board.py` is a hand port of the board's healer: the reader change must not alter what it writes, and the side-by-side smoke cases check that.

## Verified by

`bash -n`, the new smoke cases, the marked-against-unmarked comparison from the measurement re-run on the fixed tree with zero silent differences, and the full smoke run.

## Done when

- On a board with one marked file of each kind, every script in the table gives the unmarked result for a read and a refusal that names the mark for a write, in both locales.
- `lint-stamps.sh` reports the marked file.
- No script outside the two shared readers matches line 1 for frontmatter on its own.

## Recommendation

Approve, to build after the question-format card merges. Patch release material.
