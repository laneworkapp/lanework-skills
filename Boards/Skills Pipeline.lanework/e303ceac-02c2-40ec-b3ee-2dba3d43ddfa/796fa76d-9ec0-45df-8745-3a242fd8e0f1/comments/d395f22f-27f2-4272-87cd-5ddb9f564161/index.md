---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:52:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:52:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: build the approved card on branch `fix-wrong-key`, cut from land-3's tip, per the counsel plan fb79e60d: the cut-short comment guard in lib.sh, red cases first.**

- **Scope**: `skills/lanework/scripts/lib.sh` only for the code; red-first cases in `sec_lease`, `sec_filing_defaults` and `sec_board_writes`; docs only where a page names the old behavior. No `modified`/`claimed` guard cases (restamp covers them); no `sec_merge` rows.
- **Verify**: `tests/smoke.sh --only static,lease,filing_defaults,board_writes,label_kinds,compact_form,plan,discovery,headers`; fail-before on the red commit; the full run is owed on the landing branch.
- **Where**: worktree `.claude/worktrees/fix-wrong-key`, branch `fix-wrong-key` cut from land-3 (restamp + merge reader unlanded); lands after land-3, then rebases onto main and takes its own full run.
