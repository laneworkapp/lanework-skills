---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:47:54Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:47:54Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal ready: build the byte-for-byte restamp as counsel ruled; one `Back if` fires on other writes.**

- **Decided**: the replaced "entry" is the `modified` key line and its indented lines, so a column-0 comment after it stays (today it is dropped). `README.md` § Sizes joins the files.
- **Back if fired**: "another write is found to change line ends or bytes". `post_losses` rewrites an existing uncommitted merge comment CRLF to LF; the `.log` union writes LF and replaces non-UTF-8 bytes. Proposed: both stay out.
- **Evidence**: `restamp` called directly on bytes confirms the faults; the two other writes are read from the code. No pass run.
