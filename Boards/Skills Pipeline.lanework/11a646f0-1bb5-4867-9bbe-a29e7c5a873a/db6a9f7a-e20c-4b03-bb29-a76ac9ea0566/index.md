---
schema: 1
kind: card
title: "The compaction guard misses four lossy shapes: a nested dash item, a tab in a block indent, a ? flow item, a stray line in a wrapped value"
order: 8192
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T11:50:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T11:50:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The compaction guard from card 2d46e2e9 (`hide_unread` in `lib.sh`, five tests) hides a key the reader would lose, but four lossy shapes are still rewritten. The fixer measured them and the adversarial reviewer confirmed them (verdict 920165e4 on that card). The card body does not name them, so a sixth test is a scope change and not a defect of that card.

- **Nested `- - x`**: written as `["- x", ...]`, a silent change of meaning, and the validator passes both before and after. The worst of the four.
- **A tab after spaces in a block indent**, at the first entry under a key (`tags:` then a line of spaces, a tab and `- "k: v"`): becomes a bogus mapping. The reader's `indent()` counts only spaces. For `labels` the validator still fails afterwards; for an unknown key it would pass.
- **A flow item starting with `?`** is rewritten.
- **A stray line inside a wrapped flow value** is joined into a key, and **a blank line inside a wrapped plain value** is rewritten.

**Fix**: a sixth test (or widened tests) hiding a key whose block has a tab in its indent, a nested dash item, a `?` flow item, or a stray or blank line in a wrapped value; red cases first; the same proof harness (population, re-layout, fuzz) shows no false hide.

Also: the `compact_fm` row of `docs/scripts/lanework.md` says the guard fires on "`: `", but the code also fires on `:` before a tab; word it "`:` before a blank or tab".

**Found by**: the 2d46e2e9 fixer and adversarial reviewer.
