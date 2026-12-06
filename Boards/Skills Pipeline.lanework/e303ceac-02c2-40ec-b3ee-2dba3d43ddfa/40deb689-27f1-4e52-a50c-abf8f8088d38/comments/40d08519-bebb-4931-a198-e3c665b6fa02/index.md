---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:57:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T10:57:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: build the approved card on branch `fix-anyone`: post-ask folds `--for anyone` in any case to the reserved handle, per counsel's plan 6f2798f4, in three hunks placed clear of the guide-floor work.**

- **Scope**: the shape loop of `skills/work/scripts/post-ask.sh` (code only), the `--for` clause in its header, the `--for` row of `docs/scripts/work.md`, and one new block in `sec_post_comment` (red first, old-form case under its own `ok`).
- **Verify**: red commit with all three red cases named, then `tests/smoke.sh --only` the line `tests/scope.sh main` prints on the branch; the full run is owed on the landing branch.
- **Where**: worktree `.claude/worktrees/fix-anyone`, branch `fix-anyone` off main 1457fde0; standard review.
