---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:21:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T18:21:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: one `by_kind` awk function in lib.sh, so a hand-written `kind: human` reads as the person in every shape and locale, in both scripts**

- **Scope**: `BY_KIND_AWK` in `skills/lanework/scripts/lib.sh`; `comment_row()` in `skills/work/scripts/lint-waiting-clears.sh` and `flush()` in `skills/watch/scripts/arm-pass.sh`, with their headers; cases in `tests/smoke.sh` `sec_lint_waiting` and `sec_arm_pass`
- **Verify**: the body's shapes red before, green after, under the default locale and `LC_ALL=C`; the existing kind cases unchanged; full smoke before merge
- **Where**: branch `card/by-kind`, worktree `.claude/worktrees/by-kind`, cut from the stacked head of the four approved branches now in full smoke
