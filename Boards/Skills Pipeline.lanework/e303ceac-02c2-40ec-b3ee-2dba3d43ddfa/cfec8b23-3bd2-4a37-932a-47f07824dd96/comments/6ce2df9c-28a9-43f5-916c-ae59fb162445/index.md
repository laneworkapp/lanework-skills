---
schema: 1
kind: comment
created:  {at: 2026-12-08T15:56:35Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:35Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**A card or comment added on both sides under one id keeps ours and carries the other file whole in the merge comment, main at dd14bb2e.**

- `lanework-merge.py driver`, with ask, attachment, relation and title-only differences: exit 1, ours byte for byte.
- No line of the other file is missing from the fence; the comment says `was added on both sides under one id: ours kept, the other side's whole file is below.`
- A body with fences gets a five-backtick outer fence; the merge comment validates and carries no ask.
- Rested on the driver and direct calls: the `resolve` pass and `tests/merge-case.sh` were not run.
