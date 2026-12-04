---
schema: 1
kind: comment
created:  {at: 2026-12-04T09:08:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T09:08:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**START: the merge comment stops counting as a session working a card**

- **Scope**: `arm-pass.sh` and `lint-leases.sh` skip an agent comment whose session is exactly `merge`; their headers and the `unstaked` row in `arming.md` name the exception; README sizes follow
- **Verify**: one new case each in `sec_arm_pass` and `sec_lint_leases`, red before the change and green after; the full smoke before merge
- **Where**: branch `card/merge-session`, fixer then an independent reviewer, evidence on this thread
