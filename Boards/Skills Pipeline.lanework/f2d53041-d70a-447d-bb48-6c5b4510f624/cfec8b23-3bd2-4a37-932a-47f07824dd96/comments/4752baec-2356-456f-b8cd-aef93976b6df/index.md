---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:59:13Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:59:13Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: confirmed for all four kinds; pass the other side's whole file as the loss text. Recommend Build, with the title card.**

- **Decided**: files are the script, `rules.md`, the docs page, README sizes and smoke.
- **Rejected**: a key-by-key merge, and body-only when the frontmatter is equal.
- **Accepted limitation**: a lane or board file added on both sides in the placement pass stays outside this card.
- **New fault, not filed**: there `cmd_resolve` keeps the loss line and drops the text, while the line says the copy is below. Read, not run.
- **Evidence**: `merge_doc` called directly: only the body survives, and the `ask` is gone. With the whole file in the fence, built merge comments passed the board validator, `lint-ask.sh` printed nothing, and a code fence stayed inside a longer outer fence. The driver was not run.
- **Open calls**: none.
