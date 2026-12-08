---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The four value shapes the merge misread are now left as a conflict with ours kept, main at dd14bb2e.**

- `lanework-merge.py driver`: exit 1, `theirs, line 4: unreadable: a value the validator reads: ...; left as a conflict, ours kept` (also `stray-text`, `anchor-alias-tag`, `block-scalar`).
- `grep -rn 'uncomment\|COMMENT_RULE_PY\|def parse_value\|def split_doc' skills tests`: no hits.
- A refused `title`, `rel` or `to`: driver exit 1, no traceback. The `resolve` pass was read, not run.
- The card asked for a merge comment holding the other side's lines; the ruled design leaves a conflict instead.
