---
schema: 1
kind: card
title: "A smoke check in board_writes never runs: has_bom is called where lib.sh is not loaded"
order: 7168
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T09:59:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:59:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
In `tests/smoke.sh`, `sec_board_writes` calls `has_bom` where `lib.sh` is not loaded, so a smoke run prints `has_bom: command not found` twice. The call exits 127, the `&&` skips what follows, and the check "heal-board.py --apply left the mark" never runs: a false green. It hides no real failure today, because the next line's `move-card.sh` refuses a card that still carries its mark.

**Fix**: call it as `bomlib has_bom` (the helper the neighbouring cases use), and make sure the check runs and can fail. Came in with commit ef68470e.

**Found by**: the adversarial reviewer of card 796fa76d, measured at the merge-base.
