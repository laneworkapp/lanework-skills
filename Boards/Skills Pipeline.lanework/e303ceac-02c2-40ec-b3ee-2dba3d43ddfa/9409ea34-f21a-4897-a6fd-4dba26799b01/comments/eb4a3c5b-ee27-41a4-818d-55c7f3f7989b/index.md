---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:48:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:48:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the proposal check now counts its two rounds per stay in Shaping, ends a recused counsel at its reply, and decides a dropped open call in the body, merged to main as `4fc8e894` (reviewed as `dc288cdc`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01/7f2859ec-96f8-4ca6-bd8d-4cf87f8e702a), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01/06a8bb1c-0c3a-480b-a1b8-322092b41c75)
- **Since the verdict**: rebased onto main with the rest of the batch; one full smoke run on it, `smoke: 647 passed`, rc=0, [the run log](attachments/3ef69907-d21e-4f9d-ab23-dfb95fc66dde/blob.log). The first attempt failed only in `commit_board` because it ran under `nohup` (follow-up [23cf8bee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428)); the closing run is the third and is not under `nohup`.
- **Follow-ups**: the reviewer left two notes, no cards. A hand-back after a ready second check in the same stay (an owner comment, then a reshape) has no round left, and one line saying it starts a new count would settle it. `lead.md` § Tear down still says counsel stays until the card closes, and a pointer to `counsel.md` § Cost there would end the disagreement.
- **Not verified**: none
