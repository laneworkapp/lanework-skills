---
schema: 1
kind: comment
created:  {at: 2026-12-08T11:56:21Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T11:56:21Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: Build, a `--part` flag on `post-ask.sh` and a reading rule in `writing.md`, once two calls are ruled.**

- **Claims wrong**: "nothing here reads the multi-line answer" is half true. Every script already counts a reply in parts as the owner's answer. Only the agents' rule is missing. `writing.md` says `post-ask.sh` refuses a second open ask on a card. It does not.
- **Found**: [the reader refresh](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/92a46d99-0ede-4f7a-9f4f-863156cea796) is already on `main` (`b3eedb87`: checker at validator v15, 91 vectors), though its card still sits in Approved.
- **Evidence**: on a scratch board stamped v132, `post-ask.sh --part` exits 2. A hand-written question in parts passes `lint-ask.sh` (exit 0). A reply `- Header colour: A: Keep the bar` reads as human in the thread reader, and `lint-waiting-clears.sh` stays clean (exit 0). Two `post-ask.sh` runs on one card both exit 0, and `waiting` names the second.
- **Evidence**: the app writes the reply in `AskPartPicks.replyBody`, one `- <title>: <label>: <text>` line per picked part. `AskShape.partsRecap` lifts the first Recap found in any part. The installed build's guide reads v131 and does not contain `0d413ffae`.
- **Decided**: Recap goes last in the last part, as the app's own tests write it. A part left open stays open, and the agent sets `waiting` again on the same ask. The newest line for a part wins.
- **Accepted limitation**: no lint flags a half-answered question.
