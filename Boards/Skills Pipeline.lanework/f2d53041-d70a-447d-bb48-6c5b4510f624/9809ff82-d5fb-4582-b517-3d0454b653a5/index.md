---
schema: 1
kind: card
title: "Every ask leads with a handle again: revert the handle-free default"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:24:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
waiting: {for: anyone, since: 2026-12-02T01:46:47Z, comment: f552b1c3-cb65-433e-98a9-201cc70fd829}
modified: {at: 2026-12-02T01:46:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Owner ruling, 2026-12-02: a handle is a required part of every question. `@anyone` for most, a named person when the matter is theirs. A question with no handle is no longer a valid ask. This reverts the default that [Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380) put on `main`. Nothing of it was released.

## What changes

- **Writing rules and template.** Two cases again, on every board: `@anyone` leads line 1, or a named person leads it. The "options → no handle" case goes.
- **Posting.** `post-ask.sh` refuses a body whose line 1 has no handle, on every board, as it did before.
- **Lint.** On a board whose guide draws answer buttons without a handle, `lint-ask.sh` still reads a handle-free question with options as an ask, and now fails it: "an ask leads with a handle". Elsewhere unchanged.
- **Sweep checks stay.** The app still draws buttons on a handle-free question, whoever wrote it. The checks from [Checks for an ask with no waiting mark miss asks that have no leading handle](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/27b2d55a-1c52-4b14-9a34-2cddee305971) keep reporting one that has no `waiting` mark, so a hand-written one is still caught.

So it is a revert of the rule, not of every line: the reading of the shape stays as a safety net, and its meaning flips from "allowed" to "fault".

## Files under `skills/`

- `work/references/writing.md` (§ The ask: address by case, the options bullet, the posting paragraph)
- `work/templates/ask.md` (the cases list and the template line 1)
- `work/scripts/post-ask.sh` (drop the handle-free exception and its header text)
- `work/scripts/lint-ask.sh` (a handle-free ask on a gated board is a violation; `--shape` unchanged)
- `work/references/sweep.md` (the "Ask, no mark" row: a handle-free one is also a fault to repair)
- `lanework/scripts/lib.sh` (comment on `handle_free_enabled` only: it now gates detection, not permission)

Also `README.md` sizes, `tests/smoke.sh`, and the `CHANGELOG.md` entry for the unreleased rule.

## Verified by

`tests/smoke.sh`, on scratch boards:

- at the gating guide version, `post-ask.sh --for anyone` with a handle-free options body exits non-zero and writes nothing
- at that version, `lint-ask.sh` on the same body fails with the handle message; with `@anyone` leading it passes
- below the gate, `lint-ask.sh` and `post-ask.sh` output is byte for byte what the last release gives
- the sweep cases from the linked checks card still pass unchanged

## Done when

- No file under `skills/` tells an agent that an ask may omit its handle.
- `post-ask.sh` cannot post a handle-free ask on any board.
- The lint fails a handle-free question with options on a gated board, and names the missing handle.
- `CHANGELOG.md` no longer says asks can drop the handle; it says instead that checks catch a question posted without one.
- Smoke has a case for each of the above.

## Risks

- **A record read as a faulty ask.** A record that opens with a question above two option-shaped lines fails the lint on a gated board. It already did; only the message changes. The "read as an ask" line stays so the author sees why.
- **Guide text.** The board guide at its current version tells agents the handle is optional. The guide wins over skills, so until the app rewords it an agent reading only the guide may still drop the handle. That wording is the app side to change; the lint and sweep catch the result meanwhile.

## Recommendation

Build as written, then cut 0.13.0 with the reworded changelog line.
