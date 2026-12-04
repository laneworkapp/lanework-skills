---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:19:02Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:19:02Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence, commit 66cdd071 (shared with card fe5f4c27). Item 2 gains: A lane's own index.md is not such a change: item 9 reads it. A card inside the lane stays skipped. Nothing renumbered. Measured: tests/check-sizes.sh RED after the events.md edit, before the README (events.md: README says 657, wc -w says 688; 61 rows, 1 wrong); README updated (events.md row 688, watch total and summary row 2,461 to 2,492); GREEN: 61 rows, 0 wrong. tests/check-refs.sh 285 references, 0 missing (284 before: the new lease citation). Scoped smoke: arm_pass and label_kinds 68 passed (label_kinds runs check-sizes), lane_actors 26 passed (reads events items 4 to 6 by number). Raw: c56-sizes-red.txt, c56-green.txt, c56-smoke.txt, c56-lane_actors.txt.
