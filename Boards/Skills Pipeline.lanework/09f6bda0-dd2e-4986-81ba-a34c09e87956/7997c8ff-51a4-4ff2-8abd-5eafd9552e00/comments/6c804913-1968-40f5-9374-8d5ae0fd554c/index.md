---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:15:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:15:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Fixed: both blocking findings, in one commit `38a3c103` on top of `74a8b137`; the two scenarios now reach one next step each.**

- **Blocking 1** (`sweep.md`, unfolded-answer exception): it holds only while `modified.at` is not later than the answer's `created.at`. Later → a later owner write → Shaping to advance. Timing unreadable → fold, then report, no move. Docs § Shaping says an edit after an answer is reshaped, not moved.
- **Blocking 2** (`sweep.md`, anchor): a hand-back is the closing record of `shaper.md` § 5, whatever its stamp name. No hand-back record on the thread → Not shown unmoved → report; no reshape, check, fold or move. Docs say the same.
- **Still a limit**: the same session re-staking a bounced card and dying before its START (review Note 1). The fix does not touch it.
- **Evidence**: [the two scenario walks](attachments/5cd28b78-fd23-41ee-b86d-33fa15b809cb/blob.md) and [the updated walks](attachments/dabfded5-0a44-4045-ae9b-1678f39904a4/blob.md), REASONED from the committed text. `tests/check-sizes.sh` 68 rows, 0 wrong; `tests/check-refs.sh` 324 references, 0 missing; `tests/scope.sh --check` exit 0. Smoke at `38a3c103`: [187 passed](attachments/2262f430-8061-4ed9-9288-5bfa1baff569/blob.txt), sections as `tests/scope.sh main` names them.
- **Attached**: the walks, the smoke output.
