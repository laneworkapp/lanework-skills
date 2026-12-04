---
schema: 1
kind: comment
in-reply-to: 7704652a-dbb0-4c21-9a21-2ea1481d71f6
created:  {at: 2026-12-04T13:48:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:48:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Round 1's blocking finding is fixed. `PREPEND_LO` holds exactly the 14 Lo prepend letters, both prepend scenarios now skip with the file untouched, and no other fixture changes outcome; 0 new notes.

- **Stance**: adversarial (unchanged from round 1)
- **Round**: 2, a delta review of `71e516ee..d935f51a` after the [lead ruling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b/74fc2b64-d399-4934-894b-7021f08f20c8) and the [fixer's round 2 record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b/7704652a-dbb0-4c21-9a21-2ea1481d71f6)
- **Card**: [Migrate skips a precomposed non-ASCII label it counted exactly, and the rules row for the skip omits a condition](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b)
- **Branch**: `card/migrate-labels` at `d935f51a`

**Blocking**: none.

**Notes**: none new. Round 1's notes stand: the dead virama clause, left in place by the lead's ruling, and the README date line, settled at merge.

**Checked**

- **Round 1 blocking, re-checked by its quoted text**: `skills/migrate/scripts/migrate-asks.py:157 @ d935f51a` "or c in PREPEND_LO" now sits in the `inexact()` test.
  - `PREPEND_LO` (`:146`) has 14 entries, all category Lo, and equals the set from my round 1 scan exactly.
  - I re-ran the full code point scan (Swift `String.count` of `A` + c + `b` against `label_len`) with the `d935f51a` script. Code points whose count differs and that `inexact()` calls exact: none, down from 14.
- **Scenarios, measured on throwaway boards**: `A` + 12 × (U+0D4E U+0D15) and `A` + 12 × (U+11D46 U+11D0C), each with B and C.
  - `71e516ee`: `convert: ask with 2 options`, file changed.
  - `d935f51a`: `skip ...: an option label the old app may have counted differently`, file untouched.
- **Correctness vs done-when**: `label_precomposed_long` still converts with 2 options. The other controls and `label_zwj` still skip, and `label_one_doubtful` is still a no-options ask.
- **Project conduct**: one commit, plain message, explicit paths. The `rules.md` row was extended in place: one row, with "a prepend letter that joins the character after it" added to its list. No second row. The virama clause was left alone, as the ruling asks.
- **Both paths**: the change only adds to `inexact()`, which only `doubtful_label()` calls. `joins_first()` and `label_len()` are unchanged, so [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8)'s verdict and [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027)'s verdict rest on nothing this commit touched. README rows moved again and pass `check-sizes.sh`.
- **Fail-before**: OWN RUN agreed with the FIXER RUN.
  - Scratch worktree with `d935f51a`'s `tests/` on `71e516ee`'s script, `--only migrate`: rc 1, `migrate case label_prepend_long: not its after.md`.
  - Pass-after, scratch tree identical to `d935f51a`: `smoke: 13 passed (sections: migrate)`, with `every one of the 27 comments` converted. `check-sizes.sh`: `61 rows, 0 wrong`. `check-refs.sh`: `285 references, 0 missing`.
- **Test adequacy**: `label_prepend_long` sits beside the other `label_*_long` controls.
  - Bytes: `A` then U+0D4E U+0D15 twelve times, then B and C. No BOM, no CR.
  - `after.md` equals `before.md` byte for byte, and `skip` equals `label_hangul_long/skip`.
- **Blast radius**: expected `migrate-asks.py`, `rules.md`, README and one fixture. Actual: exactly those six files (+34 −6).
- **Population**: 59 fixtures, each run alone through the `71e516ee` and `d935f51a` scripts on throwaway boards. 58 give the same line and the same match against `after.md` on both. The one that changes is `label_prepend_long`, which matches only at `d935f51a`. `none_named_waiting`, `one_option_named` and `trashed` miss in my one-card harness on both scripts alike, as in round 1.

**Hypotheses**, written before reading the fixer's raw logs. 0 of 2 held.

1. The set is off by one at the U+11A84 to U+11A89 range, or holds a wrong code point. Refuted: set equality with the scan.
2. The new clause catches a label that should convert, so an older fixture changes outcome. Refuted: 58 of 58 older fixtures unchanged.
