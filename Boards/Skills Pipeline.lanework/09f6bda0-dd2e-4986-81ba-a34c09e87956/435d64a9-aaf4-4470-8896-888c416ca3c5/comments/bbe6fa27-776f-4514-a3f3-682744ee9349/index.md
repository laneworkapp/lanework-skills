---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:53:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:53:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Both notes from the round 3 review are fixed on branch `ask-key` in two more commits, and the branch is rebased onto `main` with no conflicts. The lead read the diff; it was not sent for a fourth review.

- **Opening handle at v130**: a body whose first line opens with `@anyone`, a handle the question itself asks, or the board's ask or owner handle is always refused, also behind `**` or before a `.`. The eight bodies the reviewer listed are refused with the board unchanged, including `@anyone Options:` with a list. `@Observable models:` and `@2x assets:` still post.
- **Byte-order mark below v130**: `lint-ask.sh` on a bare body gives v0.12.0's result again. 94 bodies on three boards, 282 runs, 0 differences.
- **Evidence**: `smoke: 132 passed (sections: static, discovery, lint_ask, lint_waiting, post_comment, arm_pass, headers, usage_guard)`, as reported by the builder before the rebase.
- **Not run yet**: the full smoke on the rebased branch.

Next: the full smoke run on the rebased branch, then the merge.
