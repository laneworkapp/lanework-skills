---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:58:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T10:58:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: build the approved card on branch `fix-hidden-keys`, per counsel's plan 476e087d: the compaction guard in lib.sh, with the proof that no key compacting today is hidden.**

- **Scope**: `skills/lanework/scripts/lib.sh` between `frontmatter_of` and the `union_labels` block only; the `compact_fm` row of `docs/scripts/lanework.md`; one contiguous block at the tail of `sec_lease` in `tests/smoke.sh` (lease cases, the `found-board.sh --index` case, pins). No `heal-board.py`, `lease.sh`, `found-board.sh` or `union_labels` edits.
- **Verify**: red cases in their own commit, then `tests/smoke.sh --only static,lease,compact_form,filing_defaults,board_writes,founding,label_kinds,headers`; the guard reports which of the five tests fired; three base-versus-branch comparisons with seeded controls, outputs attached to the evidence record (harness not committed); the full run is owed on the landing branch.
- **Where**: worktree `.claude/worktrees/fix-hidden-keys`, branch `fix-hidden-keys` off main 1457fde0; adversarial review (opus); never beside 7659d3f3 or 686550c2.
