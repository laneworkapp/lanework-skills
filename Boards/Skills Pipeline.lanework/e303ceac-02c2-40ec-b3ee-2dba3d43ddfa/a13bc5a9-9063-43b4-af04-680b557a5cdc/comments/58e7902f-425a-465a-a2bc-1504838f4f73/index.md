---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:54:15Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:54:15Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: post-ask refuses a card that is not valid UTF-8 before writing anything, and a failing restamp exits 1, merged to main as `db7b350a` (reviewed as `96329180`).**

- **Evidence**: [the plan record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc/11a68757-0042-4687-97a5-012dac553c33), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc/23f9fb4b-8b1e-4ed4-b4c4-4b87255e1538). The red cases that went in first are `c4e66a5a`. A card with a bad byte only in its body was posted to before and is now refused.
- **Since the verdict**: rebased onto main with the rest of the batch (commits `9423664a..63a6b583`); one full smoke run on the batch: `smoke: 638 passed`, rc=0, attached as [the full smoke run](attachments/6275429c-36c7-46b6-a8d5-ac34851fae04/blob.log).
- **Follow-ups**: [a bad byte in the ask's own `--body` file](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/81371959-bab1-41da-9e3f-766afa25a400).
