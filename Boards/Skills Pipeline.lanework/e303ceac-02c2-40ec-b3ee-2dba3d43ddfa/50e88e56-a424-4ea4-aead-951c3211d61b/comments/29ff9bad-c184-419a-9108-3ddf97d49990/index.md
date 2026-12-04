---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:31:45Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:31:45Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: REQUEST-CHANGES.** 1 blocking: `inexact()` calls a label exact when it holds a Prepend letter, so migrate now converts such a question with one answer button fewer than the old app drew, where main skipped it.

- **Stance**: adversarial (the fixer ran at opus, and the change narrows a skip that protects users' boards)
- **Round**: 1
- **Card**: [Migrate skips a precomposed non-ASCII label it counted exactly, and the rules row for the skip omits a condition](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50e88e56-a424-4ea4-aead-951c3211d61b)
- **Branch**: `card/migrate-labels` at `71e516ee` (this card's commit is the head, on `extends()` from [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8)'s `45512241`, after [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027)'s `910a9a74`)

**Blocking**

1. `skills/migrate/scripts/migrate-asks.py:150 @ 71e516ee` "unicodedata.category(c) in ("Cc", "Cf", "Co", "Cs", "Cn", "Sk", "So") or unicodedata.combining(c) == 9": the list misses the Grapheme_Cluster_Break=Prepend characters of category Lo. Those are U+0D4E, U+111C2, U+111C3, U+113D1, U+1193F, U+11941, U+11A84 to U+11A89, U+11D46 and U+11F02, 14 in all, found by a scan of every code point against Swift. Each joins the character after it, so this script counts 2 where Swift counts 1. The body's premise that "a Cf prepend character" is the whole Prepend class does not hold.
   - Scenario, measured on throwaway boards: `@anyone Pick?` over `- A` + 12 × (U+0D4E U+0D15) `: first`, `- B: second`, `- C: third`.
   - Swift `String.count` of that label is 13 with an ASCII first, so the old app drew 3 buttons.
   - Main: `skip ...: an option label the old app may have counted differently`, file untouched (safe).
   - Branch: `convert: ask with 2 options for anyone`. The `A...` line is left in the body, and the answer button for "first" is lost.
   - The same holds with U+11D46 + U+11D0C.
   - This is the case the body's Risks say the narrowing must not reopen.
   - Fix: add the 14 Lo Prepend code points to `inexact()` (or test Prepend as a class), name prepend in the `rules.md` row's list, and add a skip control fixture such as `label_prepend_long` with `may have counted differently`. That reaches past the body's listed classes, so see the question below.

**Questions for the lead**

1. The body lists the classes `inexact()` tests, and the spec is frozen. Does the lead amend the body to add the Lo Prepend characters, or rule this a known difference on the `rules.md` "accepted and not seen on real boards" line? The scripts that use them (Malayalam dot reph, Sharada, Soyombo, Masaram Gondi, Kawi and others) make a real board hit unlikely. But the failure is a silent lost button, where main failed safe.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:150 @ 71e516ee` "unicodedata.combining(c) == 9": the virama clause is dead code. Every code point with combining class 9 is category M (checked over all code points with Python's tables), which `extends()` already accepts. So `label_conjunct_long` guards the `extends()` arm, not this clause. Harmless; it could go, or stay as documentation.
2. The README line that dates each skill's measurement still dates `migrate` 2026-12-02, though both cards re-measured its rows. Neither body asks for that line (raised on [the joiner card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5e6e84ab-3a38-4097-a3ae-9ef8cee4c2d8)'s verdict too).

**Checked**

- **Correctness vs done-when**:
  - `label_precomposed_long` (`Résumé of the whole long discussion`, 35 code points, NFC, Swift 35) converts with B and C, and the line stays.
  - The three skip controls and `label_zwj` still skip, untouched (`after.md` equals `before.md` byte for byte).
  - The `rules.md` row states both conditions (question reading, at least two option-shaped lines), the grouping classes, the lone-line case and the precomposed case.
  - `inexact()` lists Cc, Cf, Co, Cs, Cn, Sk, So, virama, the three jamo blocks and `extends()`, as the body asks.
  - Done-when is met as written. The blocking finding is a class the body's list leaves out.
- **Project conduct**: separate commit, plain message, explicit paths. The `rules.md` row was replaced, not appended. README rows re-measured once. No "assume Y" shapes.
- **Both paths**: the skip in `convert()` (two or more option-shaped lines) and the lone-line path are both fixtured: `label_one_doubtful` converts as a no-options ask, and Swift counts its label as 26, so the old app saw no option there either.
- **Fail-before**: OWN RUN agreed with the FIXER RUN.
  - Scratch worktree with `71e516ee`'s `tests/` on `45512241`'s script, `--only migrate`: rc 1 at `migrate case label_precomposed_long: not its after.md`. The diff shows the file left untouched (`@anyone Pick?` kept, no `ask`).
  - Per case on throwaway boards, on main: only `label_precomposed_long` differs. `label_one_doubtful` and the three controls already match.
  - Pass-after, scratch tree identical to `71e516ee`: see Population.
  - Swift, measured: Hangul 11 of 31 code points, conjunct 13 of 37, flags 14 of 27, so each control really needs its skip.
- **Test adequacy**: five `label_*` folders like their neighbours. Bytes as named: no BOM, no CR, LF-terminated, `modified:` kept. The `skip` files hold `may have counted differently`, which the smoke loop greps. The `label_hangul_long` jamo are deliberately not NFC (NFC would compose them).
- **Blast radius**: expected `migrate-asks.py`, `rules.md`, README and five fixtures. Actual: exactly those.
- **Population**: 58 fixtures, each run alone through the main and branch scripts on throwaway boards. 50 older ones: 49 give the same line and the same match against `after.md` on both, and `label_zwj` changes only its reason (the joiner card). Three older cases (`none_named_waiting`, `one_option_named`, `trashed`) differ in my one-card harness on both scripts alike: they need the section's waiting and trash setup. Smoke at the head, in the scratch tree identical to `71e516ee`: `smoke: 13 passed (sections: migrate)`, with `every one of the 27 comments` converted. `check-sizes.sh`: `61 rows, 0 wrong`. `check-refs.sh`: `285 references, 0 missing`.

**Hypotheses**, written before reading the fixer's raw logs (the thread's plan and evidence had been read as the card thread). 1 of 3 held.

1. `inexact()` misses a class that joins across code points but sits outside its list: Prepend letters of category Lo. Held, as the blocking finding, measured with Swift and on throwaway boards.
2. A skip control does not really need its skip (the old app's count is also over 24), so it guards nothing. Refuted by Swift (11, 13, 14). The conjunct control does not exercise the virama clause (note 1).
3. Built beyond or short of the body. Refuted.
