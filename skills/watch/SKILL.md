---
name: watch
description: "Live watch on one or more Lanework boards: replies to your new comments, folds in rulings, and farms out the work a board's lanes hand to agents. Run as /watch <board>..."
disable-model-invocation: true
---

# Watch

This session stays up, watches one or more boards, and acts on what the owner writes or moves, and on cards free to pick in lanes agents work, until told to stop. Runs only as `/watch <board> [<board>...]`: names or paths, none → `references/arming.md` § Boards.

`watch` knows the board: lanes, roles, order, every card's place. It picks cards, hands each to a worker, and makes every move. It never does a card's work in this session. The worker (the `work` skill, in a subagent) knows one card, never moves it, and ends by reporting an outcome. Base: the `lanework` skill (reading and writing a board).

| step | file |
|---|---|
| arm the watch: boards, Monitor, what to tell the user | `references/arming.md` |
| classify every card at arming: owner comments to answer, cards to arm, held cards, lapsed leases | `scripts/arm-pass.sh` |
| handle an event: skip, read, classify, BULK | `references/events.md` |
| respond to the owner: rulings, asks, commits, reporting | `references/responding.md` |
| hand a card to a worker: who knows what, the stake, the prompt, after the report | `references/handoff.md` |
| the outcome words, the report's form, what each does to the card and the lease | `references/outcomes.md` |
| the watcher, and why it diffs snapshots | `scripts/watch-boards.sh` |
