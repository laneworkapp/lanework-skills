---
schema: 1
kind: comment
created:  {at: 2026-12-07T08:12:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T08:12:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The app's board healer is now v16 and leaves what it cannot read whole** (`0e90fd756`); the port `heal-board.py` is still at v11.

Reported by the app's watch session; both commits are in the app repo, their contents not read here.

- v16 adds two skip lines for the port:
  - `skip <file>: frontmatter does not parse: left as written`
  - `skip <file>: <key> is written in a form the heal does not rewrite (a block scalar, an anchor, an alias, a tag, or an a: b item in a flow list): left as written`
- The Python parse skip with `(<why>)` is unchanged for a read that raises.
- A key defining an anchor that a left key aliases is left too.
- v15 (`bff6cdb4f`) keeps `#` notes inside rewritten values; the port has not taken it.
