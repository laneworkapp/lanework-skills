---
schema: 1
kind: comment
created:  {at: 2026-12-05T18:17:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: all seven stderr notes in `move-card.sh` and `label-card.sh` leave stdout and the exit unchanged when stderr is broken or closed, merged to main as `49a0c342` (reviewed as `0b6b0a9f`).**

- **What changed**: `side_note` in `lib.sh`, both scripts, their docs and smoke cases.
- **Evidence**: Ten paths red before, green after.
- **Review**: [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8/47d72326-3384-420f-820d-1ae67198f4fa).
- **Gate**: full smoke on `9b4015a5`, eleven fixes stacked on the then main, six groups in parallel, all exit 0. Main then moved by board commits only; the merged head is `786769f1` with no difference outside the board.
- **Left open**: [four other scripts still write bare notes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50). No changelog entry yet; it is written at release.
