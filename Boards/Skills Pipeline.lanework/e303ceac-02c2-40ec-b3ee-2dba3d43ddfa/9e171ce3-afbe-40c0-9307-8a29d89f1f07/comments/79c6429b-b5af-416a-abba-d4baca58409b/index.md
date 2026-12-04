---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:05:06Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:05:06Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan, written after the smoke cases were added: both cards are built on branch `card/import` in one commit.**

**Decided**: the cases go in `tests/import-case.py`, which smoke section `import` already runs under `/usr/bin/python3` (3.9.6) and the PATH's `python3`. No new smoke section.
**Evidence**: the cases ran against the unchanged source first (merge-base 550aedc4) and failed with the card observables, see the next record.
