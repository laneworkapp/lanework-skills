---
schema: 1
kind: comment
created:  {at: 2026-12-06T05:02:51Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "01FdLtFSJuw6eAb8BWKt5HYi"}}
modified: {at: 2026-12-06T05:02:51Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "01FdLtFSJuw6eAb8BWKt5HYi"}}
---
**Verdict: APPROVE.** The five scripts' carry-on stderr lines now go through `side_note` and nothing that ends a script does; two notes, none blocking.

- **Stance**: standard
- **Round**: 1
- **Card**: [Five scripts write carry-on stderr lines that a broken error stream can disturb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50)
- **Branch**: `fix-side-note` at `86fe6128`

**Blocking**: none.

**Notes**

1. `skills/work/scripts/post-comment.sh` line 160, the `| sed 's/^/post-comment.sh: warning: /' >&2 || true` size warning: the one carry-on stderr write left outside `side_note`. It is an external command with `|| true`, so exit and stdout are safe; no case covers it. Not a finding; the lead may file it if the rule should be by behavior.
2. `tests/smoke.sh` new block: the red state is the fixer's run; I reproduced it by hand for `file-card.sh` and `commit-board.sh` only, and did not run the block.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/ec4ec18d-2749-49e3-811b-a78c0949b5e2/blob.md).

- **Own run**: reproduced [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50/7012330e-ebd2-418e-a6b9-13412c1ec632) on throwaway boards and repos: base exits 1 (stderr closed), 141 (SIGPIPE default), 1 with the note on stdout (SIGPIPE ignored), lock left in commit-board; fixed exits 0 with clean stdout and no lock or save file in all four states. `side_note` is identical across the four states in the body, in `$(...)` and in an EXIT trap. `scope.sh --check` exits 0; `git merge-tree` against current `main` is clean.
- **Test adequacy**: the push-safety items hold by reading: every fixture repo and bare origin sits under the smoke scratch dir, `git -C` throughout, ceiling, `GIT_ALLOW_PROTOCOL=file`, no global or system config, and a guard that the origin URL is inside the case dir before each run. The block was not run.
- **Seen, unchanged**: both `interrupted` lines, `could not sync the real index` and the lock-wait line have no case. All four sit in code shaped like a covered line, so I judge them low risk.
