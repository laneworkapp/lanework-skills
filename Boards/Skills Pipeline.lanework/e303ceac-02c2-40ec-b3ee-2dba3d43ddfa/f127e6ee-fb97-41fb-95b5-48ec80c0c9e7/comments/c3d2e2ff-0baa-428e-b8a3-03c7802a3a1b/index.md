---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:25:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:25:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: bound each retired-key count by the sum of the two sides' counts, and name a side that cannot be read.**

- **Test first**: six more sub-cases in the `retired` mode (each adds, both replace, removal against edit, over-count control, hand-moved card, failed read), run on the unchanged script before the fix.
- **Fix**: the bound in `cmd_resolve`; `side_deprecated` stays silent only when the side's commit has no such board, else prints one stderr line and still counts as empty.
- **Failed read**: covered both ways, `git archive` failing and output that will not unpack.
- **Mutations to prove**: sides compared as a set, the lane kept in the key, the three-way count.
- **Docs**: docstring, `rules.md`, `docs/scripts/merge.md`, README sizes, the smoke `ok` line.
- **Not**: no base tree in the rule, no entry-by-entry match, no exit-code or report change.
