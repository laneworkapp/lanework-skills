---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:47:05Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:47:05Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Body rewritten following both counsel records; one open call (where the `kind: agent` test goes), recommendation Build after the by_kind card.**

- **Measured**: both readers over 40 hand-written shapes; the body's table lists each changed read and its new value.
- **Corrected**: `lint-leases.sh` does have a quoted alternative, which loses to awk's longest match; `session: fix: a` is not valid YAML.
- **Third reader**: `lanework-merge.py` `is_merge_comment` matches the literal `session: "merge"`. Judged self-recognition, not a value read, so the counsel back-if is read as not met; listed under Risks.
- **Under A**: the agent test should hand `by_kind` a block without the `session` and `name` entries, since `by_kind` finds `kind:` inside a quoted name.
