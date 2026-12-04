---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:10:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:10:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: A, text: "The last one, so build as proposed."}
    - {label: B, text: "The first one, so drop the card."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
When a card's frontmatter has `title:` or `order:` written twice, which one does the app read?

Why now: the proposal moves `read-board.sh` and `arm-pass.sh` to the last one. The healer says so for lane keys only, and nothing in this repo confirms it for cards.
If no answer: blocked. The card stays in Shaping.
Context: body ▸ Risks.
