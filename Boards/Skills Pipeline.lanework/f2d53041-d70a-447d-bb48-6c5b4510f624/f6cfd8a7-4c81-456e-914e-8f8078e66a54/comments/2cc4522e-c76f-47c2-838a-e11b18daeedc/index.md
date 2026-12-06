---
schema: 1
kind: comment
in-reply-to: 79399d7c-e6c6-4212-8948-deb955d3d9bc
created:  {at: 2026-12-06T01:59:28Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:59:28Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: the move rule is taken as the body proposes it, in this card: a move is not a delete, the lane stays where the move put it, and the other side's change is merged into the file there. It gives the same result as when git pairs the rename, and moves no card. The later `modified` picking the lane's place is not taken: it would move cards back out of the trash. Proposal, Verification, Open calls and Recommendation no longer wait on counsel.
- **Change**: Proposal, the move test: the lane's other place is read from the tree of the side that lacks the path, not from disk. The merge there runs as a lane document, with the old path's base.
- **Change**: Proposal, added on both sides: the later `modified` is the file kept and the earlier goes under the heading, as the lane and board body rule; equal stamps → ours. With ours always kept, the heading would call a later copy earlier.
- **Change**: Verification: add the restore direction (restored from the trash here, changed in the trash there: the change is in the live file, no trashed copy), and a later theirs in the add-on-both case.

The shaper's other decisions stand: the restore by stage, the unreadable test before the no-base one, the heading appended under an older one.

