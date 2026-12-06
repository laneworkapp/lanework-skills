---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:49:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:49:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the merge comment holds the other side's whole file, frontmatter and body, in its fence; ours stays, the merge still stops**

- **Approach**: the no-base branch of `merge_doc` passes the body alone as the loss text. Pass the whole file, as the unreadable-file branch below it already does. One rule for card, comment, attachment and relation. The fence keeps an `ask` or a stamp inert. A relation, which has no body, then keeps its `rel` and `to`.
- **Not**:
  - Not a merge of the two copies key by key. With no base, a missing key cannot be told from a removed one, and the stop already hands the choice on.
  - Not body-only when the frontmatter is equal: two rules for one loss text.
  - Not the attachment's `blob`: another branch of `merge_bytes`, not this fault.
  - Not fewer stops for a card added twice (a squash, then more edits): a wider change, its own card if wanted.
- **Split and order**: one worker, together with [the title card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca): one landing branch, two commits, one run. After [the merge loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), never beside it: same function, and it waits on [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) and [the restamp card for the Python scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711). None of the five fixes in build is needed; branch from main after them (`tests/smoke.sh`). Files: `skills/merge/scripts/lanework-merge.py`, `skills/merge/references/rules.md` (the row "same uuid added on both sides"), `docs/scripts/merge.md`, `tests/smoke.sh`, and the `merge` row of `README.md` § Sizes if a count moves.
- **Tier**: sonnet to shape (short), sonnet to build
- **Review**: standard. The stop and the kept side do not change.
- **Verify**: red first, through the driver, one case each for a card, a comment with `ask`, an attachment and a relation added on both sides with different frontmatter: every line of the other side's file is in the merge comment's fence, ours is byte for byte in the file, exit 1. The posted merge comment passes the validator and draws no buttons. A body that holds a code fence stays inside the outer fence.
- **Open calls**: none
- **Back if**: the merge loss card changes the no-base branch or the loss shape; the whole file in a fence breaks the merge comment for the validator or `lint-ask.sh`.
