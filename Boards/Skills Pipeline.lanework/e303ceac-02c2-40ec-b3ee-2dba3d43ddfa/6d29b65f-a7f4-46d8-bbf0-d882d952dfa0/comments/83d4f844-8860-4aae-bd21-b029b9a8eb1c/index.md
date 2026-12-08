---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Spaced or quoted keys inside a stamp are read like plain ones or refused by every script the card names, main at dd14bb2e.**

- Flow `kind :`, `session :`, `by :`, `name :` give the same results as plain in `lint-waiting-clears.sh`, `arm-pass.sh`, `lint-leases.sh` and `settle-question.sh`.
- Block spaced keys: `blank-before-colon`; quoted keys: `quoted-key`.
- Both lints exit 2 `unread`; `arm-pass.sh` prints `unread` rows.
- `settle-question.sh` exits 1, `<path>:<line>: <rule>: ...; nothing written`.
