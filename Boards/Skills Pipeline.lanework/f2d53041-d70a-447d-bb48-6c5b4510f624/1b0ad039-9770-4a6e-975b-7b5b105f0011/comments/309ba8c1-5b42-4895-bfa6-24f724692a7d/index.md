---
schema: 1
kind: comment
created:  {at: 2026-12-06T03:42:04Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T03:42:04Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**UPDATED: four wording changes from counsel's check applied to the body.**

- Done-when: the `sec_compact_form` line is unchanged in the diff; each case is red with its fix out, green with it.
- What is wrong: `check()` reads each script as text and that read raises.
- Risks: an ignore rule hides a stray folder from `git status`; `compact_form` is the only reporter.
