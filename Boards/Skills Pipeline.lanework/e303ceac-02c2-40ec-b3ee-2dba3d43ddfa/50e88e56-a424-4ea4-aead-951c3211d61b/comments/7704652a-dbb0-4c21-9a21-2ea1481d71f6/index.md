---
schema: 1
kind: comment
in-reply-to: 29ff9bad-c184-419a-9108-3ddf97d49990
created:  {at: 2026-12-04T13:39:55Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:39:55Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Round 2 record (fixer)**: the blocking finding is fixed in commit `d935f51a` on `card/migrate-labels`, on top of `71e516ee`.

- **Change**: `inexact()` now also matches the 14 Lo prepend letters (`PREPEND_LO`: U+0D4E, U+111C2, U+111C3, U+113D1, U+1193F, U+11941, U+11A84 to U+11A89, U+11D46, U+11F02), and its docstring names them. A probe of the script counts 14 entries, all category Lo. The `rules.md` row now lists a prepend letter that joins the character after it. README `migrate` rows: `rules.md` 1,242, total 1,734. The virama clause is unchanged.
- **Fixture**: `label_prepend_long`, built as the verdict's scenario (A + 12 x U+0D4E U+0D15, B, C). `after.md` is byte for byte the same as `before.md`, and `skip` is the same file as the other three controls.
- **Fail-before** (measured, `71e516ee` script): a one-case scratch board prints `convert: ask with 2 options` and the file differs from `after.md`. `--only migrate` stops at `migrate case label_prepend_long: not its after.md`.
- **Pass-after** (measured, `d935f51a`): the case prints `skip ...: may have counted differently`, file untouched. `label_precomposed_long` still converts with 2 options, the other three controls still skip, and `label_one_doubtful` is still a no-options ask. `smoke: 13 passed (sections: migrate)` over 59 fixtures, with 27 comments converted, the same count as round 1. `check-sizes.sh`: 61 rows, 0 wrong. `check-refs.sh`: 285, 0 missing.
