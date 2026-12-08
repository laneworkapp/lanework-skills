---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**A restamp by the merge now changes only the stamp lines and keeps the file's line ends, main at dd14bb2e.**

- `restamp()` on a CRLF file: only the `modified` line differs or is added, ending `\r\n`.
- A file ending at `---` gains no line end; a lone CR in the body is kept; a block `modified` becomes one line.
- Mixed CRLF and LF, non-UTF-8 body, column-0 comment, blank line, byte-order mark: now refused (`mixed-line-ends`, `not-utf8`, ...), so the card's restamp of the first two no longer happens, by design.
- A trash arrival through the `resolve` pass was not run.
