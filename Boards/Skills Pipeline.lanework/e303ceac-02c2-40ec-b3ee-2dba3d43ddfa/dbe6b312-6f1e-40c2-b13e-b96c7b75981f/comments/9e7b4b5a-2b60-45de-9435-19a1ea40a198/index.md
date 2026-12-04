---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Confirmed: `read-board.sh` took 55.9 seconds on a 1229-card board, and a one-pass Python rewrite read it in 0.81 seconds with the same lines.**

- **Decided**: one Python pass over `heal-board.py`'s parser, `priorities_of` output joined by card folder; this card carries the tie and title fixes too, as one build.
- **Rejected**: skipping Done by default, because it changes what the one-pass read shows and is not needed at this speed. Rejected: one awk batch, because it still truncates folded titles.
- **Evidence**: synthetic board under `mktemp -d`, 1129 cards in Done, 175 with a priority. Old 55.9 s, prototype 0.81 s. Sorted line sets identical, only tied cards moved.
- **Evidence**: `arm-pass.sh` splits a tabbed title across its fields; noted under Risks.
