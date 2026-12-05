---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:36:33Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:36:33Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The new comment-stripping reader gives the old value on every real card and keeps every comment once through repeated adds, and the hidden match is refused as specified; 1 note.

- **Stance**: adversarial; the change rewrites card frontmatter, and `union_labels` now reads `labels` with its own comment-stripping scanner
- **Round**: 1
- **Card**: [label-card drops a comment inside a block labels list, and a case-only match adds nothing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f)
- **Branch**: `fix-labels` at `face3ebf`

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh:461 @ face3ebf` "elif c == \"#\" and (i == 0 or line[i - 1] in \" \\t\"):": an unquoted ` #` inside a flow entry (`- {text: a #b, kind: ...}`) is cut as a comment, so `hb.block` raises and `label-card.sh` prints a raw Python traceback (`heal_board.ParseError`), exit 1, nothing written. The board's validator also rejects such a card as unparseable YAML, so no data is at risk and the merge-base did worse on the one-line form (garbage written after `labels:` on a board with no validator). Only the message is wrong: catch `ParseError` and `die` with the card named.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/a49246e2-bc7d-49af-bcf0-5dba584d2c74/blob.md).

- **Own run**: fail-before in the scratch tree with `0b6b0a9f`'s scripts and the branch smoke: 5 comments lost, the multi-line flow list exit 1, 6 refusal cases exit 0, as [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f/6b6ba283-e8a6-4dd2-8a42-9fa1c0777bdc) says: reproduced.
- **Own run**: on the branch, `--only label_kinds,filing_defaults,board_writes` (the first two not run by the fixer): 68 passed over 3 sections.
- **Own run**: the new reader against `doc.get` on 2,065 of 2,065 cards with `labels` in this repo's and sibling repos' boards and the test fixtures, read-only: 0 differences (none had a comment), with a positive control that differs.
- **Own run**: a throwaway board with a copied `.schema`, a commented block list, four adds: each comment once, under `labels:` in order, validator exit 0, both healers 0 repairs.
- **Not run**: `discovery`, `plan`, `compact_form`, `heal_board`, which reach `union_labels` through the filing scripts; the full smoke (the lead's).
- **Hypotheses**: 9 of 11 held as no-defect, across both cards on the branch.
