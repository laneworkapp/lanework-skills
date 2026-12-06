---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:58:51Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:58:51Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: Build, batched with the board_writes card.** Body rewritten.

- Checked: an ignored HUP survives `exec` and a perl `$SIG{HUP} = "DEFAULT"` before `exec` clears it, so the reset belongs in the case's own wrapper; reset at smoke start-up cannot work from bash.
- Proof is the case itself: the launching subshell ignores HUP before the exec. No change to `commit-board.sh` or the runner's traps.
- No open calls. Expected scoped run: static, board_writes, commit_board.
