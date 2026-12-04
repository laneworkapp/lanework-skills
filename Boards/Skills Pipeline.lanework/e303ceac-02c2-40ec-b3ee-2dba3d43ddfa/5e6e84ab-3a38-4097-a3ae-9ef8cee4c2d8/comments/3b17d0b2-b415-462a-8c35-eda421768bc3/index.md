---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:14:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:14:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the migrate joiner test accepts tag characters, halfwidth voiced marks, sara am and emoji modifiers as well as combining marks, merged to main as `911c4508` (reviewed as `45512241`, the same change before a clean rebase).**

- **What changed**: `extends()` in `skills/migrate/scripts/migrate-asks.py`, used by `joins_first()`, `label_len()` and `inexact()`; the joiner bullet in `skills/migrate/references/rules.md`; fixtures `label_tag`, `label_halfwidth` and `label_sara_am`, and the `label_zwj` skip reason; the README sizes.
- **Fail-before**: the new fixtures on the unchanged script gave rc 1 at `migrate case label_halfwidth: not its after.md`; after: 13 passed with 25 comments converted ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8/ba05631a-6d9f-49de-a0fc-977373a632f2), APPROVE).
- **Gate**: full smoke on `46515fa7`, the head merged, six groups in parallel, all exit 0: 77, 129, 102, 155, 68 and 18 passed (549), 0 `not ok`.
- **Left open**: 31 spacing marks that `extends()` joins and the old app did not are [filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0). The README date line the review named no longer exists on main.
