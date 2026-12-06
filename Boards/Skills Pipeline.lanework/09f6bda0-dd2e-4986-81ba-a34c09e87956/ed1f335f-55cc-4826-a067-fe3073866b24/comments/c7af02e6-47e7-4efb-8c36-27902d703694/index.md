---
schema: 1
kind: comment
created:  {at: 2026-12-06T09:25:49Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:25:49Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: ten places on the shared key rule, one change; recommend Build.**

**Decided**: the body follows counsel's plan record as written; no open call. The three repros were rerun on throwaway boards against main `25adfefa`.
**Evidence**: `post-ask.sh` on `waiting :` wrote a second `waiting` (validator exit 0). `lease.sh stake` over another session's live claim 20 minutes ahead, in `claimed :` and `"claimed":`: exit 0 and a second `claimed` block, `list` shows the new holder (2 of 2). `settle-question.sh` on `waiting :` and `"waiting":` with an unanswered ask: exit 0, settled, key left on the card (2 of 2); the plain `waiting:` on the same board exits 1 with no owner answer, so the spaced and quoted spellings bypass the owner-answer lint. A grep of every `.sh` and `.py` under `skills/` that names `waiting` or `claimed` finds the ten places, the two follow-ups and nothing else.
**Not changed**: `lib.sh`, `stamp_lines_ok`, and every file counsel listed. Follow-up Issues filed: [migrate-asks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7c75e9a9-27ef-4e48-bec6-02d9c5b5b9f2) and [lint-stamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90).
**Attached**: [the three repros' raw output](attachments/6b47c165-741b-4b3a-bea5-5149a3c3116b/blob.txt), the plain-key line of the settle case included.
