---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:06:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:06:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Plan: tie order by folder name, built in the dbe6b312 rewrite (plan record there)**

- **Sort key**: missing or non-numeric `order` last, then numeric `order`, then folder name, for lanes and cards alike.
- **Tests first**: two tied cards whose title order is the reverse of their folder order, checked against `arm-pass.sh`'s order; two tied lanes. FAIL-BEFORE recorded against the unchanged script.
