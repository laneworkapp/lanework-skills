---
schema: 1
kind: card
title: "migrate-asks refuses with a guide line of ? and the wrong remedy when lib.sh cannot be read"
order: 183296
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:01:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`migrate-asks.py` says what is wrong when it cannot check the guide: an unreadable `lib.sh` is reported as a missing library, and only a board really below the gate is sent to the app.

## What is wrong

`below_gate()` in `skills/migrate/scripts/migrate-asks.py` asks `lanework/scripts/lib.sh` for the board's guide line by running `bash -c '. "$1" || exit 3; if key_only_asks ...; printf "%s %s" "$(guide_version ...)" "$ASK_KEY_ONLY_GUIDE"; exit 1'`. It returns `("?", "?")` in three cases that all print the same refusal: the shell cannot start (`OSError`), `lib.sh` cannot be sourced (exit 3), and any output that is not two words. The caller then prints "this board's guide line is ?, below ?, the first with the `ask` key (older builds draw no buttons for it): open the board once in the current Lanework app, which rewrites the guide". The captured error is dropped, and `skills/migrate/SKILL.md` steps 1 and 4 send the person to the app.

Reproduced on main with a lone copy of the script in an empty `mktemp -d` folder (no sibling `lanework/` folder), run on a throwaway board: exit 1 with that line and nothing written; with `--dry-run` the same line ends "applying would refuse", the plan prints, exit 0. A side-by-side or symlinked install cannot reach it.

A third route to the same text opens with [A guide with no readable number](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866): once a guide with no number reads as older, `guide_version` prints nothing, the output is `" 130"` (one word), and the refusal says "guide line is ?" again. On main today that board passes the gate, so it is not yet reachable.

Overlap with the branch for [migrate turns some working questions into malformed ones](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c) (not on main yet): it edits `migrate-asks.py` for label conversion, adds an `import`, a loader for `work/scripts/ask-key.py` and an early refusal in `main()` ("cannot load work/scripts/ask-key.py (skills are installed side by side)"). It leaves `below_gate`, `LIB` and the guide refusal alone, so the fault is not shared; the file is. One effect: a lone copy of the script then stops at the ask-key refusal first, so the repro below needs a folder that has `work/scripts/ask-key.py` beside it but no `lanework/` folder (or a `lib.sh` that will not source). The branch's wording is the model for the new refusal.

## Proposal

Tell the three faults apart and say each one's own remedy:

- `lib.sh` cannot be read or sourced (exit 3, or the shell cannot start): "cannot read lanework/scripts/lib.sh (skills are installed side by side): <path>", the same shape as the branch's ask-key refusal; no mention of the app. Exit as for any refusal (1; `--dry-run` keeps its plan, exit 0, with the note "applying would refuse").
- The guide has no readable version number (exit 1, empty number): "this board's guide has no readable version number: open the board once in the current Lanework app, which rewrites the guide".
- The board is below the gate: the existing message with both numbers and the app remedy, unchanged.

`below_gate` returns a tag plus the numbers instead of `("?", "?")`, and the caller picks the message. The `--dry-run` rule is unchanged. `SKILL.md` step 4 and `references/rules.md` get one line for the lib.sh case.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `below_gate()` returns which fault it is; the refusal in `main()` words each; the docstring's Refusals paragraph names the lib.sh case.
- `skills/migrate/SKILL.md`: steps 1 and 4 say a refusal naming `lib.sh` means a broken install (fix the install), not the app.
- `skills/migrate/references/rules.md`: the guide-gate bullet gains the lib.sh refusal.
- `tests/smoke.sh`: `sec_migrate`, beside the guide-gate cases (`129`/`130`).

## Verification

Fail before, pass after, in `sec_migrate` on throwaway boards:

- A folder with `migrate/scripts/migrate-asks.py` and `work/scripts/ask-key.py` copied in and no `lanework/`, run on a board: exit 1, nothing written (digest unchanged), stderr names `lib.sh` and not `guide line` or `app`. Under `--dry-run`: exit 0, the plan on stdout, a note naming `lib.sh`.
- A board with a guide whose first line has no number (needs [A guide with no readable number](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866) first; before it the case passes the gate): exit 1, stderr says no readable version number, no `?`.
- The existing v129 and v130 cases pass unchanged.

## Done when

- A script that cannot read `lib.sh` says so and does not tell the person to open the app.
- A guide with no readable number gets its own message, with no `?`.
- A board below the gate still gets the existing message and remedy.

## Risks

- `--dry-run` exits 0 on the lib.sh fault today; keep that, so a wrapper that runs every board's dry run (the `find ... -exec` line in `SKILL.md`) is not broken by a bad install, and document it in the rules line.
- The second case depends on [A guide with no readable number](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866) landing first; the smoke case should land with it or after it.
- The label-conversion branch edits the same file; only its docstring and `main()` hunks sit near `below_gate`'s caller, so a textual merge at most. Build against whichever of the two is on main by then; the smoke folder above works for both.

## Recommendation

Build: the lone-copy fault is real and independent of the other cards; land it after [A guide with no readable number](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866) so the third message is testable.

## Source

A note from the review of [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397).
