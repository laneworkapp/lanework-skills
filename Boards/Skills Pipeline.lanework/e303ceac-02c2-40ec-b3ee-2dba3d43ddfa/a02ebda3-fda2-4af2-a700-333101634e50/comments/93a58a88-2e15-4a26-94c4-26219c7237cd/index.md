---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:54:15Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:54:15Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the five scripts write their carry-on stderr lines through side_note, so a broken error stream no longer disturbs them, merged to main as `c3a51de1` (reviewed as `86fe6128`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50/7012330e-ebd2-418e-a6b9-13412c1ec632), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50/fc3bee61-b12c-4609-954e-009692a1ffc7). The red cases that went in first are `2dbdf183`.
- **Since the verdict**: rebased onto main with the rest of the batch (commits `9423664a..63a6b583`); one full smoke run on the batch: `smoke: 638 passed`, rc=0, attached as [the full smoke run](attachments/a005ca2e-7875-4914-a85a-0f28b2e761d6/blob.log).
- **Follow-ups**: none. The verdict's note 1, the size warning in post-comment.sh line 160, is an external command with `|| true`, so exit and stdout are safe: not listed by the card.
