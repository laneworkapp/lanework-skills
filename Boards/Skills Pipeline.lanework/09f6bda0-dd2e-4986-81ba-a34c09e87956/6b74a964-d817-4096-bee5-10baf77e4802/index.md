---
schema: 1
kind: card
title: "Watch: an ask settled off the board keeps printing as unmarked"
order: 1024
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-28T21:36:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T02:16:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T02:46:11Z
---
An ask that was settled off the board keeps printing as `unmarked` on every arming pass, and the remedy row tells the agent to put a fresh waiting mark on it, even when the card is rejected or the owner's own trial record has closed the ask. The fix has four parts. The arming pass stops printing `unmarked` in lanes nobody acts in, and it accepts the trial's ruling record as closing an ask. The remedy row says to read the card first, and to set no mark when the ask was settled off the board. Three small differences between the two scripts that hold the rule are fixed as well.

## What happens

Measured on a throwaway board founded with `found-board.sh` (lanes Ideas, Tasks, Shaping, Done and a collapsed Rejected). The board holds six cards in Tasks and the same six in Rejected. Each ask was posted with `post-ask.sh`, then settled by one agent record posted one second later:

| shape | record | `waiting` | `arm-pass.sh` | `lint-waiting-clears.sh` |
|---|---|---|---|---|
| S1a ruling relayed in the trial's shape | in reply, `**Owner ruled off the board.**`, a `>` quote, `**Given**:` | cleared, as the trial allows | `unmarked`, both lanes | `QUOTED`, both lanes |
| S1b ruling relayed as a plain record | not in reply | cleared | `unmarked`, both lanes | `NO-QUOTE`, both lanes |
| S2a ask withdrawn | in reply, "Withdrawn: ..." | cleared | `unmarked`, both lanes | `NO-QUOTE`, both lanes |
| S2b ask withdrawn | in reply | kept, as the guide says | nothing | nothing |
| S3a work resumed after the owner acted | not in reply | cleared | `unmarked`, both lanes | `NO-QUOTE`, both lanes |
| S3b work resumed after the owner acted | not in reply | kept | nothing | nothing |

The arming pass printed 8 `unmarked` lines and exited 0. The lint printed `QUOTED 2, NO-QUOTE 6` and exited 1. The four cards that kept their mark still carry `waiting`, so a rejected card goes on wearing the mark until the owner comments on it.

Two things follow:

- S1a is the record `work/references/writing.md` § The ask tells an agent to write when it clears `waiting` under the owner's trial. The lint counts it as a good clear (`QUOTED`). The arming pass lists it as `unmarked`, and its row says to set `waiting` again, which undoes a clear the owner allowed.
- The pass skips only a lane titled Done (`arm-pass.sh` line 89, `case "$lt" in [Dd]one) continue`). `lanework/references/board-kinds.md` already marks the lanes no one acts in as `none` (Done, Dead ends, Filed, Facts, Settled, Decisions, Parked, Blocked, Resolved, Out of scope). It names Rejected and Deferred only as common additions ("Rejected (collapsed, terminal, one line why)"), with no row.

The three real cards the reviewer found are on the app repo's main pipeline board. That board has 1157 cards, and the lint lists 142 of them as `NO-QUOTE`: 139 in Done and these 3. The board was read only, not copied or changed.

- Rejected: the ruling was relayed in chat by a record sent in reply to the ask, with no `>` quote and no `**Given**:` line, so the lint reads it as `NO-QUOTE`.
- Rejected: the ask was withdrawn by a record in reply ("Deferred by the owner ... The ask above is withdrawn and its flag cleared").
- Tasks: a "Resumed" record, not in reply, after the owner did what the ask requested and posted no comment. The card's last record closes it, but it still sits in Tasks.

The two scripts also differ on three rare shapes. Each was measured on a throwaway board with hand-written cards:

