---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:37:09Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:37:09Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Changed per the check: the sweep row now acts only on a card the stamps show is unmoved; otherwise it reports.**

- **Decided**: the below-the-bar list stands, a new "Not shown unmoved" report step follows it, walk 8 has the silent bounce plus agent write, and the first Risks line is now the cost.
- **Decided**: the session compared is the one on the newest hand-back record. CHECK records carry no session, so "the session that signed that record" cannot be read from them.
- **Accepted limitation**: a card a second session folded or checked and abandoned, or whose record carries another session label than the lease's id, is reported, not moved.
