---
schema: 1
kind: card
title: "post-ask fails unpredictably on a card with a byte that is not UTF-8"
order: 5120
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T21:31:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T21:31:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-ask.sh` can fail on a card holding a byte that is not UTF-8, with an accidental message, and in one report only after the question is already posted.

## What is wrong

Two outcomes are reported under `en_US.UTF-8`, both ending on `awk: towc: multibyte conversion failure`:

- **Posted, then exit 2, card unmarked**: reported by [the review](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b/ef6e25cc-7500-47d9-b267-020cfb0dea6a), whose attached raw output is the only evidence of this case.
- **Exit 1 before the post, card unchanged**: what [counsel](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b/b81bf172-4674-4cb4-bd91-22a189d3b1bc) got on five cards with such a byte in the frontmatter.

Under `LC_ALL=C` the same kind of card posts and is marked. `main` behaves the same, and the board validator already fails such a card (`not-utf8`).

The header's "Exit 2, nothing written" does not hold for the first outcome.

## Candidate fixes

- Refuse a card that is not UTF-8 before anything is written.
- Read bytes under `LC_ALL=C` in every reader on the path.

Not traced: which of the readers on the path meets the byte first.
