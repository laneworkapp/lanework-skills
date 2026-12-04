---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:28:02Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:28:02Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence: `by_kind` in lib.sh; both scripts read the three shapes as the person in C and UTF-8**

- **Fail-before** (measured, cases commit `764d7369` on base `1273b9bc`): `--only lint_waiting` → 6 passed, then `lint-waiting-clears under LC_ALL=C, answer [... kind: human # me]`: got `NO-QUOTE c…01 a…01` beside the sentinel. `--only arm_pass` → 49 passed, then `arm-pass.sh under LC_ALL=C, answer [... kind: human # me]: want comment and no unmarked`, got `unmarked`.
- **Per-shape probe at the base** (measured, lint, 10 shapes × 2 locales): `# me`, `v2:` after kind (both orders) → `NO-QUOTE` in both locales; quoted no-break space, leading U+3000, trailing U+202F → `NO-QUOTE` under C, person under UTF-8; `human#me` and half a no-break space → `NO-QUOTE`, and under UTF-8 awk also printed `towc: multibyte conversion failure` on the half sequence. After: the 7 owner shapes silent in both locales, the 3 others `NO-QUOTE` in both.
- **Fix** (`9a80de5c`): `BY_KIND_AWK` in `skills/lanework/scripts/lib.sh`; `comment_row()` and `row()`'s `flush()` call `by_kind` under `LC_ALL=C`; both headers name the comment cut, the next-key cut and the Unicode spaces.
- **Trim list** (measured): each of the 19 code points trimmed on both sides; U+200B and U+FEFF (not White_Space) kept. The list equals Python's `str.isspace()` set above U+007F.
- **Pass-after** (measured): `--only lint_waiting` 24 passed; `--only arm_pass` 50 passed; `--only static` 6 passed. The existing kind loops pass unchanged.
- Raw runs: before-lint, before-arm, probe-before, probe-after, after-lint, after-arm, after-static, kept off the board by the fixer.
