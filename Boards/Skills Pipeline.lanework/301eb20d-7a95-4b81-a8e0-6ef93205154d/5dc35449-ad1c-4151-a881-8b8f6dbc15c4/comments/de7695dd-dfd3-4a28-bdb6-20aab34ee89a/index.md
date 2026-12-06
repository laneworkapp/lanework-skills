---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:19:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:19:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: What is wrong, table row 4: the title reads `"Active"`, the same text as row 1, with a different result. The title that was run is `"\u0041ctive"`; the backslash is lost again. A tool call decodes the escape before the file is written: build the backslash in the script (`chr(92)` in Python, octal 134 in `printf`) and check the file's bytes after the write.
- **Change**: Verification, the matrix line: `escaped ("Active")` → `escaped ("\u0041ctive")`, same cause.
- **Change**: labels: the body edits four `plan` scripts and no `heal` script, and the card carries `heal` and not `plan`. Add `plan`; `heal` stays only if a docs line counts on this board.

The rest stands: the discovery scripts needing no edit, and inner blank runs collapsing as `fm_title` reads, both replace what the counsel record said.
