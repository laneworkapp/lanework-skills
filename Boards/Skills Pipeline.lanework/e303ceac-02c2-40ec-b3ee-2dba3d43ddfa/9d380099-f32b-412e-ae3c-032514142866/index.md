---
schema: 1
kind: card
title: "A guide with no readable number, or unreadable guide files, reads as current"
order: 177152
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "migrate", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T10:02:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:19:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A board whose guide file exists but gives no version number, or cannot be read, stops reading as the current guide; only a board with no guide file at all keeps that reading.

## What is wrong

`key_only_asks`, `waiting_lists_ok` and `ask_handle` in `skills/lanework/scripts/lib.sh` all treat an empty `guide_version` as "read as current". The comment on `key_only_asks` gives the reason: a board no app has opened has no guide, and its first open installs today's. That reasoning covers a missing guide file only. `guide_version` returns the same empty result for a guide file whose first line carries no `lanework-agent-guide vN` number, and for a guide file that cannot be read (`[ -r ]` fails), so those boards get today's form too, on a build that may not draw it. `cite_enabled` and `relations_enabled` already treat every empty reading as old, so the gates disagree with each other.

Checked on main as it is now, on a throwaway board (`mktemp -d`, a lane, a card, `CLAUDE.md` holding `no version here`):

- `key_only_asks` returns true, `waiting_lists_ok` returns true, `ask_handle` prints `anyone`.
- With a valid `v100` stamp in both `CLAUDE.md` and `AGENTS.md` and both files at mode 000: the same three results.
- `post-ask.sh` with two `--for` handles on the numberless board writes `waiting: {for: [kim, lee], ...}` and the ask key, exit 0; `migrate-asks.py` lets the board through its guide gate.

The readers share the same function, so they read the board the writers did (`lint-waiting-clears.sh`, `arm-pass.sh`, `settle-question.sh` all call `key_only_asks`). One exception: `settle-question.sh` stages copies of the two guide files for its lint with `cp ... || true`, so an unreadable guide copies nothing and the staged lint reads "no guide", which is current, while `newest_ask` on the real board reads unknown.

## Proposal

Separate the three cases in `lib.sh`, in one place:

- No guide file (neither `CLAUDE.md` nor `AGENTS.md` exists): reads as current, as before.
- A guide file that exists but gives no number, or cannot be read: reads as older. The writers keep the form every build draws (no `ask` key, handle-led old form, one `--for` handle, no waiting list) and the readers count both forms as questions. This is the same side `cite_enabled` and `relations_enabled` already take.
- A guide with a number: unchanged.

Older form, not a refusal. A damaged or unreadable guide is rarely the owner's doing and a refusal would block every ask on that board until it is fixed; the old form is read by every app build and loses nothing. `post-comment.sh --ask` and `migrate-asks.py` already refuse below the gate, and they refuse here too, with a message that names the cause.

Shape of the change: a helper `guide_absent <board>` (true when neither guide file exists) and one gate helper, `guide_gate <board> <min>`, true when the number is at least `<min>` or the guide is absent. `key_only_asks`, `waiting_lists_ok` and `ask_handle`'s 117 test call it, so the rule lives once. `ask_handle` below the gate falls back to `owner_handle`, which already returns empty when it reads no handle; its callers (`file-question.sh`, `lint-ask.sh`) already default or skip on empty. A small helper prints the guide as the refusals should name it ("guide line is 100" or "guide has no readable version number") so `post-comment.sh` and `post-ask.sh` do not print an empty number.

`settle-question.sh` stages an empty file for a guide file that exists and cannot be copied, so the staged lint reads the board as `newest_ask` does.

## Files

- `skills/lanework/scripts/lib.sh`: add `guide_absent` and `guide_gate`; `key_only_asks`, `waiting_lists_ok` and `ask_handle` use it; the comments on `key_only_asks`, `waiting_lists_ok` and `ask_handle` say "no guide file" where they now say "no readable stamp"; add the helper that words the guide for a refusal.
- `skills/work/scripts/post-comment.sh`: the `--ask` refusal prints the worded guide, and the header's "no readable stamp passes" becomes "no guide file passes".
- `skills/work/scripts/post-ask.sh`: the several-`--for` refusal prints the worded guide (the wording fix itself is [post-ask refusal misplaces the fault](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7), folded here).
- `skills/discovery/scripts/settle-question.sh`: the guide staging for the lint keeps an unreadable guide file as an empty file.
- `skills/work/references/writing.md`: the "Older boards" paragraph says a board with no guide file reads as current and a guide with no readable number reads as older.
- `skills/migrate/references/rules.md` and the `migrate-asks.py` docstring: "No readable stamp passes" becomes "no guide file passes"; the number wording of the refusal is [migrate-asks refuses with a guide line of ?](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12)'s.
- `tests/smoke.sh`: the gate cases listed under Verification.

## Verification

Smoke sections `sec_lint_ask` (the `key_only_asks` and `ask_handle` cases), `sec_post_comment` (the gate loops over `129 130 none` and the several-`--for` loop) and the settle-question cases in the discovery section. Each case fails before the change and passes after:

- `key_only_asks`, `waiting_lists_ok`, `ask_handle` on four throwaway boards: no guide file (true, true, `anyone`), a guide whose first line is `no version here` (false, false, the guide's handle), both guide files at mode 000 with a valid stamp (false, false, empty), and a guide with a stamp only in `AGENTS.md` behind an unstamped `CLAUDE.md` (the `AGENTS.md` number wins, unchanged). The mode-000 case skips itself when run as root.
- `post-comment.sh --ask` on the numberless board: exit 1, nothing written, one line that says the guide has no readable version number, not an empty number.
- `post-ask.sh` on the numberless board, one `--for`: old form, no key. Two `--for`: refused with the same wording.
- `settle-question.sh` on the unreadable board: the staged lint and `newest_ask` agree (the record lands in reply to the key-less `@` ask, not skipped).
- The existing `none` cases (found boards with no guide) still write the key.

## Done when

- A board with no guide file reads as current in all three gate functions, as before.
- A board with a guide file that has no readable number, or that cannot be read, reads as older in all three, and `post-ask.sh`, `post-comment.sh --ask` and `file-question.sh` write or refuse as they do for a v100 board.
- No refusal prints an empty guide number.
- `writing.md`, the `post-comment.sh` header and the migrate rules say the same thing as the code.

## Risks

- A hand-made board with a guide file whose stamp the app would read but the script cannot (an odd first line) now gets the older form; that is the cautious side.
- `ask_handle` can come back empty for an unreadable guide; callers already default (`file-question.sh` to `human`), and `lint-ask.sh` compares the result to `anyone`, so empty matches nothing.
- A guide whose first line is the stamp but with a leading blank line or other text before it reads as numberless; that is the same reading as today's `head -1`, now with a consequence.
- [migrate-asks refuses with a guide line of ?](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12) edits the same guide gate in `migrate-asks.py`; land this card first (its numberless message is only reachable after this change).

## Recommendation

Build: a three-way reading in one helper, with the older form chosen on the same side the sibling gates already take; [post-ask refusal misplaces the fault](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7) folds into it.

## Source

A note from the review of [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63).
