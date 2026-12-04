---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:55:34Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:55:34Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (fixer, branch card/batch-2, commit 1 of 4): in tests/merge-case.sh, capture the merge or rebase output with LC_ALL=C (stdout and stderr), treat it as stopped on a conflict only when it exits non-zero and its output carries CONFLICT, and dump the output otherwise. The nodriver control on a miss prints the captured output, git status --porcelain and the unmerged paths. Fail-before: a stub git first on PATH that refuses merge; the old case stops at the control with no hint. Then merge, rebase and nodriver with the real git, and twenty loaded nodriver runs. The -q flag is dropped from the main step so git prints its CONFLICT lines. No other file.
