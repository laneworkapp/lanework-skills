---
schema: 1
kind: card
title: "A unicode escape with a sign, a blank or an underscore is read as a character"
order: 5120
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T15:10:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:10:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`read_double` in `lanework/scripts/heal-board.py` (and its copy used by the write path) reads a `\u` escape with Python's `int(x, 16)`, which accepts `\u+041`, `\u 41a` and `\u1_23`. libyaml refuses all three, so a key holding one is written with a changed character (`["A"]`) and no error.

Found by the shaper of cards db6a9f7a and aef56b99, which keep `heal-board.py` out of their build. A guard in `lib.sh` that hides a key with a `\u` not followed by exactly four hex digits would need no edit to `heal-board.py`; the heal's own reader needs the strict read as well.

**Fix**: red cases for the three shapes first; choose between the strict read in `read_double` (a hand port of the board's own healer, so check the board's healer first) and the guard; the other readers of `\u` escapes get the same check.
