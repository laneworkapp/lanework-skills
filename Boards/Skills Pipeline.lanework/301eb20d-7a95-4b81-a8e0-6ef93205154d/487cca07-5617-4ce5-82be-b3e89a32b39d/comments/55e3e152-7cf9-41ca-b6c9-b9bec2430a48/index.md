---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: both scripts fail on retired keys the card already carried, and `move-card.sh` leaves the card moved.**

- **Evidence**: a throwaway board, one card with `author`, `iconColor`, `background` and `icon: hammer.fill`. The validator printed three DEPRECATED lines and exit 0 on the card as written. `move-card.sh` to Done: the same three lines, exit 1, card in Done. `label-card.sh`: the same lines, exit 1, card byte-identical.
- **Decided**: compare the validator's DEPRECATED lines before and after the write, pointers' numbers ignored, and fail only on new ones. Pre-existing ones become a note. `move-card.sh` refuses, before moving, a card that fails validation as read.
- **Rejected**: dropping the DEPRECATED check, because a retired spelling the script itself wrote must still fail.
