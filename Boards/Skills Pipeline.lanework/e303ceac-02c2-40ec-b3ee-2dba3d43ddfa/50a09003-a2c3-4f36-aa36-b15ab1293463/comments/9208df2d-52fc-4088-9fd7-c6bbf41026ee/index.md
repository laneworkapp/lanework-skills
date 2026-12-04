---
schema: 1
kind: comment
created:  {at: 2026-12-04T04:28:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T04:28:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence: item 9 built on `card/watch-item9` at 2497a0f6**

- **FAIL-BEFORE**: at base f4892637, `grep -c '^9\. \*\*Sheet' events.md` = 0 (rule absent). The new smoke case passes there too (documents existing behaviour; not red). Raw: `before.log`, `--only watch`: 11 passed.
- **PASS-AFTER**: same grep = 1. `--only watch`: 11 passed (watch section, case 11 is new). `check-refs.sh`: 283 references, 0 missing. `check-sizes.sh`: 61 rows, 0 wrong (events 556 to 657, arming 987 to 993, watch total 2,346 to 2,453). Raw: `after.log`.
- **Not run**: full smoke (the lead's gate). No script change; no guide version string in the item.
