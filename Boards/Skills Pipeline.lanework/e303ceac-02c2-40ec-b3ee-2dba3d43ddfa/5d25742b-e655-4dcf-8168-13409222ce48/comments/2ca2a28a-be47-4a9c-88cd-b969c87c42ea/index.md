---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:51:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:51:46Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: move `waitfor` to the smoke prelude, then split the live-lock case's one sleep into a poll and a settle.**

- **Poll**: `waitfor` on `grep -qF "held by pid <holder pid> ("`, bound 20 s.
- **Settle**: 1 s, then HEAD unmoved, waiter alive, no `exit` line.
- **Holder**: `sleep 60`; holder and waiter killed on either failure, message with elapsed seconds and the output.
- **Proof**: the unchanged and the new case with a 3 s late start, mutants A and B, all in scratch copies; then 20 runs of `--only commit_board` under other smoke groups.
