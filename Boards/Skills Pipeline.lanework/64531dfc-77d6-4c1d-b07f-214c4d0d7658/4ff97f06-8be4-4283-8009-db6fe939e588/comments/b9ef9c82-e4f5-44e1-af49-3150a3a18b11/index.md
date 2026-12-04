---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:09Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:07:09Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Shaped to the bar; recommendation Build.
Checked: with duplicated title and order lines read-board.sh prints and sorts by the first (parsed uses Doc.get, raw uses raw_lines); Doc.last exists and heal_stacks reads lane order through it. The duplicate board passes the validator. Which duplicate the app reads for a card's title or order is not stated in HEAL.md or the guide, so last-wins is the healer's reading carried over, not confirmed.
Changed: scope now includes the three order reads in arm-pass.sh (via a new fm_last in lib.sh), because read-board and arm-pass agree on first-wins today and fixing only one would split them; the old risk note had that backwards. fm_title in aa1e1431 takes the first title: one condition to change there.
