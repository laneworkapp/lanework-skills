---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:55:34Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:55:34Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (fixer, commit 2 of 4): in read-board.sh, after the not-a-board check, check command -v python3 and that heal-board.py beside lib.sh is readable; on a miss one stderr line, nothing on stdout, exit 2; header exit line updated. Two cases in sec_arm_pass beside the other read-board cases: python3 hidden (PATH of links to the needed tools) and heal-board.py missing (copy of read-board.sh and lib.sh into a fresh dir). Written first, run against the unchanged script for FAIL-BEFORE (expect 127 and exit 1 with a traceback), then the fix. Section run scoped: --only arm_pass.
