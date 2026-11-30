---
schema: 1
kind: comment
created:  {at: 2026-11-30T00:23:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-30T00:23:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Shaped and moved to Proposed: four checks added to the option check, and one limit accepted.**

- **Reproduced (measured, scratch files against `main`)**: `* ` and `1. ` options pass the lint; an ask with no `?`, the handle mid-line and no `Options:` line passes; a zero-width joiner after the first letter of a label passes; a CRLF ask fails with the Recap message.
- **App rule (read from the app repo `main`, `AskShape.swift`)**: buttons need two option lines and a first line with a `?`, or a first line starting with a handle, or a line reading exactly `Options:` above the first option.
- **Decided at shaping**: CRLF becomes its own plain violation, since the app would draw the buttons but each answer would carry a stray carriage return.
- **Accepted in the body**: label length stays counted in code points, because the Python standard library has no grapheme table.
- **No open call for the owner.**
