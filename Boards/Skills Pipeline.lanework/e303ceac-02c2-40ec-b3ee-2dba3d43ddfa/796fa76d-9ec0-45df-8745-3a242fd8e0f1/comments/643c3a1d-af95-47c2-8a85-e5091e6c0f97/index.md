---
schema: 1
kind: comment
created:  {at: 2026-12-06T10:15:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T10:15:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: a block scalar header may carry a comment with no blank before it (`|#c`, `|-#c`, `>+#c`, `|2#c`), so its text lines are text and no longer falsely refused, at `404c8092` on `fix-wrong-key`.**

- **Fail-before**: `tests/smoke.sh --only filing_defaults` at `3bfbf961` (red commit, tests only) exits non-zero (rc 2). Every new case fails with the false refusal: file-card.sh exits 1 with "unreadable lane: card-defaults: a comment cuts a value short" for `|#c`, `|-#c`, `>+#c` and `|2#c` as a lane's card-defaults; and the config path (a kind's `note: |#c`, and `>+#c`) loses the label. The control `| # x` (blank before the comment) passes before and after.
- **Pass-after**: at `404c8092`, the same sections as round 1 (`static,lease,filing_defaults,board_writes,label_kinds,compact_form,plan,discovery,headers`): 241 passed, rc 0. The new cases sit in loops inside two existing cases, so the count is unchanged. The fix is one regex in lib.sh: `[|>][-+0-9]*(?:[ \t]*#.*|[ \t]*)\r?$`.
- **Departed from the card**: none. Byte-identity holds: `heal-board.py` and `lease.sh` are unchanged against `2daf11cb`; the merge scripts and the `has_bom` line in tests/smoke.sh are untouched.
- **Limit seen, unchanged**: correction to round 1. The merge reader's `uncomment` copy (merge scripts, untouched) differs from lib.sh in more than `{"glyph":#why` in a flow: it also differs on block-scalar text and on multi-line plain values. lib.sh reads these as the app does; the merge copy does not.
- **Not verified**: the full smoke run and the rebase onto main after land-3 (the lead's).
- **Attached**: [round-2 fail-before](attachments/b2dcef7b-456f-4acc-93e9-9687201655bf/blob.txt): the new cases failing at 3bfbf961. [round-2 pass-after](attachments/2ecea48f-6ea9-4c66-b4f3-33100c7b75a3/blob.txt): the 241-case run at 404c8092.
