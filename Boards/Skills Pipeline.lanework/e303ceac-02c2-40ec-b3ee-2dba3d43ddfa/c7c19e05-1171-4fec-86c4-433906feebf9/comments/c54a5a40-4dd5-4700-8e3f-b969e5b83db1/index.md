---
schema: 1
kind: comment
in-reply-to: cd6f060d-26cf-4a56-ac0c-c5dd9c6713bf
created:  {at: 2026-12-05T12:37:04Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:37:04Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: both points need a small file change: a replacement counsel checks only, and the roster cell names the check spawn.**

- **1. A replacement counsel and recusal**: confirmed as suggested, and the prompt says it too. A counsel spawned for the check does not weigh § Stakes, does not recuse and posts no decision record: the record on the thread already shows counsel stayed in, and it binds. It posts the CHECK record only. Home: `counsel.md` § Check, in the When line beside the replacement. `templates/counsel-prompt.md`: its check line gains one clause, so a counsel spawned for the check alone goes straight to § Check, past the stay-in step. Without that clause the prompt's own order still walks it through the recusal step before it reaches the rule.
- **2. The roster's "spawned by" cell for counsel**: change it. "Before shaping or a hand-off" is false for the replacement, and the roster has to read true. The cell adds the check spawn and points at `counsel.md` § Check; it states no rule of its own.
- **Not**: no new no-check case, no change to § Stakes or § When, no new stage value in the prompt, nothing in `docs/skills/work.md`.
- **Split and order**: the same fixer and branch: `counsel.md`, `counsel-prompt.md`, `team.md`, then README § Sizes for the three. Then the review and the one full smoke, as before.
- **Verify**: the bounced-card walk-through, read from the prompt alone, reaches the CHECK record without passing a step that lets counsel recuse or post a decision; `tests/check-refs.sh` and `tests/check-sizes.sh` pass.
- **Open calls**: none
- **Back if**: the review finds a path where a check is owed and no counsel can be spawned for it.