- A comment whose `by` has no `kind`, after the ask. The arming pass prints `unmarked`. The lint stays silent, because it reads that comment as a human answer. The lint's header and `watch/references/events.md` item 4 both say that only a missing `by` or `kind: human` is the owner, so the lint is the one that is wrong.
- An ask stamped `+01:00`. The arming pass prints `unmarked`. The lint stays silent, because its header reads an offset stamp as unreadable. The arming pass then compares that stamp as a string against `Z` stamps.
- A CRLF card that carries `waiting`. The lint prints `NO-QUOTE`, because its `has_waiting` does not strip `\r` from the opening `---`. The arming pass stays silent.

## Scope

| file | change |
|---|---|
| `skills/watch/scripts/arm-pass.sh` | Read the `none` rows of `board-kinds.md` the same way the `agent` rows are read, whenever the file is there, including when lane titles are passed. In those lanes, print no `unmarked` line. Done is still skipped whole, and every other line kind is unchanged. In `row()`, add a field that is 1 when the comment has a `>` line with text after it and a `**Given**:` line, both outside a code fence. This is the lint's `QUOTED` test, and `first` stays the last field. An agent comment sent `in-reply-to` the ask with that field set closes the ask. Read `at` only from a UTC stamp (`...Z`, fractions read to the second), as the lint does. Update the header's `unmarked` paragraph: it now matches the lint's `NO-QUOTE` line only. |
| `skills/work/scripts/lint-waiting-clears.sh` | A `by` with no `kind` becomes `other`, so it is neither an ask nor an answer, as the header already says. `has_waiting` strips `\r`. Update the header line that names the arming pass. No change to the output format. |
| `skills/lanework/references/board-kinds.md` | Add two rows to the Pipeline table: `Rejected` and `Deferred`, both `none`, each saying what starts it. Trim them from the Common additions bullet. |
| `skills/watch/references/arming.md` | Rewrite the `unmarked` row: read the card whole first. If a record settled the ask off the board (it relays a ruling, withdraws the ask, or resumes after the owner acted), write one report line and set no mark. Post nothing either. Otherwise set `waiting` on the ask by hand, as today. Say that the line skips lanes the actor table marks `none`. |
| `skills/work/references/sweep.md` | Make the same change to the "Ask, no mark" row: "you: read the card; still open → set `waiting` and report it; settled off the board → report it, no mark". |
| `tests/smoke.sh` | Add these cards to the arm_pass unmarked fixture: a trial record in reply (no `unmarked`; the lint prints `QUOTED`), a Rejected card with an open ask (no `unmarked`; the lint lists it), and the three shapes above. Change the equality case so the arming pass's `unmarked` cards equal the lint's `NO-QUOTE` cards, minus Done and minus `none` lanes. Add one case that the Pipeline table has `none` rows for Rejected and Deferred. |
| `README.md` | Update the Sizes rows for the changed reference files and the skill totals. |

Not touched: `post-ask.sh`, `post-comment.sh`, `lint-ask.sh`, `settle-question.sh`, `lanework/scripts/lib.sh` and `work/references/writing.md`. The last would change only if an agent were allowed to close its own ask. Also not touched: the CRLF title (`title_of` prints `-` for a CRLF card), which is a `lib.sh` `fm_value` matter of its own.

## Decided here, not asked

- **A lane ends a card's life when its row in `board-kinds.md` says `none`.** That table is the one place that says who acts in a lane, and `arm-pass.sh` already reads its `agent` rows. Rejected and Deferred get rows rather than a second list of titles in the script. Other ways were weighed and not taken. A `TERMINAL_LANES` constant in `lib.sh` would be a second list of titles to keep in step. The lane's `collapsed: true` is the owner's view state, and any lane can be collapsed. Parsing the lane body's wording would be fragile.
- **Only `unmarked` skips the `none` lanes.** An owner comment on a rejected card may be a request to reopen it, so `comment` still prints there.
- **The lint stays exhaustive.** It still lists every lane, Done included, because it is the trial's audit and the sweep's tool. The arming pass is the narrow, per-arming view.
- **The trial's ruling record closes an ask in the arming pass.** The owner's standing trial lets an agent clear `waiting` with exactly that record, and the lint already counts it as `QUOTED`. Listing it as `unmarked`, with a row that says to set the mark again, contradicts `writing.md`.
- **The remedy reads the card first and sets no mark on an ask that was settled off the board.** A mark on a settled ask asks the owner for a reply nobody needs. The guide's "set it again" applies only when the reply is still needed.
- **The three mismatches are fixed one line each, not by sharing one rule.** Moving the open-ask test into one `lib.sh` awk program would mean reshaping `row()` in the arming pass, which also feeds `comment` and `unstaked`. It would also add one awk run per card with comments, about 1157 on the large board. The smoke equality case, with the three shapes added, keeps the two scripts equal more cheaply. A shared rule is worth it only if the two drift again.
- **A `by` with no `kind` is not the owner.** That is what the guide, `events.md` and the lint's own header already say, so the lint changes and the arming pass does not.
- **A non-UTC stamp is unreadable in both scripts.** The guide requires `Z`, and the lint already reads it this way.

