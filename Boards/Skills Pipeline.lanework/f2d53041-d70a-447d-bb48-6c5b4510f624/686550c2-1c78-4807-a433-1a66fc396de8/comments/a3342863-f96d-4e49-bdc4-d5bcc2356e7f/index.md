---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:26:35Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:26:35Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The body and title now cover counsel's five cases as a proposal: Build once `fix-utf8` is on `main`, no open calls.**

- **Counsel's trace holds**: all five outcomes reproduced on throwaway boards with `main` at `88fea03f`, under `en_US.UTF-8` and `LC_ALL=C`. The accented and CJK case files cleanly.
- **Decided in the body**: the value helper is `utf8_arg <what> <value>`, strict Python decode of stdin; it does not echo the bad bytes. The body check sits after the frontmatter check.
- **`fix-utf8`**: its working tree held test cases and no `utf8_free` yet.
- **Not in counsel's record**: the carry-on stderr fix in flight edits `file-card.sh` too, on another line. Textual only, in Risks.
- **Found, outside this card**: a piped `--body` (`<(...)`, `/dev/stdin`) files an empty card, exit 0. In Risks; no card filed.
- **No back-if fired**: a bad byte in a lane's card default is already refused in one line.
- **Not run**: no smoke section.
