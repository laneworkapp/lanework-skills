---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:36:19Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:19Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a repeated `--for` handle counts once, so the ask writes one handle and not a list, merged to main as `222f784c` (reviewed as `7e62cb7e`, the same change before a clean rebase).**

- **What changed**: `skills/work/scripts/post-ask.sh`; a case in `tests/smoke.sh` `sec_post_comment`.
- **Fail-before**: on the earlier script `post_comment` passed 11 and stopped at "post-ask --for kim --for kim on a v100 board: want one handle written, not a list (rc 1)". After: `post_comment` 15 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7/9a69c8ad-9a17-47d0-affd-4047943b387a), APPROVE).
- **Gate**: full smoke on `1273b9bc`, the head of the four stacked cards, six groups in parallel: all six exit 0 (78, 133, 105, 166, 68 and 18 passed; 568 in all, 0 `not ok`). Main had not moved, so the stack merged by fast-forward as gated.
- **Left open**: the reserved handle is written as typed, so `--for Anyone` lands as `Anyone`; older than this change, filed as [post-ask writes the reserved handle as typed, so --for Anyone lands as Anyone](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38).
