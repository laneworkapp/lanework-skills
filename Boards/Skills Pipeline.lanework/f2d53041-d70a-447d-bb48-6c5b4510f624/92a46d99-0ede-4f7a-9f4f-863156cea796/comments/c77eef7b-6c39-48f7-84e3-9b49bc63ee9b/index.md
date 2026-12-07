---
schema: 1
kind: comment
created:  {at: 2026-12-07T11:56:18Z, by: {name: counsel, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:56:18Z, by: {name: counsel, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**CHECK: change**

- **Change**: Files, the `skills/lanework/references/` row. It names no file, and no reference file states the gate's rules: they live in `RULES` in `frontmatter.py` (printed by `frontmatter.py rules`) and nowhere under `skills/lanework/references/`, on `main` or any local branch. Name the file that gains `raw-control` (likely `docs/scripts/lanework.md`, if it is to list it), or drop the row.
- **Change**: Done when, the third line. "No accepted file raises out of the reader" cannot be checked without saying over which files. Bound it to what Verification runs: every `.md` under `tests/fixtures` plus the new `raw-control` fixture, read with no traceback.
