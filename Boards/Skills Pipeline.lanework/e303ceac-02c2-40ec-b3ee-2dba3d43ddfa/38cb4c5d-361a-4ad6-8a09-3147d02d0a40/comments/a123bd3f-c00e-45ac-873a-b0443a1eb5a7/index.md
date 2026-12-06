---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:48:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:48:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the guide-gate leftovers are cleared: one word, one dead `guide_words` branch, two guide-file shapes pinned in smoke, merged to main as `293dd923` and `70e17bf8` (reviewed as `7de1cfe0`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/38cb4c5d-361a-4ad6-8a09-3147d02d0a40/0da2f63d-db6a-4f1a-b147-08e717f0b21a), [the verdict, one blocking](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/38cb4c5d-361a-4ad6-8a09-3147d02d0a40/28120e66-3166-4095-8dd8-bf47d66ffa23), [the fix record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/38cb4c5d-361a-4ad6-8a09-3147d02d0a40/ccd840c8-9d1e-4b5f-ad85-04fcd1569bc0). `293dd923` is the build (reviewed as `7de1cfe0`); `70e17bf8` is the rewording the verdict asked for (`6a1c8451` before the rebase).
- **Since the verdict**: rebased onto main with the rest of the batch; one full smoke run on it, `smoke: 647 passed`, rc=0, [the run log](attachments/1e6e9b96-6a17-45ae-b006-892aee4c41d7/blob.log). The first attempt failed only in `commit_board` because it ran under `nohup` (follow-up [23cf8bee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428)); the closing run is the third and is not under `nohup`.
- **Follow-ups**: a directory `CLAUDE.md` still makes `head` print `Error reading` on a refusal, which the card accepted. No cards.
- **Not verified**: the rewording `70e17bf8` has no second verdict on the thread; it is checked by the fixer's grep (no hit under `skills/` and `docs/`) and by the full run.
