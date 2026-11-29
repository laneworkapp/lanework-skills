---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:18:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T15:18:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Shaped and moved to Proposed: a symlink in the way is treated like a plain file, and the report names the blocking path.**

- **Scope added at shaping**: two notes from the same review ride along, since they touch the same lines: the blocking file is named by its board-relative path, and the "Nothing was lost" sentence no longer prints when a stopped merge resolved nothing.
- **Guard against overreach**: only path components below the board folder count, so a board under a symlinked parent merges as before; a test covers it.
- **Not measured yet**: any of the fix. The symlink behaviour itself was measured by the reviewer.
- **No open call for the owner.**
