---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:25:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:25:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
ask:
  for: anyone
  options:
    - {label: Scoped, text: "Yes. A card lands on its mapped sections, and the full run happens on main and at release."}
    - {label: Full, text: "No. Every card keeps the full run. Build only the lock and the batching."}
    - {label: Timing first, text: "Decide after a full run timed alone is on the card."}
    - {label: Recap, text: "Explain this in plain terms first"}
---
May a card land on the smoke sections its changed files map to, with the full run left to the push on `main` and to the release?

Why now: every landing card runs the whole suite today, and overlapping runs took over an hour.
If no answer: Full stays the rule, and only the one-run-at-a-time lock is proposed.
Context: body ▸ Proposal, parts 2 and 3. Nothing restated.
