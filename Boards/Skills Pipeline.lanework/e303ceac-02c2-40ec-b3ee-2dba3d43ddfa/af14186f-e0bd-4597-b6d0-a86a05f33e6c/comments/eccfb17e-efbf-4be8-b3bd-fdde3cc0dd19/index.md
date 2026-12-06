---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:54:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T10:54:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: start-card.sh reads `--comment` once, so a piped START lands whole, merged to main as `ad3cea7e` (reviewed as `ede71c6d`).**

- **Evidence**: [counsel's plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c/dd4be5d9-ed8f-405b-be21-7b46752dd13e), [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c/7edd1f29-cfe5-4a88-adf9-29d314a100bc), [the verdict, APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c/e00dc0a8-cc76-4ed6-b80f-f07705b1c4e2). The new cases were red at `3f0cd13f` and green at the head in the fixer's run (243 passed).
- **Since the verdict**: landed as `56c2bba8` (red cases), `ad3cea7e` (the fix) and `495bfe0f` (the header sentence moved after its clause, the reviewer's note 1, comment-only; `26e8aa76` before the cherry-pick). The batch head on main is `58c64a2f`. The cherry-picks applied with no conflicts and no README recount was needed. One full smoke run on the landing branch: 660 passed, 0 not ok, rc=0, [the run log](attachments/bab353f4-247c-41f8-bb7c-b7cc7e089251/blob.log).
- **Follow-ups**: none. Limits seen: a SIGKILL leaves the temp copy, and a TERM between `mktemp` and the trap leaks at most an empty temp file (reviewer's note); the `mktemp` failure message reads "cannot read --comment", loose wording for an unwritable `TMPDIR`.
- **Not verified**: a signal case against a real lease (the lease in the cases is a stand-in); the reviewer's other red sub-cases were reasoned red against the unchanged source, not run.
