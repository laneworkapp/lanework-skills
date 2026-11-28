---
schema: 1
kind: card
title: "Watch: an ask settled off the board keeps printing as unmarked"
order: 1024
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-28T21:36:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T21:36:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
An ask that was settled off the board (a ruling relayed from chat, an ask withdrawn) keeps printing as `unmarked` on every arming pass, and the guide's remedy for that line would put a fresh waiting mark on a closed card.

## What happens

Measured by the reviewer of [9e48ab1e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9e48ab1e-8cb2-4dab-8644-34dcfef43f25), on a scratch copy of a 1157-card pipeline board: the new `unmarked` line fires on 3 cards, two in a Rejected lane and one in Tasks. Each ask was settled without a human comment on the card:

- a ruling given in chat and recorded by the agent;
- an ask the agent withdrew after the owner deferred it;
- a record resuming work after the owner acted.

The rule is as shaped: only a human comment answers an ask, and a withdrawal counts as a finding. So the line is right by the rule. But the `arming.md` row says to set `waiting` on that ask by hand. On these cards that marks a closed card as waiting, and only a human comment clears the mark.

## To decide when shaping

- Whether a lane that ends a card's life (Rejected and the like) is skipped as Done is. The pass knows Done by title today.
- Whether the remedy row should say: read the card first, and when the ask was settled off the board, report it and set no mark.
- Whether an agent can close its own ask in a way both the arming pass and `lint-waiting-clears.sh` accept, or whether that stays the owner's alone.

## Smaller, from the same review

The arming pass and `lint-waiting-clears.sh` hold the rule twice and differ on three rare shapes: a comment whose `by` has no `kind`, a stamp with an offset in place of `Z`, and a CRLF card that carries `waiting`. The last is in the lint and is older.
