---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:40:31Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:40:31Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The body and title now cover the three scripts on counsel's record: Build, no open calls.**

- **Reproduced** on throwaway boards: the small-body pipe and `/dev/stdin` losses in all three. The 64 KB cases are counsel's, not rerun.
- **Not in counsel's record, a directory as `--body`**: `post-comment.sh` lands an empty comment, exit 0. The copy refuses it. In `file-card.sh` and `file-question.sh` the exit moves 1 to 2; today's 1 is a bare `cat:` crash, not a refusal. Decided by the record's "same exit code" rule for a failed copy.
- **Counsel's record, one slip**: the carry-on stderr fix edits all three scripts, not two. No dependency either way.
- **Crossings beyond the record**: the post-comment UTF-8 card and the filing scripts card both touch the same `--body` reads. Both are in Risks.
- **Branches in flight**: nothing here depends on any of the five.
- **Not run**: no smoke section, no prototype of the copy.
