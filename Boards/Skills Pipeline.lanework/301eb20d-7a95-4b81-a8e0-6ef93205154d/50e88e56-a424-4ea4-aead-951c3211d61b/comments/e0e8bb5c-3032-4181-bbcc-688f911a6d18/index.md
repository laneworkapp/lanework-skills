---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:47:46Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:47:46Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaping record**: body rewritten to the board bar; recommendation Fold into the joiner card.

- **Checked**: `doubtful_label()`, the skip in `convert()` and the `rules.md` row against main. Both faults reproduce on a throwaway board: a 35-character precomposed label plus two real options skips; a lone doubtful line converts as a no-options ask.
- **Wrong in the body**: the proposed trigger (Cf, Sk, So, regional indicator) is too narrow. Swift `String.count` shows Hangul jamo, a consonant plus virama plus consonant, Thai and Lao sara am and U+FF9E, U+FF9F also cluster. The body lists them; regional indicators are So already.
- **Measured**: a prototype with the wider test, 50 existing fixtures plus 6 new ones: only the precomposed case differs on main; the three skip controls (Hangul, conjunct, flags) keep skipping.
- **Overlap**: the joiner card (same functions, shared `extends()`); README size rows are one edit for both.
