---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced all three: the key is written below its guide gate by migrate and post-comment, and post-ask writes a `waiting.for` list below the list gate.**

- **Decided**: every gate is a refusal (exit 1, nothing written) read from `lib.sh`. Migrate asks `lib.sh` through bash, so the number is not copied.
- **Rejected**: an override flag for migrate. It would write what the guide forbids; opening the board in the current app is the remedy.
- **Rejected**: writing one handle when several are given below the list gate. It silently drops people.
- **Evidence**: on a v129 scratch board, migrate's dry run printed `would convert 1` and `post-comment.sh --ask` wrote `ask:`, both exit 0. At v100, v104, v110 and v129, `post-ask.sh --for kim --for bob` wrote `for: [kim, bob]`.
- **Overlap**: merge [88adebf6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) in. It sets the no-stamp reading these gates use.
