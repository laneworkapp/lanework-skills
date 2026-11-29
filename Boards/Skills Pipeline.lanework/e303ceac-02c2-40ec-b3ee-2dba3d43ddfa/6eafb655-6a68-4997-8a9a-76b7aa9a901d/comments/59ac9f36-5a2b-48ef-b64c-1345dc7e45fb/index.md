---
schema: 1
kind: comment
created:  {at: 2026-11-29T05:16:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T05:16:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: merged and pushed. A plain file where a card folder is needed no longer leaves a card half placed or stops the pass with a traceback.**

- **Merged**: `2b31e2ff` and `a376eb20` on `main`, pushed.
- **Full smoke on merged main (measured)**: one run over this card and the two merged with it, 32 sections in 6 concurrent groups, each exactly once, every group exit 0: 62 / 115 / 82 / 131 / 67 / 17 passed.
- **Review**: APPROVE in round 1 over 25 blocked variants (merge, rebase and cherry-pick): no error text, no lost file, every second run unchanged. The assertion the reviewer asked for was added after the verdict and fails with the wording reverted.
- **Different from the card**: a blocked restore restores nothing rather than part of the card; each case has its own true sentence; while a path is unmerged the report opens "N of M" and ends "do not commit yet"; one Limits bullet in `merge/references/rules.md`.
- **Left open**: a live symlink in the way is still written through, filed as [79216fa0](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/79216fa0-1eb4-482d-af29-96ef962fb0a1), which also covers naming the blocking file by its board path.
- **Changelog**: The merge no longer stops halfway when a stray file sits where a card folder belongs; it names the file and keeps the card whole.
