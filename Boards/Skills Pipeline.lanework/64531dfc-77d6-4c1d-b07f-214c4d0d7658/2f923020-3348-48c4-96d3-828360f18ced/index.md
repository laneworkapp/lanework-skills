---
schema: 1
kind: card
title: "One frontmatter reader for every script: read the shape the app writes, refuse the rest"
order: 10240
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "Urgent"
    rank: 0
    color: "#C8283C"
    icon: {glyph: "exclamationmark.2"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T15:35:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:35:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Every script reads frontmatter through one shared reader, and a file that is not in the shape the app and the guide write is refused: exit 1, nothing written, the file and line named.

## What is wrong

- The scripts read YAML by hand. `lib.sh` and `heal-board.py` each carry a reader, and at least nine scripts carry key patterns of their own.
- Each fix teaches one script one more shape. Its review then finds the next shape, or the same shape in a sibling script. The space of valid YAML does not run out, so neither do the cards.
- The bar so far has been "every spelling the validator passes, read as the app reads it". That bar is a YAML parser, written many times.

## Proposal

- **One reader** in `lanework/scripts/`, used by every script, bash and Python. No script keeps a key pattern of its own.
- **One accepted shape**: what the app writes and what the in-board guide tells an agent to write. Named once, in one file, with a fixture per form.
- **Anything else is refused**, before any write, with one message shape across scripts. Input that is not UTF-8 is refused the same way.
- **Read-only scripts** (`read-board.sh`, the lints, the watch) report the file as unread and carry on. They never guess.
- **Smoke**: one section feeds the reader the accepted forms and a set of refused ones. A script's own cases stop probing shapes.

~~**Open call**: keep reading every shape the app reads, or refuse what the app and the guide do not write.~~ **ruled 2026-12-06: refuse.**

## For the shaper to settle

- The exact accepted shape, taken from the guide and the app-written fixtures in `tests/fixtures/app-writes/`.
- Whether the merge driver and the healer port go through the same reader or keep theirs behind the same refusal. The healer is a hand port of the board's own and must still match it.
- What a refusal tells the person to do: open the board in the app, which rewrites the file.
- The order of landing, and which cards below close as moot, fold in here, or stand.

## Cards this absorbs

Held until this card is ruled on. Shaping confirms each one.

Shapes the scripts misread or lose:

- [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711), [ed1f335f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24): Active, in flight
- [19c5ea7e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963), [3439b409](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1), [e38bfe6a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99), [6d29b65f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d29b65f-a7f4-46d8-bbf0-d882d952dfa0): Proposed and Shaping
- [3249bd63](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534), [365d72e3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3), [4f232d8b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81), [545d1da8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4), [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), [7659d3f3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba), [77e02bc4](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231), [8c1f9bd3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c1f9bd3-4523-490c-9d3e-a28fff42c965), [952c9e79](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650), [aef56b99](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925), [db6a9f7a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566), [e9de9c63](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90), [f5a75f7f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc): Approved

Input that is not UTF-8:

- [3a9315c5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89), [686550c2](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8), [8574ddb0](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0), [8a2599ae](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8a2599ae-c2b2-4be3-a736-f624d4bb7a84), [8bec7514](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723), [d0c79d2a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0), [fc347644](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0): Approved

## Done when

- No script under `skills/` matches a frontmatter key outside the shared reader.
- Each absorbed card is closed as moot, folded in, or left standing with a reason.
- A file in an unaccepted shape is refused by every writing script, byte-identical after.
