---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:48:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:48:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the researcher's privacy rule now says the listed names, paths, hosts, emails, ids and secrets stay out of every send even when a public source the lookup finds carries them, merged to main as `e2e816dc` (reviewed as `74a8b137`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8abc0e3c-01a6-41b9-9d9c-6c74258303ef/1567f210-c43e-4faf-83db-bec33b02b961), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8abc0e3c-01a6-41b9-9d9c-6c74258303ef/8b249aa5-a356-4b5f-949e-ba1395b70892)
- **Since the verdict**: rebased onto main with the rest of the batch; one full smoke run on it, `smoke: 647 passed`, rc=0, [the run log](attachments/e06422be-cddd-44b1-bcd8-9547fa2f8b8c/blob.log). The first attempt failed only in `commit_board` because it ran under `nohup` (follow-up [23cf8bee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428)); the closing run is the third and is not under `nohup`.
- **Follow-ups**: the user page's `docs/skills/work.md` § Research names you, your project, board and repo, but not a person named in them, which `researcher.md` § Privacy protects. It was so before this change and is left as it was.
- **Not verified**: none
