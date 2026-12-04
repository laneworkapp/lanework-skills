---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
ask:
  for: anyone
  options:
    - {label: Stop, text: "It stops clearing, and only settle-question.sh may, as the card proposes"}
    - {label: List, text: "Both closing scripts keep clearing, and writing.md names them as allowed"}
    - {label: Recap, text: "Explain this in plain terms first"}
---
Should `resolve-ticket.sh` stop clearing `waiting` when it closes a ticket?

It clears the mark today on every resolve, with no check that anyone answered, so an unanswered question on a resolved ticket loses its mark. `settle-question.sh` clears it only after finding your words on the card. The `--clear-waiting` flag is removed either way.

If no answer: blocked.
