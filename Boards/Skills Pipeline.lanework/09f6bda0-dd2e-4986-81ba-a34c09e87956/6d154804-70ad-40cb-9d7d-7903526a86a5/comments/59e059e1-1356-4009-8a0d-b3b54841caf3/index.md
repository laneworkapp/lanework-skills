---
schema: 1
kind: comment
created:  {at: 2026-12-02T12:34:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:34:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 1 is on branch `fm-value-bom` in commit `a74b3d31`, not merged.

- **Built**: `fm_value` in `lanework/scripts/lib.sh` drops a leading byte-order mark inside its existing awk, so no extra process per call. `frontmatter_of` had the same gap and got the same one-clause fix. One new smoke case in the founding section: a marked card and a marked lane give the same title, order and `lane_by_title` result as unmarked ones, under the C locale and under `en_US.UTF-8`.
- **Other readers in `lib.sh`**: five more checked (two unanchored `head -1` greps, one that already strips the mark with `perl`, one that skips line 1, the `read -r` list loops). None has the gap.
- **Evidence**: the new case fails on the old `lib.sh` (`smoke: failed in section founding`) and passes with the fix. `smoke: 23 passed (sections: static, founding, headers, usage_guard)`.
- **Timing**: `read-board.sh` on a scratch board with 200 extra cards, best of 3, two alternating rounds: 1.302 s and 1.233 s before, 1.249 s and 1.322 s after. Within noise.
- **Not run**: the full smoke.

Next: an independent review.
