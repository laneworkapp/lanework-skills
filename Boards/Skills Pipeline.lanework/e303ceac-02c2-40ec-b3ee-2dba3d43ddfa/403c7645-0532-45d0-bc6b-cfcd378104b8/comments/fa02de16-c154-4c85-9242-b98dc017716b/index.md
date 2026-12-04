---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:55:35Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:55:35Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (fixer, commit 3 of 4): in skills/heal/scripts/heal-descriptors.py, Document.title returns None for a value starting with #, and the lane loop in find_changes adds one info line when a plain title carries a space-hash comment (not a change, so digest and --apply are unchanged). Two cases in sec_lane_actors, as one contiguous block: a Proposed lane titled with a trailing comment and emptied body (info line present, title line byte-identical after --apply), and an extra lane with title # only (not named in the outside-the-set line). Run first against the unchanged script for FAIL-BEFORE. heal-board.py is not touched. Markdown under skills/ is unchanged, so the README counts stay.
