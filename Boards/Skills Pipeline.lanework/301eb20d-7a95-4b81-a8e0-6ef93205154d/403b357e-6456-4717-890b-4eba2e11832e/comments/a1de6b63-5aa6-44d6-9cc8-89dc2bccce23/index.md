---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:06Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:07:06Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Shaped to the bar; recommendation Build.
Checked: both faults on a throwaway board. With python3 off the path read-board.sh exits 127 with bash's "command not found"; with lib.sh but no heal-board.py beside it, a traceback and exit 1 (the header's "not a board").
Changed: the body names the two guards, picks exit 2 (writes.md defines only 1, 2, 3, and arm-pass.sh already reads 2 as usage or setup) over a new code, and fixes the smoke repro (copy lib.sh too, or the failure is the earlier source line).
Overlap: none of the Approved cards touch the Python start; cf082d44 lists read-board.sh title_of as a strip_quotes caller, but that function is Python now.
