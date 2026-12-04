---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:14:45Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:14:45Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence (fixer)**: built as commit `71e516ee` on `card/migrate-labels`, on `extends()` from [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8) (`45512241`), after [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027) (`910a9a74`).

- **Change**: `inexact(label)` as the body lists (non-ASCII in Cc, Cf, Co, Cs, Cn, Sk, So; `combining == 9`; the three Hangul jamo blocks; `extends()`); `doubtful_label()` requires it. The `rules.md` row states both conditions and the lone-line case. README `migrate` rows: `rules.md` 1,233, total 1,725.
- **Fixtures**: `label_precomposed_long` (35 code points, U+00E9 twice; converts with B and C), `label_one_doubtful` (A + 25 x U+1F600; no-options ask, line stays), skip controls `label_hangul_long`, `label_conjunct_long`, `label_flags_long` (`skip` = `may have counted differently`).
- **Fail-before** (measured, at `45512241` and again at main `49d97cc7`): only `label_precomposed_long` differs (main skips it); the other four already pass. `--only migrate` stops at `migrate case label_precomposed_long: not its after.md` with a diff.
- **Pass-after** (measured): `label_precomposed_long` converts with 2 options; the three controls and `label_zwj` still skip, untouched; `smoke: 13 passed (sections: migrate)` over 58 fixtures; converted comments 25 to 27.
- **Swift check** (measured, `String.count`): precomposed 35, Hangul 11 of 31 code points, conjunct 13 of 37, flags 14 of 27, so each control's label was an option to the old app and its skip is warranted.
- `check-sizes.sh`: 61 rows, 0 wrong; `check-refs.sh`: 285, 0 missing.
