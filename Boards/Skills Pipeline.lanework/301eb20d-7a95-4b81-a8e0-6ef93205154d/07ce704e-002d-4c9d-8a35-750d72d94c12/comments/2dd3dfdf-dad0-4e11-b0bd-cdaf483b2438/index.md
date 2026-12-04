---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:06:26Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:06:26Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Shaped to the bar; recommendation Build, after the guide-gate card.

- Checked: `below_gate()` and its refusal against main. Reproduced with a lone copy in a throwaway folder: exit 1, "guide line is ?, below ?", exit 0 under `--dry-run`. All of the card's claims held; line numbers dropped.
- Found: the branch for the migrate malformed-questions card adds an early ask-key.py refusal, so a lone copy will stop there first; the repro now needs `work/scripts/ask-key.py` beside the script and no `lanework/`. The overlap with that branch is the file only.
- Found: once a guide with no number reads as older, `below_gate` hits the same "?" message through a one-word output; the body adds a third message for it and orders this after that card.
- Changed: body rewritten (What is wrong, Proposal with three distinct refusals, Files, Verification, Done when, Risks, Recommendation).
