# `watch`

A standing watch on one or more boards. The session stays up, answers your new comments, folds in your rulings, and picks up the work that a board's lanes hand to agents, until you tell it to stop.

## When to use it

You start it yourself, by typing the command at the start of your message. It starts only by that command, never on its own and never because you asked for something similar.

```
/lanework:watch <board> [<board>...]
```

Name each board or give its path. With no board named, it watches the project's only board, or asks which if there are several or none. A name is matched against the project's board folders (`Boards/`, then `Lanework/`, then the older `Pitlane/`) first, then `~/`. If there is no match or more than one, it asks. See [Install](../install.md) for setup. `watch` builds on [`work`](work.md) and [`lanework`](lanework.md) and adds only the watch loop and how it responds.

## What it does

1. **Checks.** Before it writes anything to a board, it runs the watcher with `--check`, which makes the watcher's start refusals (such as a missing `fswatch`) and stops. If one fires, it shows you the message and arms nothing.
2. **Arms.** It reads each board's guide, the board body and every lane body, so later it can act without re-reading. Lane bodies matter because that is where a lane says it is out of scope for agents.
3. **Catches up.** Nothing fires for cards that are already sitting there, so it catches up on what happened while no one was watching and classifies every card once. It sorts them as follows:
   - A newest comment from you with no agent reply is answered, unless a later record or the body already covers it.
   - A card in an agent lane with no lease, and no `waiting` mark, is work to pick up (in Approved, only the first card in pick order: lowest priority rank, then lane order, with unranked cards last).
   - A card held by a live lease is reported with the minutes left, and never worked, whoever holds it.
   - A lapsed lease is reported with the minutes since it lapsed. It is never taken over or released. You free it, or ask an agent to take it over through `work`.
   - A question left on a card with no `waiting` mark is reported, and the agent sets the mark on it if the question is still open. It never posts the question again.
   - A card in a working lane that was worked without a lease is reported.
4. **Tells you.** It says which boards it watches and reports the held cards, lapsed leases and other lines it left alone.
5. **Watches.** A background monitor reports each changed file. It needs `fswatch` and does not run without it: the watch stops with a message saying to install it. The agent skips its own writes and lanes marked out of scope. It also reacts when a board's instruction sheet, a lane's description or the board's guide is edited: it re-reads the file before its next write, and checks the cards again if the change alters which lanes agents work. If you edit a lane out of scope while the agent holds a card in it, the agent stops at the next safe point and releases the card.
6. **Responds to you only.** A comment counts as yours when it has no agent stamp, or is stamped as human. Comments from agents and other sessions are read for context and never answered. A move receipt written by the app is a record, not something to reply to.

### How it responds

- **A ruling or discussion** (an answer, a clicked option, an opinion): it folds the ruling into the card body, applies the lane exit if that was the last open call, and replies with a short record saying what was recorded, the card's state, and who acts next. A "Recap" click is not a ruling. It gets the plain-terms explanation and a fresh ask. An "Add Context" click on a record is not one either. It gets a reply with what the record left out, and any question still open on the card stays open.
- **A move into an agent lane** is a work order. A card you drag into one, or one found waiting at start-up, is started with a lease and worked, provided the lane body agrees, the card is not waiting on anyone, and nobody else holds it. A move into any other lane is never a work order. It is surfaced in the next message. When the session is on a cheaper model, it consults counsel before taking the card.
- **Work you ask for**: when the session is on a cheaper model, it first consults counsel (see [`work`](work.md)) before taking a card or handing off a request. It then posts a plan, hands the work to subagents at the right tier, and reviews what comes back. A substantial coding card gets the build cycle described in [`work`](work.md), with the watch session as lead.
- A question for you goes on the card as its own ask, with buttons, never as a handle in a reply.
- After each handled event it reports in chat: the board, what arrived, what it did, and what waits at a human gate.

## What it changes

Each handled comment becomes one commit in that board's repo, covering the card body and the agent's reply, followed by a push. It writes replies, body edits, lane moves for rulings, and card leases. It claims a card only just before working it and releases it when the card reaches a gate or is done. Subagents never claim cards.

## Good to know

- It runs until you say "stop" or the session ends. After a resume you must type `/lanework:watch` again.
- To watch fewer boards, stop it and start again with the ones you want. Release any card that was left held at stop.
- Clearing the conversation does not stop the monitor. Events keep arriving, and the agent re-reads each board's guide before acting on one. Say stop if you have moved on.
- After the conversation is compacted, the agent re-reads the boards and git rather than trusting its summary.
- Two boards with the same folder name need separate monitors.

## Reference

- Scripts: [`watch` scripts](../scripts/watch.md)

| File | What it covers |
|---|---|
| `skills/watch/references/arming.md` | Start-up, the catch-up pass, the monitor |
| `skills/watch/references/events.md` | How each change is read and classified |
| `skills/watch/references/responding.md` | Rulings, work orders, commits, reports |
