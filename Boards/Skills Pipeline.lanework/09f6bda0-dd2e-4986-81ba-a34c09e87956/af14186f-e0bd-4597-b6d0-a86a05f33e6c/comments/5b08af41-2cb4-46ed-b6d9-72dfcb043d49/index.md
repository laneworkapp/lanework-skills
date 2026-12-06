---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:51:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:51:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: build the approved card on branch `fix-start-comment`: start-card.sh copies `--comment` once into a temp file, so a pipe or `/dev/stdin` lands whole, per the counsel plan.**

- **Scope**: `skills/work/scripts/start-card.sh` reads `--comment` once (copy right after the readable check; first-line test and post-comment.sh read the copy; cleanup removes it); new `sec_start_card` smoke cases, red first in their own commit; docs/scripts page only if its text names the old behavior.
- **Verify**: the sections `bash tests/scope.sh main` prints, via `tests/smoke.sh --only <that line>`; fail-before shown on the red commit; `bash tests/check-sizes.sh`.
- **Where**: worktree `.claude/worktrees/fix-start-comment`, branch `fix-start-comment` off main 35482cdf.
