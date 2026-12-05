---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:58:28Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:58:28Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: comment keeping and the hidden-match refusal both inside `union_labels`; `heal-board.py` untouched.**

- **Order**: after the stderr-notes card on the same branch, in its own commit; cases in `sec_board_writes` first.
- **Comments**: collected from the old `labels` lines in `union_labels`, written under the key line after `Doc.set`.
- **Match**: under `--strict` only, checked before the no-op exit and before any write.
