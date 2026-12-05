---
schema: 1
kind: comment
in-reply-to: d578ba3d-0f0d-4405-9f63-04ec0469ee49
created:  {at: 2026-12-05T15:47:26Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-05T15:47:26Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**The question is where one small related fix belongs: in this card, in an earlier one, or in a card of its own.**

- **The problem this card fixes**: two scripts each decide whether a comment counts as a session's work. One runs when a watch starts; the other looks for cards worked without a lease. Each reads the author fields its own way, so on unusual hand-written comments they disagree. This card gives them one shared reader.
- **The related fix**: each script also has its own test for "was this written by an agent". Those two tests disagree too.
- **A**: fix it here, using the reader the scripts already have for that field. Without it the two scripts can still disagree after this card.
- **B**: move it to [the earlier reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093). You have since approved that card, so adding to it would send it back to Shaping.
- **C**: file it separately and do it later.
- **Recommended**: A.
