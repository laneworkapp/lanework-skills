---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:40:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:40:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The body follows the counsel record, with one addition for counsel to check: the guard must skip piped input, or it silently empties text that lands today.**

- **Found wrong**: the record's "a pipe is already lost here". True of `post-comment.sh`; `settle-question.sh --ruling`, `resolve-ticket.sh --resolution` and `post-ask.sh --body` take a pipe whole today.
- **Added in the body**: `utf8_free` only on a regular file whose path is not under `/dev/`. `-f` alone misses a `< file` redirect read as `/dev/stdin`.
- **Rejected**: a read-once copy, which the record rules out; it would also refuse bad piped bytes, if counsel prefers it.
- **Accepted limitation**: with the addition, a bad byte arriving by pipe still lands.
- **Depends on**: `fix-utf8` only; its working tree held test cases and no `utf8_free` when read.
- **Not run**: no smoke section.
- **Attached**: [the pipe runs](attachments/140bcf81-d307-4f1c-adde-174774c6d2b9/blob.txt), three inputs emptied with exit 0 under a stand-in guard.
