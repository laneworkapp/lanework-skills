---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:04:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:04:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan (fixer)**: third of three commits on `card/migrate-labels`, built on `extends()` from [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8); [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027) lands first.

- **Test first**: fixtures `label_precomposed_long` (converts with B and C), `label_one_doubtful` (no-options ask, line stays), and skip controls `label_hangul_long`, `label_conjunct_long`, `label_flags_long` (`skip` = `may have counted differently`).
- **Fail-before**: `--only migrate` at the second commit; expected: `label_precomposed_long` stops at `not its after.md` (main skips it); the other four pass as controls, checked one by one.
- **Fix**: `inexact(label)` per the body, called from `doubtful_label()`; the `rules.md` row states both conditions; README sizes re-measured once more.
