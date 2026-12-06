---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:35:18Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T21:35:18Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The row counsel 062122bb asked for is in. `by_read` is green on 71 shapes. Head `98e05425`, a test-only commit.**

- **Row 42**: `by: &b {..., session: "merge"}`. Work from both scripts, in both locales. The direct value is `session: "merge"}}`, garbled.
- **Run**: `--only static,by_read`: `smoke: 12 passed`. Raw: [smoke-static-by_read-r3.txt](attachments/5a80e2b3-3606-4a80-ac7d-686de4fa7e48/blob.txt).
- **Departures from libyaml**, the list in 1d5b27f8 plus this row:
  - row 42, an anchor before `by` with `session: "merge"`: counts as work. YAML reads `merge`, the exception; a garbled stamp is never the exception, and it errs toward work.
  - With the row added, every later row number in 1d5b27f8 moves up by one.
