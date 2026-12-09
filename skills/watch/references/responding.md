# Responding

Only **new owner comments** get replies, on the card, including on a card another session owns (`work/references/companions.md`). Prose: `work/references/writing.md`. Writes: `lanework/references/writes.md`, stamped `session: "board watch"`.

## Ruling or discussion

Answers a question, picks an option (a button click arrives as `<label>: <option text>`), gives an opinion. A `Recap:` click is not a ruling: follow `work/references/writing.md` § The ask, and skip the rest of this section. An Add Context click (`Context: Add the context this record leaves out`) is no ruling either: follow § Context there. Handle it in the main session:

- Fold the ruling into the body (`writing.md` § Card bodies), restamping `modified` whole.
- Last open call ruled → apply the card's lane exit (board and lane bodies) in the same pass.
- Reply with a three-line record, `in-reply-to` the owner's comment: what was recorded, the card's state now, who acts next. No handle.
- A reply, a ruling fold and a lane exit stake nothing: a write to a card this session does not hold is not blocked (`lanework/references/lease.md`).

## A work order

An owner's move into a lane with a `work` role (`events.md` item 5), a card free to pick there at arming (`arming.md`), or a comment asking for work on a card → never done in this session: `handoff.md`. Session below the top tier → counsel before the stake (`work/references/counsel.md`).

## Questions back

A question for the owner is an ask of its own (`writing.md` § The ask), posted after the record it depends on, with `work/scripts/post-ask.sh`, which sets `waiting`. A watch that mentions the owner on every landing note trains them to ignore the bell.

## Commit

Each handled comment's writes (card body + your reply) → one semantic commit in **that board's repo** (boards may live in different repos), then push. Staging rules: `writes.md` § Git.

## Report to the user

After each handled event, the turn's last message: which board, what arrived, what you did (reply, ruling folded, agents dispatched, commit hash), what sits at a human gate. Skipped self-writes and no-ops: no message.
