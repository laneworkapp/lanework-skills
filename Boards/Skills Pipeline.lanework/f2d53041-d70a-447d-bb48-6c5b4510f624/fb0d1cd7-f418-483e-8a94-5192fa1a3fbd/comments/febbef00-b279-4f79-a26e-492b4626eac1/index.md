---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:43:30Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:43:30Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the pass reads `kind` from the frontmatter, by the script's own key and value readers, and only a trashed item can be a lane**

- **Measured**: the pattern alone, on bytes, [the runs](attachments/64703215-162c-4315-8bb5-89fe4ec6aea8/blob.txt); the pass was not run. It misses `kind: 'lane'`, `kind : lane` and `"kind": lane`. It matches a body line starting `kind: lane`, a fenced one included, and `kind: lanes`. Either way the item takes the wrong path: a trashed lane is placed as a card, or a card gets no placement.
- **Approach**:
  - **The frontmatter only**, through `split_doc` and `fm_get` as [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) leaves them: its key rule, the last entry of a repeated key. The value by the script's scalar reader, equal to `lane`. No frontmatter, or no `kind`, is a card, as today.
  - **Only at `.trash/<uuid>`**: by the guide, depth says what a live item is, and `kind` decides in the trash alone. A side that holds the item in a lane is a card on that side whatever its `kind` says.
  - Any side reading as a lane still sends the item down the lane path, as today.
- **Not**:
  - Telling a trashed lane by the card folders inside it. The guide makes `kind` the one discriminator, and an empty lane has none.
  - A wider pattern. A second reader of the key is the defect.
  - Filling in a missing `kind`: the app's and the heal's work.
- **Split and order**: one worker. On one branch with [the restamp bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89), one smoke run for both. After [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be), then 388cb34b: this card needs its key function and its last-entry read. Before or after [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), never beside it. It depends on none of the five fixes in build; the branch starts from main after they merge. Files: `skills/merge/scripts/lanework-merge.py` (`cmd_resolve`), one line in `merge/references/rules.md` (how a trashed lane is told), `docs/scripts/merge.md`, `tests/smoke.sh` (`sec_merge`).
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial, with the batch. The pass moves folders in a repository, and this changes which path an item takes.
- **Verify**, red first, through the pass on a throwaway repository:
  - A card moved to different lanes on both sides, its body holding a line that starts `kind: lane`: the pass leaves the same files as the same merge without that line.
  - A trashed lane changed on both sides, written `kind: 'lane'`, `kind : lane` and `"kind": lane`: the same files as with the plain spelling, the spelling aside.
  - A trashed card with `kind: lanes`, and one with `kind: lane` above `kind: card`: placed as a card.
  - Green before and after: every existing `sec_merge` case.
- **Open calls**: none
- **Back if**: a case above is not red on main; the plain spelling itself puts a trashed lane through a wrong step, so there is no right result to compare with; another place in the script tells a lane from a card by its bytes; 388cb34b lands without the key function or the last-entry read.
