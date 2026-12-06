---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:25:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:25:57Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: remove the `combining(c) == 9` clause from `inexact()`; keep the virama named in its docstring as a case `extends()` covers.**

- **Approach**: delete the one clause in `skills/migrate/scripts/migrate-asks.py`. The docstring stops listing a virama as a test of its own and names it under what `extends()` accepts. Removal beats a kept clause with a comment: a test that cannot fire reads as a second guard, and the next reader must re-derive that it is not one.
- **Measured**: 69 code points have combining class 9 (Python 3.14, Unicode 16). `extends()` accepts all 69, and none is in `NOT_SPACING_MARKS`, the one carve-out from category M. On the system Python 3.9 (Unicode 13) 61 have it, all category M. A virama assigned later is Cn on older tables, which `inexact()` tests already.
- **Not**: no edit to the `rules.md` row. It lists a virama among the characters that cause the skip, and that stays true. No new fixture and no change to `label_conjunct_long`: behavior is unchanged. No README sizes edit unless `tests/check-sizes.sh` reports a row.
- **Split and order**: one worker, one commit. Depends on none of the five fixes in flight: none touches `skills/migrate/`.
- **Tier**: haiku
- **Review**: standard
- **Verify**: `tests/smoke.sh --only migrate` with no file under `tests/fixtures/migrate/` changed; `label_conjunct_long` (U+094D) still skips with `may have counted differently`. That case fails if a virama stops being covered.
- **Open calls**: none
- **Back if**: any fixture changes outcome; `extends()` or `NOT_SPACING_MARKS` has changed on main by build time; the diff reaches past `inexact()` and its docstring.
