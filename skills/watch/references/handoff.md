# The hand-off

`watch` knows the board; the worker knows one card. `watch` picks a card, hands it to a worker, and makes every move. The worker does what the card and the lane body describe, writes on that card only, and ends with an outcome (`outcomes.md`).

| | `watch` | the worker |
|---|---|---|
| knows | lanes, roles, order, every card's place | the card, the lane body, the allowed outcomes |
| writes | moves, leases, its own replies | records and asks on the one card; the work itself, where the lane body puts it |
| never | does a card's work in this session | moves a card, stakes or releases a lease, writes another card, reads the board to decide where a card goes |

The worker is the `work` skill, run in a subagent. Another skill may take its place if it keeps to this file and `outcomes.md`.

## Before the hand-off

1. A card is handed off only from a lane with a `work` role. A lane with `pick` and no `work` (cards wait there) → no hand-off: `watch` takes the card and routes it forward itself.
2. Read the card whole. `waiting` set, or a live lease → not free: no hand-off, one report line.
3. **Stake** immediately before the hand-off: `lanework/scripts/lease.sh stake <board> <card-uuid> --model m` (`lanework/references/lease.md`). Refused → no hand-off, one report line. The lease is the session's: the worker's writes pass under it.
4. One card per worker. Several free cards → several workers in parallel, each with its own lease.

## What is handed

One subagent per card, tier named (`work/references/tiers.md`), prompt from `work/templates/farmed-prompt.md` with these in its Task:

| item | why |
|---|---|
| the card's path | the spec the work is done from |
| the lane body, pasted whole | what the work in this lane is. The worker has no other source |
| the allowed outcomes, by name, from the lane's stage | the worker reports one of them and nothing else |
| `watch/references/outcomes.md`, by path | what each outcome requires on the card, and the report's form |
| "never move the card" | the worker ends by reporting, never by moving |

Keep the agent's id with the card until the hand-off ends.

## While the worker runs

- The lease renews on the session's timer. A lease lost (the worker reports a write exiting 3) → stop the worker, post **Lease lost** (`lanework/references/lease.md`), move nothing.
- The owner comments on the card mid-work → `watch` replies as for any owner comment (`responding.md`), and sends a ruling to the worker.
- The lane goes out of scope, or loses its `work` role (`events.md` item 9) → stop the worker at the next safe point, release, one report line.

## After the report

1. Read the report's last lines, then the card: the record or ask the outcome requires must be there (`outcomes.md` § A report `watch` cannot use).
2. Route, release, commit as `outcomes.md` § What `watch` does with each. The worker's writes and the move ride in one commit.
3. Report to the user (`responding.md` § Report to the user).
