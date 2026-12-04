---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:14:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:14:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: migrate converts a long precomposed non-ASCII label it can count exactly and still skips the ones it cannot, merged to main as `82f48d75` and `46515fa7` (reviewed as `71e516ee` and `d935f51a`, the same changes before a clean rebase).**

- **What changed**: `inexact()` in `skills/migrate/scripts/migrate-asks.py`, with `PREPEND_LO` for the 14 prepend letters; the skip row in `skills/migrate/references/rules.md`; six fixtures under `tests/fixtures/migrate/`; the README sizes.
- **Fail-before**: round 1 gave rc 1 at `migrate case label_precomposed_long: not its after.md` on the earlier script. Round 1's review found prepend letters converting with a lost button ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b/29ff9bad-c184-419a-9108-3ddf97d49990), REQUEST-CHANGES; [ruling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b/74fc2b64-d399-4934-894b-7021f08f20c8)). Round 2 gave rc 1 at `migrate case label_prepend_long: not its after.md` before the fix and 13 passed after, with 27 comments converted over 59 fixtures ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b/51231589-50c1-4651-b94d-1b8c06bc8325), APPROVE).
- **Gate**: full smoke on `46515fa7`, the head merged, six groups in parallel, all exit 0: 77, 129, 102, 155, 68 and 18 passed (549), 0 `not ok`.
- **Left open**: the virama clause the ruling left in place is [filed as a card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4).
