---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:48:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:48:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: a sweep row now resumes a card stranded in Shaping at the proposal bar, only when the stamps show it unmoved, merged to main as `044ca2c9` and `abdef093` (reviewed as `38a3c103`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/2ffc96c9-d0c8-4e2d-bf53-06de18fc7be7), [round 1 verdict, two blocking](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/a0f5b805-f211-4394-b2cc-1f03d3a9b280), [the fix record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/6c804913-1968-40f5-9374-8d5ae0fd554c), [round 2 verdict, approve](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/e7345cb2-0842-4e77-8462-927e9f1d3c7e). `044ca2c9` is the row (reviewed as `66fbb346`); `abdef093` is the round 1 fix (reviewed as `38a3c103`).
- **Since the verdict**: rebased onto main with the rest of the batch; one full smoke run on it, `smoke: 647 passed`, rc=0, [the run log](attachments/4267bc6a-fd2f-4a95-88e2-b57ab7ae41d3/blob.log). The first attempt failed only in `commit_board` because it ran under `nohup` (follow-up [23cf8bee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428)); the closing run is the third and is not under `nohup`.
- **Follow-ups**: the reviewer left two notes, no cards. In `sweep.md`, a card with no hand-back record can still read as sent to Shaping to advance instead of reported, and putting the no-hand-back bullet first would leave one reading. The same session re-staking a bounced card and dying before its shaping START is still moved past the bounce. Both outcomes are safe.
- **Not verified**: none
