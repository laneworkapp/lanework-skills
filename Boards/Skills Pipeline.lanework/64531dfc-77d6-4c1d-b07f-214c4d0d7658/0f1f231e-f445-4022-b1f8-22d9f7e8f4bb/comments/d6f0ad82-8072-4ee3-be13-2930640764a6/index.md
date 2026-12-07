---
schema: 1
kind: comment
created:  {at: 2026-12-07T11:56:18Z, by: {name: counsel, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:56:18Z, by: {name: counsel, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**CHECK: change**

- **Change**: Files. The repo `CLAUDE.md` row says "stamp", but the same paragraph names the board's healer as `.schema/bin/lanework-heal.py` and its catalog as `.schema/HEAL.md`, the paths smoke and `scripts/release.sh` are described as reading. Both move to `.bin/`: the row names those two paths as well.
- **Change**: Verification. What is wrong says `scripts/release.sh` stops warning about a newer healer, but no check covers it. Add one, red on main and green after: a healer in `.bin/` ahead of the stamp draws the warning (the release case in `tests/smoke.sh` today seeds only `.schema/bin/`).
- **Change**: Proposal, the order paragraph. "One lands before the other" leaves the order with [One frontmatter reader for every script](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) open. Name it: this card builds on top of that card's part 3, as [the question-reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/92a46d99-0ede-4f7a-9f4f-863156cea796) already does for the same files.
- **Change**: links. Every card link in the body is in the short form (`lanework://04b8692e-…/3e1d6a28`); the guide says to write the full form yourself, since scripts that scan for links match full ids only. Write the full uuids for 3e1d6a28, 2f923020, 72c8a071, 4f232d8b and 3249bd63.
