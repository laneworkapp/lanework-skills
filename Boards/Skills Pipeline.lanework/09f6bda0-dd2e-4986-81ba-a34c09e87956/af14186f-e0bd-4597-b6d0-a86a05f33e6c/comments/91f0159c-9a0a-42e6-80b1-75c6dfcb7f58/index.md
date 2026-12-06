---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:59:15Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:59:15Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: worse than filed, since a piped START lands empty or headless with exit 0; copy `--comment` once. Recommend Build, after the piped body card.**

- **Decided**: `cleanup` removes the copy after it waits for the running step, so a signal cannot take it from under `post-comment.sh`. The undo is unchanged.
- **Rejected**: refusing pipes, and any change to `post-comment.sh` or `lease.sh`.
- **Differs from the counsel record**: the carry-on stderr card does not list `start-card.sh`, so nothing waits on `fix-side-note`.
- **Accepted limitation**: the lease was a stand-in; no signal case was run.
- **Evidence**: `start-card.sh` run on a throwaway board. Pipe: empty at 36 bytes, 9,951 of 141,023 bytes at the larger size. `/dev/stdin` from a pipe or a file: empty at both. A directory: exit 1 as "no START record".
- **Open calls**: none.
