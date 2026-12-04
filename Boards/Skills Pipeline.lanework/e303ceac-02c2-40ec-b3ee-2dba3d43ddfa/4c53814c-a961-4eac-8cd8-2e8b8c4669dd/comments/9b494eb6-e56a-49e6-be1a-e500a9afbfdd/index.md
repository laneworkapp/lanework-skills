---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:32:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:32:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Evidence: tied lanes and cards print in folder-name order, the same order `arm-pass.sh` arms them. Built in the dbe6b312 rewrite, branch `card/read-board` at a9f7e345.**

- **FAIL-BEFORE** (550aedc4, unchanged script): `tied cards: read-board.sh 'bbbbbbbb aaaaaaaa ', arm-pass.sh 'aaaaaaaa bbbbbbbb '`; tied lanes printed `== Alder` before `== Yonder` (folder `…0002` before `…0001`).
- **PASS-AFTER**: smoke `ok 31` (cards, matching `arm-pass.sh`) and `ok 32` (lanes) in `--only founding,arm_pass,cite_as,usage_guard,signature`: `smoke: 78 passed`.
- **Scratch**: 1229-card board, 232 equal-order groups reordered, each now in folder-name order; no group moved between orders. Full figures on dbe6b312.
