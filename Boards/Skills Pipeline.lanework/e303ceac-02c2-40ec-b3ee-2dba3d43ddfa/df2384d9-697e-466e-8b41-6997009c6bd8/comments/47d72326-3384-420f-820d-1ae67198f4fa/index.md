---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:36:32Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:36:32Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** All seven notes go through `side_note`, the fail-before reproduced on the same 10 paths and case 12b, and the scoped sections are green; 1 note.

- **Stance**: adversarial; the branch rewrites card frontmatter (the sibling card's `union_labels` reader)
- **Round**: 1
- **Card**: [The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8)
- **Branch**: `fix-labels` at `face3ebf` (this card ends at `0b6b0a9f`)

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh:363 @ face3ebf` "Both parts are needed: trap '' PIPE keeps a broken pipe from killing the shell": measured on `/bin/bash` 3.2, `side_note` without `trap '' PIPE` still leaves stdout as the path alone under a dead pipe and `2>&-` (the subshell dies of SIGPIPE, `|| true` absorbs it). The trap is harmless, but the comment overstates it and no case would catch its removal. Reword to "belt and braces", or leave it.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/88b8773a-0af9-4e94-9d17-b86e1ffab8df/blob.md).

- **Own run**: fail-before in the scratch tree at the merge-base with the branch smoke, `start_card` 12b and `board_writes` red on the 10 paths of [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8/7dd17529-4d16-46b7-bfba-85f1a0d2deb7): reproduced.
- **Own run**: on the branch, `--only label_kinds,filing_defaults,board_writes`: 68 passed over 3 sections; `check-refs` and `check-sizes` clean.
- **Not run**: the full smoke (the lead's).
- **Hypotheses**: 9 of 11 held as no-defect, across both cards on the branch.
