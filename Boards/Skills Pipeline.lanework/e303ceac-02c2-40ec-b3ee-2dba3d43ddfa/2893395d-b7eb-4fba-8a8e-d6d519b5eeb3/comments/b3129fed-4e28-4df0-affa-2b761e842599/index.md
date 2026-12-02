---
schema: 1
kind: comment
created:  {at: 2026-12-02T11:49:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T11:49:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. The fix is on `main` in commits `4cf0ecad` and `d108be96`.

- **Built**: `watch/scripts/arm-pass.sh` drops a leading byte-order mark before it parses a comment and before it checks a card for `waiting`. One new smoke case covers a marked ask, the same ask unmarked, a marked card with `waiting` and a marked owner comment, in a UTF-8 shell and under the C locale.
- **Reviewed**: approved in round 1. Round 2 tightened one test assertion the reviewer named and was read by the lead, not re-reviewed.
- **Evidence**: full smoke on merged `main`, six parallel groups, all exit 0, 503 passed. The reviewer ran two throwaway boards of 48 cases, one with 44 marked files: the marked board prints what the unmarked one prints, 0 differences.
- **Known, not changed**: the arm pass now needs `perl`, as `lanework/scripts/lib.sh` already does. The same gap in `fm_value` is filed as [A card or lane file that starts with a byte-order mark reads with no title and no order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d154804-70ad-40cb-9d7d-7903526a86a5).

Changelog: Watch now reads comment and card files that start with a byte-order mark the same as files without one, so asks are no longer missed.