- **An agent does not close its own ask by withdrawing it, or by resuming after the owner acted without a comment.** The agent posts its record and leaves `waiting`; the owner's reply clears it. This is today's rule, and it follows the owner's ruling of 2026-11-25 that a question is answered by a reply comment, because a reaction cannot be audited. It costs the owner one reply per withdrawal: the app's main board has 2 such cases among 1157 cards. The other way was weighed and not taken: a record sent `in-reply-to` the ask, opening `**Ask withdrawn.**` with a `**Why**:` line, that both scripts accept and that lets the agent clear `waiting`. It would cost a new exception in `writing.md` § The ask, a third lint verdict kept out of the trial's count, and its smoke cases. The owner can overrule this at review.

## Risks

- An unmarked ask on a card in a `none` lane goes unreported by the arming pass. This includes Filed on a datapoint board and Blocked on a plan board, where a card can wait on the owner. The lint and the sweep's "Ask, no mark" row still list it.
- The trial test reads the whole comment body. Any agent reply to the ask that quotes with `>` and carries a `**Given**:` line closes the ask. The lint's `QUOTED` test reads it the same way, so the two scripts still agree.
- An agent could try to quiet an old settled ask by posting a trial-shaped record now. That record would count toward the trial's ten `QUOTED`, because the lint dates a clear by its newest record, without any fresh ruling given off the board. The reworded row says to post nothing.
- A card that is closed but left in a holding lane, like the Tasks card, keeps printing `unmarked` on every arming until the owner comments or moves it. This is an accepted limitation: the report line names it, and moving the card is the owner's job.
- The lint change for a `by` with no `kind` changes what `settle-question.sh` sees for such a comment. The schema stamps a kind, so this is rare. The smoke settle-question section covers the path.
- An owner comment stamped with an offset no longer counts as an answer in the arming pass. The lint already reads it that way.

## Verified by

- `tests/smoke.sh` passing with the new cases, plus a fail-before run of the new cases on the unchanged scripts.
- The throwaway repro of the twelve cards above, rerun. The arming pass should print `unmarked` only for Tasks S1b, S2a and S3a, and nothing for Rejected. The lint's output should be unchanged (`QUOTED 2, NO-QUOTE 6`).
- The three-shape board, rerun. Both scripts should name the same cards: the card whose `by` has no `kind`, and neither of the other two.
- Old and new `arm-pass.sh` on copies of real boards. The app's main pipeline copy should lose its two Rejected `unmarked` lines and keep everything else. Every other board copy should give identical stdout.
- `arm-pass.sh` timing on a generated 150-card board, unchanged within the run-to-run spread.

## Done when

- On a throwaway board, an open ask in a Rejected or Deferred lane prints no `unmarked` line, and the lint still lists it.
- An ask closed by the trial's ruling record prints no `unmarked` line, and the lint prints `QUOTED` for it.
- A plain relayed ruling, a withdrawal and a resume record with `waiting` cleared, in Tasks, each still print `unmarked`.
- On the three-shape fixture, the arming pass and the lint name the same cards.
- The `arming.md` and `sweep.md` rows say to read the card first, and to set no mark and post nothing when the ask was settled off the board.
- `board-kinds.md` has `none` rows for Rejected and Deferred.
- `tests/smoke.sh` passes. Every non-`unmarked` line from the arming pass is identical, old against new, on the real board copies.
