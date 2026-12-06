# Review walk: build-migrate-pair at 3b270f68 (adversarial)

Cards: [The virama test in migrate's inexact() is dead code](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4) (commit a80eefd3) and [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399) (cf3243a4 cases, 3b270f68 fix). Scratch worktrees at the merge-base 8197922a and at the head, under a mktemp dir. No smoke run (shared lock; the lead owns runs). All runs below are direct runs of migrate-asks.py on throwaway boards founded in the scratch dir, against copies of lib.sh.

**Hypotheses**, written after reading the cards and the diff, before the fixer's records and logs. 3 of 10 held; none blocks (two are notes, one is pre-existing and unchanged).

1. Discarding stdout while sourcing hides a real lib.sh failure or changes the exit: refuted. lib.sh with a syntax error, a missing lib.sh, one that prints then `exit 1`, one that prints then `return 1`: the lib.sh refusal on v129, v130, no guide and a guide stamped twice, apply exit 1 and --dry-run exit 0, board unchanged, the same at base and head. stderr from sourcing is captured and never printed on either side.
2. The new `int()` crashes where `isdigit()` passes a non-ASCII digit: held, only under hand damage. `ASK_KEY_ONLY_GUIDE=²` appended to lib.sh: head raises ValueError at `below_gate` on v129 and v130, apply and --dry-run (dry run exit 1, against "a dry run never refuses"); base gave a below line. The guide side cannot reach it: `guide_version` greps `[0-9]+`, and Arabic-Indic, superscript and full-width digits in the stamp match nothing (en_US.UTF-8 and C). Note.
3. The impossible-verdict test refuses a working install: held. Clean lib.sh, guide stamped `v99999999999999999999` (any number at or over 2^63): bash 3.2 `[ … -ge 130 ]` fails with "integer expression expected" (exit 2), so `key_only_asks` fails and `guide_version` prints the number, which is not below 130: head refuses with "cannot read lanework/scripts/lib.sh … skills are installed side by side" (the install remedy for a board fault); base said "guide line is 99999999999999999999, below 130". Both refuse and write nothing. 2^63-1 passes. Note.
4. A v129 board converts under some broken lib.sh: held, pre-existing and unchanged. A lib.sh that runs `exit 0` at top level, and one whose `guide_version` always prints 131, convert a v129 board at base and at head alike.
5. The smoke guard passes when the function is renamed in lib.sh: refuted, reasoned. `mg_has "$MGL" "$f" && ! mg_has <copy> "$f" || { …; exit 1; }`: a renamed `guide_gate` fails the first `mg_has` and the section exits naming it. `unset -f` follows a leading newline, so a lib.sh with no final newline still gets it; a top-level `return` before it would leave the function and trip the guard.
6. The cases can touch the real lib.sh or a real board: refuted. `$MGL` is only read (`cat`, and sourced in a subshell by `mg_has`); every copy is written under `$T/mg/`; every board run on is founded under `$T/mg/` (`Lib129`, `Lib130`, the `LibNoisy130` copy).
7. The virama clause fires on some other Unicode table: refuted, measured. Old vs new `inexact()` over all 1114112 code points: 0 differences on Python 3.13.5 (Unicode 15.1, 65 of class 9), 3.10.18 and 3.9.23 (Unicode 13.0, 61). Every class-9 point is category M and `extends()` takes it. Positive control: with `extends` stubbed to False in the new module, all 65 / 61 class-9 points differ from the old `inexact()`, so the comparison discriminates. U+094D DEVANAGARI SIGN VIRAMA: `extends()` True, `inexact()` True old and new.
8. A merge of main reaches the guide functions or `sec_migrate`: refuted. `git merge-tree --write-tree origin/main build-migrate-pair` (origin/main 9423664a) exits 0, tree 1c1c312d. Main's lib.sh hunk adds `CONTEXT_CLICK_BODY`, `comment_facts` and `is_context_click` only; its smoke.sh hunks all sit above line 3956, before `sec_migrate` (4409); its scope.sh hunks add map rows for `result-record.md` and `tests/scenarios/*`.
9. The cases go green under a partial fix: refuted, reasoned. Each part is pinned by its own case: no stdout discard → noisy v129 reads as no number (2 lines red); no impossible-verdict test → `no_guide_gate` on v130 says "130, below 130" (2 red); no `type guide_version` → `no_guide_version` on v130 and v129 says no number (4 red).
10. A no-guide board changes verdict: held, intended. A lib.sh lacking `guide_version` converted a board with no guide file at base; head refuses it as a broken install. The card's "lacks guide_version → the lib.sh refusal" covers it; no smoke case pins it.

## Checklist

- **Context**: both card bodies, every record on both threads (shape, counsel x2 each, CHECK, START, plan, built), the linked [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) ordering note. Counsel binds: the approach (stdout discard, two `type` calls, impossible verdict as lib, no noise refusal, refusal texts unchanged, `guide_gate` not type-checked) is not reviewed as a finding. Counsel's "that test can never refuse a working install" is a factual claim; hypothesis 3 refutes it at the overflow edge.
- **Diff from the merge-base**: base 8197922a (= merge-base with main and origin/main), head 3b270f68 read off the branch. `skills/migrate/scripts/migrate-asks.py` +16/-8, `tests/smoke.sh` +43/-1. smoke.sh is byte-identical at cf3243a4 and 3b270f68; cf3243a4..3b270f68 touches migrate-asks.py only.
- **Correctness vs done-when**:
  - 1a856759: `inexact()` has no clause that cannot fire; docstring "or one extends() accepts, a virama among them" is accurate (hypothesis 7). No file under `tests/fixtures/migrate/` changed.
  - ef63fe29: the body's three rows, run directly at base and head (matrix below): noisy lib.sh on v129 → base no-number, head "129, below 130"; no `guide_gate` on v130 → base "130, below 130", head lib.sh refusal; no `guide_version` on v129 and v130 → base no-number, head lib.sh refusal. The four "green before and after" rows hold at head. Gate edges with a clean lib.sh, base = head: v129, v0, v0129 below; v130, v00130, v131, no guide convert; no number, stamped twice (129 or 130), unreadable CLAUDE.md alone → no-number refusal; unreadable CLAUDE.md with AGENTS.md v129 → below 129. The one edge that differs is hypothesis 3.
  - ok line: names no lib.sh, a lib.sh lacking a function, a noisy lib.sh, no number, stamped twice. 14 ok lines in `sec_migrate` at base and head (counted).
- **Project conduct**: no skill folder added or renamed; no .md under counted paths changed; commits plain, cards' board writes separate. `bash -n tests/smoke.sh` clean, migrate-asks.py parses. No "assume Y" shapes.
- **Both paths**: apply and --dry-run run for every row of both matrices. Dry run keeps exit 0 except hypothesis 2 (hand-damaged gate value).
- **Fail-before**: FIXER RUN checked plus REASONED (brief: no smoke run). The red log on [the built record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/cae00a28-0a65-402b-bcc7-fa97f8298b02): 13 ok then 8 failure lines (noisy v129 x2, `no_guide_gate` on Lib130 x2, `no_guide_version` on Lib130 x2 and Lib129 x2), each with the card's old observable, not a script error; the same 8 shapes reproduce from the old source in my direct runs. Green log: 48 passed over static, migrate, label_kinds, usage_guard; migrate ok 9 to 22 (14).
- **Test adequacy**: cases sit inside `sec_migrate` before its last ok line, named `mg_*` like the section's helpers, collect every failure before `exit 1`. Positive controls present: the noisy copy is checked to print, each cut copy is checked to have lost its function. `tests/scope.sh main` at head prints `static,migrate,label_kinds,usage_guard`, the line the fixer ran; `tests/scope.sh --check` exit 0.
- **Blast radius**: two files, the functions the cards name (`inexact()`, `below_gate()`, the module Refusals paragraph) and `sec_migrate`. No churn.
- **Population**: virama 0 differences over 1114112 code points per Python, three Pythons; lib matrix 10 lib.sh variants x 4 guides x 2 modes x base/head = 160 runs; guide matrix 13 guide shapes x 2 modes x base/head = 52 runs; check-sizes 67 rows, 0 wrong; check-refs 321 references, 0 missing (both in the head worktree).
- **Docs**: `rules.md` row 29 (a virama among the grouping characters) stays true. `rules.md` line 57, `SKILL.md` step 4, `docs/skills/migrate.md` "When it stops", `docs/scripts/migrate.md` exit 1 row: none became false; line 57 still names only "cannot be read or sourced" as the cause of the lib.sh refusal, which is incomplete, not false. README sizes: no counted file changed.

## Runs: hand-broken lib.sh (base = merge-base source, head = 3b270f68 source)

Variants: noisy (an echo first), noGate / noVer (`unset -f guide_gate` / `guide_version` appended), syntax (a syntax error appended), printExit1 / printRet1 (prints two numbers then `exit 1` / `return 1` first), exit0 (`exit 0` first), supGate (`ASK_KEY_ONLY_GUIDE=²` appended), verLies (`guide_version` always prints 131), missing (no lib.sh).

- `base-noisy` guide=129 --dry-run: exit 0, board same, no-number refusal
- `base-noisy` guide=129 apply: exit 1, board same, no-number refusal
- `head-noisy` guide=129 --dry-run: exit 0, board same, below: line is 129, below 130,
- `head-noisy` guide=129 apply: exit 1, board same, below: line is 129, below 130,
- `base-noisy` guide=130 --dry-run: exit 0, board same, converts
- `base-noisy` guide=130 apply: exit 0, board CHANGED, converts
- `head-noisy` guide=130 --dry-run: exit 0, board same, converts
- `head-noisy` guide=130 apply: exit 0, board CHANGED, converts
- `base-noisy` guide=none --dry-run: exit 0, board same, converts
- `base-noisy` guide=none apply: exit 0, board CHANGED, converts
- `head-noisy` guide=none --dry-run: exit 0, board same, converts
- `head-noisy` guide=none apply: exit 0, board CHANGED, converts
- `base-noisy` guide=twice --dry-run: exit 0, board same, no-number refusal
- `base-noisy` guide=twice apply: exit 1, board same, no-number refusal
- `head-noisy` guide=twice --dry-run: exit 0, board same, no-number refusal
- `head-noisy` guide=twice apply: exit 1, board same, no-number refusal
- `base-noGate` guide=129 --dry-run: exit 0, board same, below: line is 129, below 130,
- `base-noGate` guide=129 apply: exit 1, board same, below: line is 129, below 130,
- `head-noGate` guide=129 --dry-run: exit 0, board same, below: line is 129, below 130,
- `head-noGate` guide=129 apply: exit 1, board same, below: line is 129, below 130,
- `base-noGate` guide=130 --dry-run: exit 0, board same, below: line is 130, below 130,
- `base-noGate` guide=130 apply: exit 1, board same, below: line is 130, below 130,
- `head-noGate` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `head-noGate` guide=130 apply: exit 1, board same, lib.sh refusal
- `base-noGate` guide=none --dry-run: exit 0, board same, no-number refusal
- `base-noGate` guide=none apply: exit 1, board same, no-number refusal
- `head-noGate` guide=none --dry-run: exit 0, board same, no-number refusal
- `head-noGate` guide=none apply: exit 1, board same, no-number refusal
- `base-noGate` guide=twice --dry-run: exit 0, board same, no-number refusal
- `base-noGate` guide=twice apply: exit 1, board same, no-number refusal
- `head-noGate` guide=twice --dry-run: exit 0, board same, no-number refusal
- `head-noGate` guide=twice apply: exit 1, board same, no-number refusal
- `base-noVer` guide=129 --dry-run: exit 0, board same, no-number refusal
- `base-noVer` guide=129 apply: exit 1, board same, no-number refusal
- `head-noVer` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `head-noVer` guide=129 apply: exit 1, board same, lib.sh refusal
- `base-noVer` guide=130 --dry-run: exit 0, board same, no-number refusal
- `base-noVer` guide=130 apply: exit 1, board same, no-number refusal
- `head-noVer` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `head-noVer` guide=130 apply: exit 1, board same, lib.sh refusal
- `base-noVer` guide=none --dry-run: exit 0, board same, converts
- `base-noVer` guide=none apply: exit 0, board CHANGED, converts
- `head-noVer` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `head-noVer` guide=none apply: exit 1, board same, lib.sh refusal
- `base-noVer` guide=twice --dry-run: exit 0, board same, no-number refusal
- `base-noVer` guide=twice apply: exit 1, board same, no-number refusal
- `head-noVer` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `head-noVer` guide=twice apply: exit 1, board same, lib.sh refusal
- `base-syntax` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `base-syntax` guide=129 apply: exit 1, board same, lib.sh refusal
- `head-syntax` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `head-syntax` guide=129 apply: exit 1, board same, lib.sh refusal
- `base-syntax` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `base-syntax` guide=130 apply: exit 1, board same, lib.sh refusal
- `head-syntax` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `head-syntax` guide=130 apply: exit 1, board same, lib.sh refusal
- `base-syntax` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `base-syntax` guide=none apply: exit 1, board same, lib.sh refusal
- `head-syntax` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `head-syntax` guide=none apply: exit 1, board same, lib.sh refusal
- `base-syntax` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `base-syntax` guide=twice apply: exit 1, board same, lib.sh refusal
- `head-syntax` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `head-syntax` guide=twice apply: exit 1, board same, lib.sh refusal
- `base-printExit1` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `base-printExit1` guide=129 apply: exit 1, board same, lib.sh refusal
- `head-printExit1` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `head-printExit1` guide=129 apply: exit 1, board same, lib.sh refusal
- `base-printExit1` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `base-printExit1` guide=130 apply: exit 1, board same, lib.sh refusal
- `head-printExit1` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `head-printExit1` guide=130 apply: exit 1, board same, lib.sh refusal
- `base-printExit1` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `base-printExit1` guide=none apply: exit 1, board same, lib.sh refusal
- `head-printExit1` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `head-printExit1` guide=none apply: exit 1, board same, lib.sh refusal
- `base-printExit1` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `base-printExit1` guide=twice apply: exit 1, board same, lib.sh refusal
- `head-printExit1` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `head-printExit1` guide=twice apply: exit 1, board same, lib.sh refusal
- `base-printRet1` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `base-printRet1` guide=129 apply: exit 1, board same, lib.sh refusal
- `head-printRet1` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `head-printRet1` guide=129 apply: exit 1, board same, lib.sh refusal
- `base-printRet1` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `base-printRet1` guide=130 apply: exit 1, board same, lib.sh refusal
- `head-printRet1` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `head-printRet1` guide=130 apply: exit 1, board same, lib.sh refusal
- `base-printRet1` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `base-printRet1` guide=none apply: exit 1, board same, lib.sh refusal
- `head-printRet1` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `head-printRet1` guide=none apply: exit 1, board same, lib.sh refusal
- `base-printRet1` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `base-printRet1` guide=twice apply: exit 1, board same, lib.sh refusal
- `head-printRet1` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `head-printRet1` guide=twice apply: exit 1, board same, lib.sh refusal
- `base-exit0` guide=129 --dry-run: exit 0, board same, converts
- `base-exit0` guide=129 apply: exit 0, board CHANGED, converts
- `head-exit0` guide=129 --dry-run: exit 0, board same, converts
- `head-exit0` guide=129 apply: exit 0, board CHANGED, converts
- `base-exit0` guide=130 --dry-run: exit 0, board same, converts
- `base-exit0` guide=130 apply: exit 0, board CHANGED, converts
- `head-exit0` guide=130 --dry-run: exit 0, board same, converts
- `head-exit0` guide=130 apply: exit 0, board CHANGED, converts
- `base-exit0` guide=none --dry-run: exit 0, board same, converts
- `base-exit0` guide=none apply: exit 0, board CHANGED, converts
- `head-exit0` guide=none --dry-run: exit 0, board same, converts
- `head-exit0` guide=none apply: exit 0, board CHANGED, converts
- `base-exit0` guide=twice --dry-run: exit 0, board same, converts
- `base-exit0` guide=twice apply: exit 0, board CHANGED, converts
- `head-exit0` guide=twice --dry-run: exit 0, board same, converts
- `head-exit0` guide=twice apply: exit 0, board CHANGED, converts
- `base-supGate` guide=129 --dry-run: exit 0, board same, below: line is 129, below ²,
- `base-supGate` guide=129 apply: exit 1, board same, below: line is 129, below ²,
- `head-supGate` guide=129 --dry-run: exit 1, board same, TRACEBACK (ValueError: invalid literal for int() with base 10: '²')
- `head-supGate` guide=129 apply: exit 1, board same, TRACEBACK (ValueError: invalid literal for int() with base 10: '²')
- `base-supGate` guide=130 --dry-run: exit 0, board same, below: line is 130, below ²,
- `base-supGate` guide=130 apply: exit 1, board same, below: line is 130, below ²,
- `head-supGate` guide=130 --dry-run: exit 1, board same, TRACEBACK (ValueError: invalid literal for int() with base 10: '²')
- `head-supGate` guide=130 apply: exit 1, board same, TRACEBACK (ValueError: invalid literal for int() with base 10: '²')
- `base-supGate` guide=none --dry-run: exit 0, board same, converts
- `base-supGate` guide=none apply: exit 0, board CHANGED, converts
- `head-supGate` guide=none --dry-run: exit 0, board same, converts
- `head-supGate` guide=none apply: exit 0, board CHANGED, converts
- `base-supGate` guide=twice --dry-run: exit 0, board same, no-number refusal
- `base-supGate` guide=twice apply: exit 1, board same, no-number refusal
- `head-supGate` guide=twice --dry-run: exit 0, board same, no-number refusal
- `head-supGate` guide=twice apply: exit 1, board same, no-number refusal
- `base-verLies` guide=129 --dry-run: exit 0, board same, converts
- `base-verLies` guide=129 apply: exit 0, board CHANGED, converts
- `head-verLies` guide=129 --dry-run: exit 0, board same, converts
- `head-verLies` guide=129 apply: exit 0, board CHANGED, converts
- `base-verLies` guide=130 --dry-run: exit 0, board same, converts
- `base-verLies` guide=130 apply: exit 0, board CHANGED, converts
- `head-verLies` guide=130 --dry-run: exit 0, board same, converts
- `head-verLies` guide=130 apply: exit 0, board CHANGED, converts
- `base-verLies` guide=none --dry-run: exit 0, board same, converts
- `base-verLies` guide=none apply: exit 0, board CHANGED, converts
- `head-verLies` guide=none --dry-run: exit 0, board same, converts
- `head-verLies` guide=none apply: exit 0, board CHANGED, converts
- `base-verLies` guide=twice --dry-run: exit 0, board same, converts
- `base-verLies` guide=twice apply: exit 0, board CHANGED, converts
- `head-verLies` guide=twice --dry-run: exit 0, board same, converts
- `head-verLies` guide=twice apply: exit 0, board CHANGED, converts
- `base-missing` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `base-missing` guide=129 apply: exit 1, board same, lib.sh refusal
- `head-missing` guide=129 --dry-run: exit 0, board same, lib.sh refusal
- `head-missing` guide=129 apply: exit 1, board same, lib.sh refusal
- `base-missing` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `base-missing` guide=130 apply: exit 1, board same, lib.sh refusal
- `head-missing` guide=130 --dry-run: exit 0, board same, lib.sh refusal
- `head-missing` guide=130 apply: exit 1, board same, lib.sh refusal
- `base-missing` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `base-missing` guide=none apply: exit 1, board same, lib.sh refusal
- `head-missing` guide=none --dry-run: exit 0, board same, lib.sh refusal
- `head-missing` guide=none apply: exit 1, board same, lib.sh refusal
- `base-missing` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `base-missing` guide=twice apply: exit 1, board same, lib.sh refusal
- `head-missing` guide=twice --dry-run: exit 0, board same, lib.sh refusal
- `head-missing` guide=twice apply: exit 1, board same, lib.sh refusal

## Runs: clean lib.sh, guide shapes

- `base-clean` guide=129 --dry-run: exit 0, board same, below: line is 129, below 130,
- `base-clean` guide=129 apply: exit 1, board same, below: line is 129, below 130,
- `head-clean` guide=129 --dry-run: exit 0, board same, below: line is 129, below 130,
- `head-clean` guide=129 apply: exit 1, board same, below: line is 129, below 130,
- `base-clean` guide=130 --dry-run: exit 0, board same, converts
- `base-clean` guide=130 apply: exit 0, board CHANGED, converts
- `head-clean` guide=130 --dry-run: exit 0, board same, converts
- `head-clean` guide=130 apply: exit 0, board CHANGED, converts
- `base-clean` guide=131 --dry-run: exit 0, board same, converts
- `base-clean` guide=131 apply: exit 0, board CHANGED, converts
- `head-clean` guide=131 --dry-run: exit 0, board same, converts
- `head-clean` guide=131 apply: exit 0, board CHANGED, converts
- `base-clean` guide=0 --dry-run: exit 0, board same, below: line is 0, below 130,
- `base-clean` guide=0 apply: exit 1, board same, below: line is 0, below 130,
- `head-clean` guide=0 --dry-run: exit 0, board same, below: line is 0, below 130,
- `head-clean` guide=0 apply: exit 1, board same, below: line is 0, below 130,
- `base-clean` guide=00130 --dry-run: exit 0, board same, converts
- `base-clean` guide=00130 apply: exit 0, board CHANGED, converts
- `head-clean` guide=00130 --dry-run: exit 0, board same, converts
- `head-clean` guide=00130 apply: exit 0, board CHANGED, converts
- `base-clean` guide=0129 --dry-run: exit 0, board same, below: line is 0129, below 130,
- `base-clean` guide=0129 apply: exit 1, board same, below: line is 0129, below 130,
- `head-clean` guide=0129 --dry-run: exit 0, board same, below: line is 0129, below 130,
- `head-clean` guide=0129 apply: exit 1, board same, below: line is 0129, below 130,
- `base-clean` guide=99999999999999999999 --dry-run: exit 0, board same, below: line is 99999999999999999999, below 130,
- `base-clean` guide=99999999999999999999 apply: exit 1, board same, below: line is 99999999999999999999, below 130,
- `head-clean` guide=99999999999999999999 --dry-run: exit 0, board same, lib.sh refusal
- `head-clean` guide=99999999999999999999 apply: exit 1, board same, lib.sh refusal
- `base-clean` guide=none --dry-run: exit 0, board same, converts
- `base-clean` guide=none apply: exit 0, board CHANGED, converts
- `head-clean` guide=none --dry-run: exit 0, board same, converts
- `head-clean` guide=none apply: exit 0, board CHANGED, converts
- `base-clean` guide=nonum --dry-run: exit 0, board same, no-number refusal
- `base-clean` guide=nonum apply: exit 1, board same, no-number refusal
- `head-clean` guide=nonum --dry-run: exit 0, board same, no-number refusal
- `head-clean` guide=nonum apply: exit 1, board same, no-number refusal
- `base-clean` guide=twice --dry-run: exit 0, board same, no-number refusal
- `base-clean` guide=twice apply: exit 1, board same, no-number refusal
- `head-clean` guide=twice --dry-run: exit 0, board same, no-number refusal
- `head-clean` guide=twice apply: exit 1, board same, no-number refusal
- `base-clean` guide=twice130 --dry-run: exit 0, board same, no-number refusal
- `base-clean` guide=twice130 apply: exit 1, board same, no-number refusal
- `head-clean` guide=twice130 --dry-run: exit 0, board same, no-number refusal
- `head-clean` guide=twice130 apply: exit 1, board same, no-number refusal
- `base-clean` guide=unread --dry-run: exit 0, board same, no-number refusal
- `base-clean` guide=unread apply: exit 1, board same, no-number refusal
- `head-clean` guide=unread --dry-run: exit 0, board same, no-number refusal
- `head-clean` guide=unread apply: exit 1, board same, no-number refusal
- `base-clean` guide=unreadA --dry-run: exit 0, board same, below: line is 129, below 130,
- `base-clean` guide=unreadA apply: exit 1, board same, below: line is 129, below 130,
- `head-clean` guide=unreadA --dry-run: exit 0, board same, below: line is 129, below 130,
- `head-clean` guide=unreadA apply: exit 1, board same, below: line is 129, below 130,
