---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:29:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T04:29:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Built: steps 2 to 5 are on `main`: the result-record template and record rules at `ce74dc0e`, the three warnings in `post-comment.sh` at `8813e577`.**

- **Fail-before**: the worker ran the new `post_comment` cases against the unchanged script on branch `record-warnings`, and they failed for want of the warning lines.
- **Pass-after**: 472 of 472 over 24 sections on the branch. On merged `main`: 182 of 182 over 10 sections (static, founding, post_comment, lane_actors, label_kinds, headers, heal_descriptors, lease, usage_guard, signature).
- **Departed from the card**: the Shaping lane body lost "and a recommendation", so the 0.15.0 body joined `OLD_BODIES` in `heal-descriptors.py`. A dry run on a throwaway board founded from the 0.15.0 lanes printed `insert-actor` before and `replace-body` after.
- **Limit seen, unchanged**: the warnings do not cover CRLF bodies, `~~~` fences or the exact 40 and 340 boundaries. No smoke case names `OLD_BODIES`.
- **Not verified**: `braces` on merged `main`. That run was stopped at 78 minutes inside the section, 132 ok and none failed. It is owed with the next full run on `main`.
