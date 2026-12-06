---
schema: 1
kind: card
title: "A frontmatter rewrite turns a control-character escape into a space"
order: 2048
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T14:57:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:57:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The write path that compacts a frontmatter key rewrites a control-character escape: a value read as `"\u0000"` is written back as a space, so the character is lost. The fault is in `emit_str` in the port (`lanework/scripts/heal-board.py` and its `lib.sh` copy), not in the compaction guards of cards db6a9f7a and aef56b99.

Found by counsel on those two cards (read from a run on main, not yet reproduced as a smoke case).

**Fix**: reproduce with a red smoke case first; write the escape back as read (or hide the key like the other unreadable shapes); check the same rule in the board's own healer before choosing.
