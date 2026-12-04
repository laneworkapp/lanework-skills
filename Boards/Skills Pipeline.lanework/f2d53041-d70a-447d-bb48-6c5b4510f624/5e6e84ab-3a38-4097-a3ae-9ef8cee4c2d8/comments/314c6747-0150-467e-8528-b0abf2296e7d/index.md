---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:47:44Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:47:44Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaping record**: body rewritten to the board bar; recommendation Build, with the next card folded in.

- **Checked**: `joins_first()`, `label_len()` and the key check against main; the repro (tag character, U+FF9E, U+0E33 each convert with three options on a throwaway board); Swift `String.count` for each extender.
- **Wrong in the body**: the verification said the file stays untouched with a skip line, but the exact-range fix makes the tagged line no option and the comment converts with the other options, as `label_lead_mark` does. U+0EB3 was missing from the list.
- **Measured**: a prototype in a scratch copy of the skills, 50 existing fixtures plus 3 new: main differs on all 3 new, the prototype passes all but `label_zwj`, whose skip reason becomes `ask-label-invalid` (still untouched).
- **Overlap**: folds with the precomposed-label card (same functions, shared helper); the cat usage card goes first in the same pass.
