---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:18:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T15:18:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Shaped and moved to Proposed: the fix mirrors the app rule line for line, and the open point from filing is answered.**

- **App rule (read from the app repo `main`, `AskShape.swift`)**: an option is `- <label>: <text>` with a label of 24 characters or fewer, starting with an ASCII letter, no colon; buttons need two option lines; the list runs from below the first line to the first tail line.
- **Answered**: the app does not need a line reading `Options:`. So the lint checks the same span the app reads, not the lines under `Options:`.
- **Lint today (read)**: its pattern allows 21 characters of letters, digits, spaces and hyphens, and it checks only that the last match is the Recap line.
- **Accepted in the body**: one real option plus Recap passes, as the app draws both; a non-option list above the tail lines of an ask now fails.
- **No open call for the owner.**
