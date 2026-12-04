---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:14:45Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:14:45Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence (fixer)**: built as commit `45512241` on `card/migrate-labels`, on [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027)'s `910a9a74`; [the precomposed-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b) builds on this one.

- **Change**: `extends(c)` exactly as the body lists (M, U+200C, U+200D, U+FF9E, U+FF9F, U+0E33, U+0EB3, U+1F3FB to U+1F3FF, U+E0020 to U+E007F); `joins_first()` tests the second code point with it, `label_len()` discounts what it accepts. `rules.md` bullet names the new code points. README `migrate` rows: `rules.md` 1,145 to 1,178, total 1,637 to 1,670 (the next card moves them again).
- **Fixtures**: `label_tag` (A + U+E0041), `label_halfwidth` (A + U+FF9E), `label_sara_am` (A + U+0E33), written by python; `after.md` converts with B and C, the extended line stays.
- **Fail-before** (measured, unchanged script): one scratch board per case, all three print `ask with 3 options` and differ from `after.md`; `label_lead_mark` and `label_zwj` match as controls. `--only migrate` stops at `migrate case label_halfwidth: not its after.md` with a `cat -vet` diff.
- **Pass-after** (measured): the three print `ask with 2 options` and match; `smoke: 13 passed (sections: migrate)` over 53 fixtures; converted comments 22 to 25.
- **label_zwj** (measured, reproduces the body's claim): still skipped and untouched, reason now `the key would be malformed (ask-label-invalid)`; its `skip` file changed to `ask-label-invalid`.
- **Swift check** (measured, `String.count`): A + U+E0041, A + U+FF9E, A + U+0E33 each count 1, first not ASCII.
- `check-sizes.sh`: 61 rows, 0 wrong; `check-refs.sh`: 285, 0 missing; the script compiles. A probe of `joins_first('A'+c)`: true for each listed code point and range end, false for `-`, `.`, `b`, U+E001F, U+E0080.
