---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:54:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:54:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: label-card names a card it cannot read or write in one line instead of printing a traceback, merged to main as `9de73d1d` (reviewed as `f6e793fa`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70/3cac01ca-cfd5-4bb9-8852-cede552f6968), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70/6d22fe4f-43b0-4cd4-baf3-29a1342700ff). The red cases that went in first are `cb19e2a4`.
- **Since the verdict**: rebased onto main with the rest of the batch (commits `9423664a..63a6b583`); one full smoke run on the batch: `smoke: 638 passed`, rc=0, attached as [the full smoke run](attachments/bfcdec84-3a36-4f9f-ab18-89bfc8421e77/blob.log).
- **Follow-ups**: none. The two limits in the verdict's note 1 stay as they were: a `labels` value nested about 3000 levels deep, and an unreadable-permission card printing `grep` and `cp` lines first.
