---
schema: 1
kind: comment
created:  {at: 2026-12-07T04:32:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:32:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part 2 merged and pushed**: `474cfb59..8444832f` on `main`. Full smoke run on `8444832f`: 687 passed.

**What changed**: the `lib.sh` readers and writers go through `frontmatter.py`; the splice and the one quoting function are in; every writing script refuses a file it writes or decides from outside the written form; the three old guards are deleted.

**Review**: an independent reviewer sent it back three times. Fixed before merge: a ticket unblocked while a dependency was still open; a raw non-UTF-8 byte written from an escape; one refused card stopping every start and claim; the board's own `index.md` not checked before an unblock.

**Departures from the card**
- `BY_KIND_AWK` and `BY_READ_AWK` move to part 3 with the scripts that splice them, although step 3 names the stamp readers for part 2. Lead's call.
- The lease cases for respelled keys flip here, not in part 3.
- Line ends are judged only through the closing `---`.
- `key: # note` is now refused as a comment.
- `settle-question.sh` now refuses a closing fence with trailing spaces, which the board validator accepts.

**Follow-ups, not blocking**: `claim-ticket.sh`, `settle-question.sh` and `start-card.sh` print an empty board id on a refused board file; one refused file is named many times in a run; the fence refusal reports line 1.

**Next**: part 3, part 4, the static check. No release before the static check.
