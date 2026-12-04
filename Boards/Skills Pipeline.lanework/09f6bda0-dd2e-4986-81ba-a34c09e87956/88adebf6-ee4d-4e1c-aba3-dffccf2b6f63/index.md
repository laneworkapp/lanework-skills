---
schema: 1
kind: card
title: "A question on a board the app has not opened gets no buttons"
order: 8192
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T00:09:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:56Z
---
This card makes a question asked on a board no app has opened yet carry the `ask` key, so it gets buttons on first open instead of reading as an ordinary comment.

## What is wrong

`found-board.sh` writes no guide; the app installs it on first open. With no guide stamp, `key_only_asks` in `skills/lanework/scripts/lib.sh` is false, so `post-ask.sh` and `file-question.sh` write the old body form (`@anyone` on line 1, `Options:` and `- Label: text` lines) and no `ask` key. The current app reads only the key, so the comment shows no question line, no buttons and is missing from the question list. Only the card's `waiting` mark shows. `ask_handle` has the same blind spot: with no stamp it falls back to the guide's handle, finds none, and `file-question.sh` writes `for: human`.

Repro: found a board with `found-board.sh`, file a card, then `post-ask.sh <board> <card> --body q.md --model m --for anyone --option "A: Keep" --option "B: Move"`. Exit 0; the comment body opens `@anyone Should we keep the lane?`, carries `Options:` lines, and the frontmatter has no `ask`.

## Proposal

A board with no readable guide stamp is read as current: the first app to open it installs today's guide, and the owner ruled out compatibility modes for older builds. So:

- `key_only_asks`: no readable stamp means true (the key is written, and readers count a comment as a question by its key alone).
- `ask_handle`: no readable stamp means `anyone`, so `file-question.sh` writes `for: anyone` in the key and in `waiting`.

Refusing instead was rejected: the discovery and plan flows file questions right after founding, and a refusal stops a headless session for a fault it cannot fix. `cite_enabled` and `relations_enabled` keep their current no-stamp reading; they are not about questions (see Risks).

## Files

- `skills/lanework/scripts/lib.sh`: `key_only_asks` and `ask_handle` test `[ -z "$v" ] ||` before the version compare; their comments say no stamp reads as current.
- `skills/work/references/writing.md` § The ask, "Older boards": the key is also written on a board with no guide yet.
- `skills/discovery/references/board.md`: no change needed (opening once before filing stays good advice); checked.
- `tests/smoke.sh`: the gate case (`key_only_asks` with no guide now true), the `ask_handle` case (no guide now `anyone`, exit 0), and the lint-ask "below the gate" loop (drop its no-stamp board) change; two new cases below.

## Verification

- New smoke case: a `found-board.sh` board with no guide, `post-ask.sh` with two options: the comment carries `ask:` with `for: anyone` and Recap last, the body has no `@anyone` and no `Options:` line, and `ask-key.py check` passes.
- New smoke case: `found-discovery-board.sh` then `file-question.sh` on that board: the ask comment carries the key, `waiting.for` and `ask.for` are `anyone`.
- `tests/smoke.sh` passes whole.
- Scratch run, done while shaping on a patched copy of the skills: post-ask wrote the key and Recap; file-question wrote `for: anyone` in both places; the app's validator reported 0 failures over the board.

## Done when

- On a board with no guide, `post-ask.sh` and `file-question.sh` write the `ask` key with `for: anyone` and no handle or option lines in the body.
- The two smoke cases above pass, and the changed gate and `ask_handle` cases assert the new no-stamp reading.

## Risks

- A board whose guide is missing for another reason (a clone that ignores `CLAUDE.md` and `AGENTS.md`) is now read as current. Its old-form asks stop counting as questions for `lint-waiting-clears.sh`, `arm-pass.sh` and `settle-question.sh`. Guides are committed by the founding flow, so this should not occur on a real board.
- `cite_enabled` and `relations_enabled` still treat no stamp as old, so a question filed before first open is titled `Q1: ...` with no `cite-as`. Same root, different feature: worth its own Ideas card if wanted.

## Recommendation

Merge into [f10fb7cd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397): both change how the writers read the guide's version gates in `lib.sh`, and that card's new refusals must use this card's no-stamp reading. If kept apart, build this one first.
