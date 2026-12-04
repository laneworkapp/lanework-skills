---
schema: 1
kind: card
title: "A guide with no readable number, or unreadable guide files, reads as current"
order: 13312
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:02:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:02:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
A guide that exists but has no readable version now reads as the current guide, wider than the intended "no guide file".

## What is wrong

`key_only_asks` and `waiting_lists_ok` in `skills/lanework/scripts/lib.sh` (lines 140 and 145) treat an empty `guide_version` as "read as current", so a board no app has opened gets today's form. The reading is meant for a board with no guide file. It also applies to a board whose guide exists but whose first line has no number, and to one whose two guide files are both unreadable.

Measured: a first line with a non-numeric version makes `key_only_asks` and `waiting_lists_ok` true and `ask_handle` give `anyone`, and `post-comment.sh --ask` writes the key, exit 0. With both guide files at mode 000 the result is the same. The first card's stated risk covered a missing guide; this is wider, and a board whose guide is damaged or unreadable gets the newest writes on a build that may not draw them.

## Proposal

Separate the cases in `guide_version` or its callers: no guide file reads as current (unchanged); a guide file that exists but gives no number, or cannot be read, reads as unknown, and the writers keep the older form or refuse with a message naming the guide file.

## Files

- `skills/lanework/scripts/lib.sh`: `guide_version` (line 111), `key_only_asks`, `waiting_lists_ok`.
- `skills/lanework/references/`: the line that states the no-stamp reading, if one does.
- `tests/smoke.sh`: gate cases for a non-numeric first line and for unreadable guide files, beside the existing `none` cases.

## Verification

Smoke on throwaway boards: no guide file, a non-numeric first line, and both guide files at mode 000. The first gets the current form; the others get the older form or the refusal.

## Done when

- A missing guide file reads as current, as before.
- A present but unreadable or numberless guide does not.

## Risks

- Which of the older form or a refusal fits is a design choice for the build. The readers (`arm-pass.sh`, the lint) must agree with whichever the writers pick.

## Source

A note from the review of [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63).
