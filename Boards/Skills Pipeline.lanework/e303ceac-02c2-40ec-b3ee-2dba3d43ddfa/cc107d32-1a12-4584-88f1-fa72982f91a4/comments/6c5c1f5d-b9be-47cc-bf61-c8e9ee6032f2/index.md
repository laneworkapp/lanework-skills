---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:06:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:06:09Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Plan: whole folded titles and safe tabs, built in the dbe6b312 rewrite (plan record there)**

- **Titles and `cite-as`**: from `heal-board.py`'s `Doc`, every whitespace run collapsed to one space; the output is printed from Python, so no tab-split read is left. `fm_value` unchanged.
- **Tests first**: a folded title prints whole on one line; a tabbed title prints with a space and its correct 8-character id. FAIL-BEFORE recorded against the unchanged script.
