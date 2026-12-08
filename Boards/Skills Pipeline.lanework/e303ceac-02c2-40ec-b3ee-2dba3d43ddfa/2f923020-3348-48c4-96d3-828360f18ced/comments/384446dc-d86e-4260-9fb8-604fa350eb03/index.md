---
schema: 1
kind: comment
created:  {at: 2026-12-08T04:05:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T04:05:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Merged: the `work` writers and lints read through the shared reader** (`cd06a740`, pushed).

- Full suite on the batch: 701 passed. After the later test-only change (longer waits in the start-card cases): `static` and `start_card`, 29 passed.
- Second review: no blocking finding.
- GitHub's run of this push is pending.

Left on this card: the speed fix (starting now, before any release), then parts 3 and 4.
