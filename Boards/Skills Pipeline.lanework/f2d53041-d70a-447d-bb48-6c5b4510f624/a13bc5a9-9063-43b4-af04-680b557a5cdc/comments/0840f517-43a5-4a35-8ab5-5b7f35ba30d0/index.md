---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:29:24Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:29:24Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The body is now a proposal following the counsel record: Build once `fix-postask-crlf` has merged, no open calls.**

- **Counsel's trace holds** (throwaway boards, `main` at `71253d13` and the branch at `eb35d9ca`): the session id decides between exit 1 with nothing written and a posted, unmarked card. A code point above U+10FFFF and the forced restamp failure were run on the branch only.
- **Old body, replaced**: the readers are now traced (`lease.sh check` with a session, the restamp without one), and the review's output is no longer the only evidence of the posted case.
- **Decided in the body**: the guard decodes with Python. `iconv` passes a code point above U+10FFFF and Perl's `utf8::decode` passes a surrogate, so either would trip the "guard and validator disagree" back-if.
- **Full smoke owed**: the `lib.sh` change maps to `full`.
- **Near a back-if, not taken as fired**: a bad byte in a sibling comment's frontmatter kills the awk that reads the newest stamp, before the post. The ask still posts and marks, exit 0, so the path does not crash. It is in Risks.
- **For the follow-up card on `lease.sh`**: `check` and `release` exit 2 on such a card, and `list` exits 2 partway through the board. Under `LC_ALL=C`, `list` succeeds.
- **Not run**: no smoke section.
