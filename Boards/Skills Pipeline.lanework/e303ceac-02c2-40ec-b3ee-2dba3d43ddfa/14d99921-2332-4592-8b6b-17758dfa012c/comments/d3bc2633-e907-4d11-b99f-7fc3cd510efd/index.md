---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:08:00Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:08:00Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: fixtures and the smoke step first, then the script check, then rules.md.**

- **Decided**: five fixtures written by script (exact bytes: U+00A0, U+0301, ZWJ); the smoke step runs `ask-key.py check` on every converted comment.
- **Decided**: the doubtful-label skip applies only when the comment reads as a question and options plus doubtful lines are two or more; other bodies stay untouched and silent.
- **Decided**: `ask_problems` is loaded by path in `main()`; a missing file exits 1 with a plain line.
