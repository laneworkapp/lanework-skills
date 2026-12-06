---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:45:52Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:45:52Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: cases first in `sec_merge`, shown red on `8197922a`, then the reader and the two doc lines.**

- **Cases**: one python block at the end of `sec_merge`, expected values written as literals, merged output read back with PyYAML so the reader under test does not judge itself; the validator run on the merged card.
- **Reader**: a comment pass copied from `uncomment` plus the no-blank rule, run by `parse_value`; `Flow.mapping` refusal; the two `block` changes; empty items left out of merged `labels`, `reactions`, `config`.
- **Beside the cases**: every top-level key of every Markdown file in the repo read by old and new `parse_value`, and shapes of my own looking for a `#` in a key or item.
