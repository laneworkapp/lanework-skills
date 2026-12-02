---
schema: 1
kind: card
title: "Scripts outside lib.sh misread a file that starts with a byte-order mark"
order: 1024
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T12:38:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:38:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Found by the reviewer of [A card or lane file that starts with a byte-order mark reads with no title and no order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d154804-70ad-40cb-9d7d-7903526a86a5), and left out of that card, which is scoped to `lanework/scripts/lib.sh`.

## What is wrong

Scripts outside `lib.sh` find the frontmatter with their own match on line 1. On a file that starts with a byte-order mark, under the C locale (a scheduled job, CI), the match fails. Only a file saved by an outside editor can carry a mark; the app and the scripts never write one.

| what happens to a marked file | scripts |
|---|---|
| a lint reports nothing, so a real fault is missed | `work/scripts/lint-stamps.sh`, `lint-leases.sh`, `lint-waiting-clears.sh`, `lint-ask.sh` |
| a write is refused with "no frontmatter" (safe, but the reason is wrong) | `work/scripts/move-card.sh`, `label-card.sh`, `post-ask.sh`, `lanework/scripts/lease.sh` |
| a read finds no frontmatter | `work/scripts/start-card.sh`, `plan/scripts/frontier.sh`, `lease.sh` |
| reads no frontmatter in any locale | `merge/scripts/lanework-merge.py` |

Not traced, may be the same: `lanework/scripts/heal-board.py`, `heal/scripts/heal-descriptors.py`, `discovery/scripts/settle-question.sh`, and the `plan` ticket scripts.

## Idea

One shared way to open a board file with the mark dropped, used by every script, with one smoke case per kind of reader. Or the opposite call: one lint that reports a marked file as broken, since the board guide says files carry no mark, and no reader changes.
