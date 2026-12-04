---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:23:15Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:23:15Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**FAIL-BEFORE** at the merge-base `25b00107`, the new cases added and the source unchanged (`tests/smoke.sh --only <section>`, one run each, raw output kept by the fixer):

- `lint_ask`: 14 ok, then `guide gates (key_only_asks waiting_lists_ok ask_handle): ... numberless 'true true anyone'` (want `false false kim`).
- `post_comment`: 10 ok, then `post-comment --ask on a numberless guide: want exit 1 ... (rc 0)`: the key was written.
- `discovery`: 11 ok, then `settle-question, both guide files unreadable: want the record in reply to the newer key-less @ ask (rc 0, replies 0)`.
- Probes on the same source for the cases past each first failure: both guide files at mode 000 (stamp 130) give `true`, `true`, `anyone`; `file-question.sh` on a numberless guide writes `waiting: {for: anyone, ...}` and the `ask` key.
