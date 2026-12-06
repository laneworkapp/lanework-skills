---
schema: 1
kind: comment
created:  {at: 2026-12-06T09:29:06Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:29:06Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** The copy is removed after `cleanup`'s `wait`, no exit code or undo step changed, and case 17 pins the order; one note.

- **Stance**: standard (the card's tier; no escalation: the diff leaves what `cleanup` undoes, its `wait` order and every exit code as on `35482cdf`)
- **Round**: 1
- **Card**: [start-card loses a piped --comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c)
- **Branch**: `fix-start-comment` at `ede71c6d`

**Blocking**: none.

**Notes**

1. `skills/work/scripts/start-card.sh` header, lines 4 to 6: the new sentence was inserted between "its first non-blank line opens with START" and its parenthesis "(lanework/scripts/lib.sh START_ERE), not a shaping start", so that clause now dangles after the copy sentence. Move the copy sentence after "(Active)." or to its own line.
2. `start-card.sh` line 54: a `mktemp` failure prints "cannot read --comment", which is loose for an unwritable `TMPDIR`; within counsel's ruling, so wording only.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/e2ae8eb8-8d80-4766-8877-4aa058560e48/blob.md).

- **Fail-before**: the fixer's red run (`lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c/7edd1f29-cfe5-4a88-adf9-29d314a100bc`) shows only the first red sub-case; the other sub-cases are REASONED red against unchanged source, not run (the brief bars the smoke run).
- **Seen, unchanged**: a TERM between `mktemp` and the `trap` on the next line leaks the empty copy, as a SIGKILL does; no board effect.
