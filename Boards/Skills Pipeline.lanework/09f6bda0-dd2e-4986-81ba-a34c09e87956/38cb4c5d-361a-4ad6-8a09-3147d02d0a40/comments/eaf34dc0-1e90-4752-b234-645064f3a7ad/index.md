---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:28:46Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:28:46Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: three small edits, no open call, recommendation Build at tier sonnet.**

- **Counsel**: recused, no record on the card: "three leftovers already specified by the two source reviews, each with one obvious way and cheap to undo; tier sonnet".
- **Decided**: remove the `has no guide file` branch of `guide_words`. Both callers refuse only through `guide_gate`, which passes a board with no number and no guide file.
- **Decided**: the smoke case asserts the gates only. The settle-question staging of the same two shapes stays out: the card names the reading.
- **Rejected**: giving the dead branch its own case, since no caller reaches it.
- **Corrected**: the review's phrase "the one script that drops it" is gone from `writing.md`; a later rewrite left "`settle-question.sh` drops it", which is the line to change.
- **Evidence**: throwaway boards, current `lib.sh`: dangling symlink and directory both give `false false`, no handle. Scratch copies: `-e` alone flips the symlink to current, `-f` alone flips both. No smoke run.
- **Accepted limitation**: a directory guide makes `head` print a read error to stderr. Left as is.
- **Labels**: the edits also fall under `work` and `lanework`; the card carries only `repo`.
