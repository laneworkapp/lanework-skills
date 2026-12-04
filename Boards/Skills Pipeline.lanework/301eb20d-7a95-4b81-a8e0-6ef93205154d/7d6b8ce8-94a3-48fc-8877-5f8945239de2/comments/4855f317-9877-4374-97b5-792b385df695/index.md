---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:03:24Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:03:24Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Checked the card against main. The claim that `heal` is only covered by the first date holds, but the date is wrong for it (descriptors.md changed 2026-12-03), and the same is true of eight of nine skills in the sentence.
Measured: compared each skill's last commit that changed a counted file's `wc -w` with the README sentence. Only `discovery` is right. Nothing checks the sentence; `tests/check-sizes.sh` reads table rows only (run: 61 rows, 0 wrong) and runs in `sec_label_kinds`.
Changed the body: the proposal is now to drop the date list and name the check, not to add `heal`, with the per-skill table as evidence. Dropped the line-number citations. Recommendation: Build.
