# Outcomes

The words a hand-off ends with. The only way the skill working a card affects where it goes: it reports one, `watch` routes. Both sides read this file: `watch` to act on a report, the working skill to write one.

## The words

| outcome | allowed in | means | on the card before reporting |
|---|---|---|---|
| `finished` | a queue with a `work` role | the work the lane body describes is complete | the closing record, with its evidence |
| `forward` | a gate or intake with a `work` role | the card passes | a record: the decision and why |
| `back` | a gate or intake with a `work` role | the card returns for more work | a record: what is missing, as a list the next worker can act on |
| `not mine` | any lane with a `work` role | the lane body says this card is not this lane's work | a record: which line of the lane body. Nothing else written |
| `asked` | any lane with a `work` role | paused on a question only a person can answer; the work can go on once answered | a record of how far the work got, then the ask (which sets `waiting`) |
| `blocked` | any lane with a `work` role | the work cannot be done here, and no answer alone would restart it | a record: what was tried, what stopped it, then an ask saying what a person has to do (which sets `waiting`) |

- The lane's stage sets the allowed words; the hand-off names them (`handoff.md` § What is handed). A word outside that list is never reported.
- One outcome per hand-off. `asked` ends a turn, not the hand-off: the answer comes back to the same work (§ `asked`).
- Records and asks: `work/references/writing.md`. Asks: `work/scripts/post-ask.sh`.
- **Cold-restart rule.** Every outcome leaves the card enough for a session that has read nothing else: what was done, where the work sits (branch, directory, files), what is left. Before `asked` above all.

## The report

The last lines of the worker's final message, nothing after them:

```
OUTCOME: <word>
<one line: why, naming the record or ask on the card>
```

The card carries the substance; the report only names the word.

## What `watch` does with each

| outcome | route | lease | then |
|---|---|---|---|
| `finished`, `forward` | forward | released in the move's write | commit |
| `back` | back | released in the move's write | commit |
| `not mine` | forward | released in the move's write | commit; the card arrives untouched but for the one record |
| `asked` | none: the card stays | kept and renewed | commit the ask; wait (§ `asked`) |
| `blocked` | none: the card stays | released | commit; one line to the user. `waiting` keeps the card from being picked again |

A route names a direction only. Which lane that is comes from the lanes' roles and the board's order, never from a title.

## `asked`

1. `watch` keeps the worker's agent id with the card, and the lease.
2. The answer arrives as an owner comment on the card (`events.md`). `watch` folds a ruling as for any owner comment (`responding.md`), then sends the answer to the same agent.
3. Agent unreachable (the watch restarted, or the agent is gone) → a new hand-off of the same card: the card is the whole context (cold-restart rule).
4. The watch ends first → the lease lapses; `waiting` alone keeps the card from being picked. The next watch finds the answer at arming and hands the card off again.

## A report `watch` cannot use

No `OUTCOME` line, a word not in the table, a word not allowed in the lane, a required record or ask missing from the card, or the worker died → `watch` treats it as `blocked`: it posts the record itself (what was handed off, what came back) and the ask, releases the lease, and moves nothing. Never a guessed route.
