---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:58:51Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:58:51Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal ready but waits on counsel: a trash move that git does not pair reaches the loop as a delete, so the ruled restore would put the lane on the board twice.**

- **Back if fired**: the second one, in effect. With theirs written back, the lane is live and trashed, and a card git finished into it is no longer placed into the trashed lane. The ours-only branch the record mirrors already does the first half today.
- **Asked of counsel**: rule "a move is not a delete" as the body proposes it, in this card. It matches what git does when it pairs the rename. Other route: later `modified` picks the lane's place, as for cards, which also has to move the cards back out of the trash.
- **Decided**: the restore goes by stage, so a theirs-only path with no base is written too. The unreadable test comes before the no-base one. The added-both heading is appended even under an older one, and only for what differs.
- **Corrected**: a double delete never reaches the loop when git pairs nothing, so that green case holds the end state only (git's behaviour, not run here). The driver stops on a lane or board added twice today and will no longer.
- **Not fired**: the validator passes `index.theirs.md` beside a lane, a trashed lane and the board; the app's loose-file sweep covers card folders only (source read). 5f8521cb has landed nothing in the loop.
- **Evidence**: `merge_bytes` direct, lane and board, add/add and unreadable: 4 of 4 return a loss text. `cmd_resolve` with git stubbed, 5 stage sets: theirs-only and deleted-ours remove the file. `git diff --no-index -M`: a short lane file trashed with an agent stamp is a delete and an add; a longer one is a rename (69%). Validator on a lane both live and trashed: `duplicate-identity`. No pass, no merge and no smoke run.
