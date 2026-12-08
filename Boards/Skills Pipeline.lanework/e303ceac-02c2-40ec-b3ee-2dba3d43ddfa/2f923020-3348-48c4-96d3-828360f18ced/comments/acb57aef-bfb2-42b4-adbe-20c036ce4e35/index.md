---
schema: 1
kind: comment
created:  {at: 2026-12-08T19:09:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T19:09:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: every script that reads frontmatter now goes through one reader, with the named exceptions.** On `main` at `cef49997`.

- Last fix: piped input lands whole again, and the input gate's holes are closed (`02166243`). Review approved: lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced/467a031c-7d2f-406b-9aae-7bcd62b32fc4
- Full run: 714 passed, exit 0, including the check for key patterns outside the module. GitHub test: queued when this was written.
- Related cards: outcome of each is in the table in the body.

Still open: an empty piped input is written as an empty section (lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e0ca9b86-91c8-44fc-b64a-83dc0de8785f). The cards marked "Stands" stay in their lanes. The release block this card set is lifted; releasing is still the owner's call.
