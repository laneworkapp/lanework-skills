# Walks for the two blocking fixes, read from sweep.md as committed in the fix commit (REASONED, not run)

Before the fix (66fbb346 text): both walks below ended in a move to Proposed with no reshape or check.

## Walk A: ask answered, then the body edited by the owner, no comment

State: shaper S handed back with an open call, `CHECK: ready`, S posted the ask in Shaping, S died. Owner clicks an option at T1: the answer comment has `created.at` T1, the app clears `waiting`, `modified` has no `by`. Owner then edits the body at T2 > T1: `modified.at` T2, no `by`. The open-call line is still unfolded.

1. `waiting` set? No.
2. Back below the bar: owner comment answering no ask? No. `modified` later with no `by`? Yes. Exception needs the line unfolded (yes) and `modified.at` not later than the answer's `created.at` (T2 > T1: fails). So the exception does not hold: later owner write -> **Shaping to advance**. No fold, no move.
3. Control, no edit after the answer: `modified.at` equals the answer's `created.at` -> exception holds -> not counted; Not shown unmoved does not fire -> Else -> "answered and unfolded -> fold" -> nothing owed -> move.
4. Timing unreadable (the answering comment cannot be found, or has no `created.at`): fold, then report, no move.
5. Folded variant: the fold is by a session, later owner write has no `by`, nothing unfolded -> Shaping to advance (unchanged).

Cost: an app clear that lands in a later second than the click reads as a later write; the card is reshaped once instead of moved. Safe direction.

## Walk B: a card at the bar with no hand-back record

States: (a) an owner-written card edited to the bar in Shaping; (b) a card a session shaped itself, closing record under another stamp name; (c) a shaper that wrote the body and died before its record.

1. `waiting` set? No.
2. Back below the bar: counted from the newest hand-back (closing record of shaper.md § 5, any stamp name) or CHECK record. (b) has one by that definition, so it follows its own walk 1 to 6. (a) and (c) have none: nothing is "later", so no item fires.
3. Not shown unmoved: "no hand-back record on the thread" fires for (a) and (c) -> report; no reshape, check, fold or move. One next step, one owning file (sweep.md).
4. Before the fix: reading (a) every no-`by` stamp is later -> reshape; reading (b) Else -> ask or move with no check. Two next steps.

## Still a limit after the fix

The same session re-staking a bounced card to reshape and dying before its shaping START: its stake is "its renewals", so the card is moved past the bounce. The fix does not touch it (review Note 1; inside counsel's ruling). Two runs sharing a free `--session` label read as one session.
