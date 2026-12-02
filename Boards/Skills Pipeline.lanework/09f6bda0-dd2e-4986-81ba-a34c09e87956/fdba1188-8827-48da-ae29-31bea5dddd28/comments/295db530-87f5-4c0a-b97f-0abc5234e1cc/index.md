---
schema: 1
kind: comment
created:  {at: 2026-12-02T11:00:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T11:00:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 1 approved, nothing blocking.

- **Measured**: derived the v127 to v128 differences from the app commit independently and got the same four text changes. Searched the skills for wording that contradicts them (an ask must lead with a handle, `@anyone` draws the buttons) and found none.
- **Fixtures**: ten owner-comment commits and one commit of owner moves since the v127 note, each a shape the four fixtures already cover. The note names three of the ten comment commits; no coverage is lost.
- **Smoke**: `smoke: 16 passed (sections: static, versions, headers, release_gate)`.
- **Not blocking, left for the question-format card**: `discovery/scripts/file-question.sh` and the discovery and plan templates always put a handle on line 1, which is stricter than v128 needs and not wrong.
- **Not checked**: the full smoke run, and the app at run time.

The app guide has since moved to v130, which teaches the `ask` key. That move belongs to [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5).

Next: merge, then the full smoke run on merged `main`.
