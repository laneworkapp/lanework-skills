---
schema: 1
kind: card
title: "Answer an Add Context click on a record, and never count it as covering an open ask"
order: 27648
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:59:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:49:19Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "fba9a872-a619-4f77-a44c-f3e1fbfb38ac"}
  until: 2026-12-06T02:19:17Z
---
The app is gaining an **Add Context** action on an agent record. A click posts one human comment, `in-reply-to` the record, with the fixed body `Context: Add the context this record leaves out`. This card gives the skills a rule for answering it, and stops their scripts from reading it as an answer to an open ask.

## What is wrong

- **No rule for the click.** Nothing in the skills names this comment. A watching session sees a human comment starting `Context:` and reads it as an ordinary owner comment, or as an option pick with the label `Context`.
- **The click hides an open ask.** The app clears `waiting` on any human comment. Three readers then treat any later owner comment as covering the card's newest ask:
  - `watch/scripts/arm-pass.sh`: the `unmarked` line is not printed (`own_ats` holds every owner comment).
  - `work/scripts/lint-waiting-clears.sh`: the card is not listed (`NO-QUOTE`).
  - `discovery/scripts/settle-question.sh`: the click counts as an owner answer to the ask. A `Recap:` click is already excepted there, a context click is not.

  So an ask the owner has not answered loses its mark and no script reports it.

The app side is [Add a button on a record that asks an agent for more](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/86259630-d837-4d60-906c-eaac38d9bd2b), approved on the app board on 2026-12-05 and not yet built. Its body is the authority on what a click writes.

## Proposal

**A context click** is a comment that meets all of: `created.by` human or absent, body exactly `Context: Add the context this record leaves out` (surrounding whitespace and a byte-order mark ignored), `in-reply-to` a comment by an agent that carries no `ask` key. The same body anywhere else is an ordinary comment.

- **The rule** (`work/references/writing.md`, a new section beside § Recap): a context click is a request, never a ruling or a pick. Same pass:
  1. Record, `in-reply-to` the click: what the record it points at leaves out, taken from the body, the thread and the commits that the record only links. No options, and nothing the record already says.
  2. If the card's newest ask is still unanswered, set `waiting` on it again, as the sweep's "Ask, no mark" row already describes. The ask is not posted again.
  3. Change nothing else: no body edit, no lane exit.

  A second click gets a second record. Any watching session answers, whoever wrote the record.
- **One reader**: `lanework/scripts/lib.sh` gains the fixed body as a constant and one test for a context click. The three scripts above call it.
- **`arm-pass.sh`**: a context click still prints the `comment` line, so a session answers it. It no longer counts as an owner comment after the ask, so `unmarked` prints for the card once the app has cleared `waiting`.
- **`lint-waiting-clears.sh`**: a context click is not a later human comment. The card is listed as `NO-QUOTE`, which keeps it equal to the arming pass.
- **`settle-question.sh`**: a context click is no owner answer, as a `Recap:` click is none.
- **Other files**: `watch/references/responding.md` and `discovery/references/conduct.md` each gain a pointer to the new section, where they point to Recap today. `work/references/sweep.md`, the "Ask, no mark" row: "no later human comment" excepts a context click.

## Files

- `skills/lanework/scripts/lib.sh`: the constant and the test.
- `skills/watch/scripts/arm-pass.sh`, `skills/work/scripts/lint-waiting-clears.sh`, `skills/discovery/scripts/settle-question.sh`: as above, with their headers.
- `skills/work/references/writing.md`, `skills/work/references/sweep.md`, `skills/watch/references/responding.md`, `skills/discovery/references/conduct.md`.
- `docs/scripts/watch.md`, `docs/scripts/work.md`, `docs/scripts/discovery.md`; `README.md` § Sizes.
- `tests/smoke.sh`: the cases below. `tests/scope.sh` if a new fixture file is added.

## Verification

New smoke cases, each on a throwaway board. Each fails before the change, except the three marked unchanged.

- `arm_pass`: an ask, then a record, then a context click on the record, and no `waiting` → `comment` and `unmarked` both print for the card.
- `arm_pass`, unchanged: the same body `in-reply-to` the ask, or `in-reply-to` a human comment, or as a top-level comment → no `unmarked`, as today.
- `lint_waiting`: the first case's card is listed `NO-QUOTE`, and the arming pass and the lint still name the same cards.
- `discovery`: `settle-question.sh` with no `--record` on a question whose only later human comment is a context click → exit 1, nothing written.
- A context click written with a byte-order mark, with trailing blank lines, and with `by` absent is read as one. A body with one extra word is not.
- The sections `tests/scope.sh` names pass.

## Done when

- An open ask followed by a context click is reported by the arming pass and the lint, and cannot be settled without owner words.
- `writing.md` holds the rule once, and every other file links to it.
- The cases above pass.

## Risks

- **A watching session before this ships** reads a click as an ordinary comment or a pick. The app card sets the order: the skills release with this rule goes out before the app release with the action. The app build waits on another app card, so there is time.
- **The guide does not name the click yet.** The app adds its guide bullet with the action. Until then this rule describes a comment no released app writes, which is harmless. The guide stamp moves with the card that moves the skills to that guide, not here.
- **The fixed body is matched exactly.** If the app changes the wording before release, the constant in `lib.sh` changes with it. A mismatch fails safe in one direction only: the click is read as an ordinary owner comment, and the ask it follows goes unreported.
- **`lib.sh` is edited by cards in flight.** This lands as one commit and rebases on what is there.
- **An agent setting `waiting` itself** is already the sweep row's rule. Nothing new is allowed here.

## Recommendation

Build, and include it in the next skills release, ahead of the app's.

## Open calls

None. The app card is approved with this wording ("Add context", ruled there 2026-12-05).

## Provenance

Filed at the request of the Lanework App Watch session, 2026-12-05. The owner moved it to Shaping the same day.
