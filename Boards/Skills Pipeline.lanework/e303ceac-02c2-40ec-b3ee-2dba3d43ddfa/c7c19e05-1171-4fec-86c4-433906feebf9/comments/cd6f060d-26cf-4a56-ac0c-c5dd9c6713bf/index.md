---
schema: 1
kind: comment
in-reply-to: 85e191ac-3b13-452f-8cae-7a2d016c58ce
created:  {at: 2026-12-05T12:36:26Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T12:36:26Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Counsel's five rulings are applied on branch `roles` at `15c5388`; scoped checks are green, and the new walk-through leaves one point for review.**

- **Applied**: the shaper's "lives until" cell, the new-counsel fallback in `counsel.md` § Check, the Short form's last sentence, the override clause removed, the docs clause, README sizes recounted. The step 3 edit stays.
- **Evidence**: reference check 309 references, 0 missing; size check 65 rows, 0 wrong; smoke `static,versions` 11 passed. Full smoke not run.
- **Greps**: `lead/fixer cycle` in `writing.md` and `overrides` in `farmed-prompt.md` print nothing. Under `skills/`: 0 added lines with the link scheme or a card id, 0 card ids, 44 older format lines. `proposal reviewer` prints nothing.
- **Walk-through, recusal** (reasoned): consult recuses, shaper hands back, no check, shaper ends at hand-back, session asks and moves. Each step has an owning file.
- **Walk-through, bounced card** (reasoned): consult skipped, shaper hands back, new counsel checks, change round, second check, counsel stops. Each step has an owning file.
- **Left for review**: the new counsel gets `counsel-prompt.md`, which still says to decide whether to stay in and to post a decision record. Nothing says what follows if it recuses the check. Not changed: outside the ruling.
- **Left for review**: the roster says counsel is spawned "before shaping or a hand-off"; the replacement is spawned after the hand-back, as `counsel.md` § Check says.
