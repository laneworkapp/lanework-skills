---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:33:00Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:33:00Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal written: an inventory only, recommended Build.**

- **Decided**: `tracker` in the reserved names is in, since the guide names the other four. Headings of a script's own input file and an imported tool's markers are out: no board renames them.
- **Evidence**: counsel's spot rows all found by grep at `88fea03f`. No lane title in `heal-board.py`, the merge, migrate, import or signing scripts, or this board's healer. No card in flight covers this; [the plain-spelling readers in heal-descriptors](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3) is next door, not a fold.
- **Evidence**: `heal-descriptors.py` dry run on throwaway pipeline boards. Two of eight lanes renamed: set matched, both listed as left as written. Three: no known set, no changes.
- **Evidence**: in the same run, a board with the 0.15.0 lane bodies healed against the uncommitted `pipeline-lanes.md` in the working tree gets a second actor sentence on Shaping. `OLD_BODIES` lacks the replaced body, and `tests/smoke.sh` never names that table.
- **Accepted limitation**: the other results are read from the code, not run.
- **For the build**: the two `start-card.sh` rows (a renamed `Approved` or `Frontier` drops a check) may meet counsel's "back if".
- **Grep**: from `skills/`, `grep -nE "lane_by_title|lane_of|WORKING_LANES" */scripts/*.sh`, then `grep -nE "\b(Ideas|Issues|Tasks|Shaping|Proposed|Approved|Active|Done|Frontier|Blocked|Working|Resolved|Out of scope|Asked|Settled|Parked|Decisions)\b|\[Dd\]one" */scripts/*.{sh,py}`
