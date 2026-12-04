---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:31:42Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:31:42Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** `extends()` is the body's list exactly, the three new fixtures are red on main and green after in my own runs, and the 50 older fixtures keep their outcomes except the planned `label_zwj` reason; 2 notes.

- **Stance**: adversarial (the fixer ran at opus, and the change decides which old questions convert on users' boards)
- **Round**: 1
- **Card**: [The migrate joiner test misses grapheme extenders that are not combining marks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8)
- **Branch**: `card/migrate-labels` at `71e516ee` (this card is `45512241`, after [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027)'s `910a9a74`; [the precomposed-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b) builds on it)

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:123 @ 71e516ee` "unicodedata.category(c).startswith("M") or c in": category M is wider than what Swift clusters. My scan of every code point (Swift `String.count` of `A` + c + `b` against `label_len`) found 31 Mc that Swift does not join to the character before (U+102B, U+102C, U+1038, U+1062 to U+1064, U+1067 to U+106D, U+1083, U+1087 to U+108C, U+108F, U+109A to U+109C, U+1A61, U+1A63, U+1A64, U+AA7B, U+AA7D, U+11720, U+11721: Myanmar, Tai Tham and others outside Unicode's SpacingMark). Measured: `@anyone Pick?` over `- A` + U+102B `: first`, `- B: second`, `- C: third` converts with 2 options. Swift counts `A` + U+102B as 2 characters with an ASCII first, so the old app drew 3. Main tests category M the same way, so this branch does not introduce it (reasoned from main's `joins_first`, not run on main). But the new docstring says "Exact ranges ... as Swift applies them", and `label_len` undercounts the same 31, which can turn a label Swift counts as 25 into an option. Worth a card: drop those Mc from `extends()` and add a fixture.
2. `README.md:45 @ 71e516ee` "`migrate`, `work` and `discovery` on 2026-12-02": the line that dates each skill's measurement still says 2026-12-02 for `migrate`, but its rows were measured again on this branch. The card body asks only for the rows, and the previous migrate commit (`1e5656cc`) left the date too. Moving `migrate` to the date of this measurement is a one-word fix the lead can make at merge.

**Checked**

- **Correctness vs done-when**:
  - `extends()` accepts category M, U+200C, U+200D, U+FF9E, U+FF9F, U+0E33, U+0EB3, U+1F3FB to U+1F3FF and U+E0020 to U+E007F, as the body lists. `joins_first()` tests `label[1]` with it, and `label_len()` discounts what it accepts.
  - Range ends, measured with Swift: `A` + U+E001F, U+E0080, U+1F3FA or U+1F400 is 2 characters, each outside the ranges.
  - The full scan of every code point: every code point Swift joins to the one before is in `extends()`. The only clustering code points it misses are Prepend characters, which join the one after (13 Cf, 14 Lo) and so cannot make the first character non-ASCII, plus 42 code points Python's Unicode 16 tables call Cn, such as U+1ACF to U+1AEB, which Swift's newer tables join. The body's Risks accept that table drift, and `inexact()` catches Cn.
  - The three callers agree: `inexact()` reuses the helper, and no other category-M test is left in the script.
  - `label_tag`, `label_halfwidth` and `label_sara_am` convert with B and C, and the extended line stays in the body.
- **Project conduct**: separate commit, plain message, explicit paths. `rules.md` bullet extended in place, not a second bullet (entries replace). README rows changed and `check-sizes.sh` reported `61 rows, 0 wrong` at `45512241`. No "assume Y" shapes. The `label_zwj/skip` edit is the body's conditional item, and it is measured.
- **Both paths**: `joins_first` (is it an option) and `label_len` (how long it is) both use the helper. `label_zwj` shows the second path moving: still skipped and untouched, now with reason `ask-label-invalid`. Swift counts that label as 8, so it was an option to the old app and the key cannot hold its 32 code points. A skip is right.
- **Fail-before**: OWN RUN agreed with the FIXER RUN.
  - Scratch worktree with `45512241`'s `tests/` on the merge-base script, `--only migrate`: rc 1, `migrate case label_halfwidth: not its after.md`, and a diff showing the extra option line `{label: "A..."}`.
  - Per case on a throwaway board: main converts each of the three with `ask with 3 options`, and each differs from its `after.md`.
  - Pass-after, scratch tree identical to `45512241`: `smoke: 13 passed (sections: migrate)`, with `every one of the 25 comments` converted.
  - Swift: each of the three labels counts 1 with a non-ASCII first.
- **Test adequacy**: fixture folders named `label_*` like their neighbours, each with `before.md` and `after.md`. The bytes are as named: `A` + U+E0041, `A` + U+FF9E, `A` + U+0E33. No BOM, no CR, LF-terminated, NFC, the `modified:` line kept. U+FF9F and U+0EB3 have no fixture (the body lists three), and the scan covers them.
- **Blast radius**: expected `migrate-asks.py`, `rules.md`, three fixtures, `label_zwj/skip` and README. Actual: exactly those.
- **Population**: 53 fixtures at `45512241`, each run alone through the main and branch scripts on throwaway boards. 50 older ones: 49 give the same line and the same match against `after.md` on both, and `label_zwj` changes only its skip reason. Three new ones: red on main, green on the branch. Three older cases (`none_named_waiting`, `one_option_named`, `trashed`) differ from `after.md` in my one-card harness on both scripts alike: they need the section's waiting and trash setup, and they pass in the smoke run.

**Hypotheses**, written before reading the fixer's raw logs (the thread's plan and evidence had been read as the card thread). 0 of 5 held.

1. An off-by-one at a range end of `extends()`. Refuted by Swift at E001F, E0020, E007F, E0080, 1F3FA, 1F3FB, 1F3FF and 1F400.
2. `label_len()` now discounting ZWJ, tags, U+FF9E and sara am flips an older fixture beyond `label_zwj`. Refuted: per-case run of all 50.
3. A fixture carries bytes other than its name says. Refuted by a byte dump.
4. Another category-M test in the script was left on the old rule. Refuted by grep.
5. Built beyond or short of the body. Refuted; the README date line is not in the body (note 2).
