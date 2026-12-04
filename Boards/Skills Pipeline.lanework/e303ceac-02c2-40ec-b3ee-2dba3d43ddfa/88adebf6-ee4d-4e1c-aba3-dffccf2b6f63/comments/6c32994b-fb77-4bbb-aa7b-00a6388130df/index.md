---
schema: 1
kind: comment
created:  {at: 2026-12-04T02:21:11Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T02:21:11Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Both cards' done-when is met: no blocking findings, 4 notes.

- **Stance**: adversarial (the fixer's Phase-1 UNCERTAINTY is not "none", and the change alters what writers persist to boards and when the migration refuses)
- **Round**: 1
- **Cards**: [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) and [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397)
- **Branch**: `card/ask-gates` at `bf3993d4` (`ee25ad6e` for the first card, `bf3993d4` for the second), merge-base `550aedc4`

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:421,425 @ bf3993d4` "else ("?", "?")": when `lib.sh` cannot be sourced, the script fails closed, which is right. But the message still says "this board's guide line is ?, below ?" and gives the remedy "open the board once in the current Lanework app", and `migrate/SKILL.md` step 1 then tells the agent to send the user to the app. Measured: a lone copy of the script with no sibling `lanework/` refuses with that line (exit 1, and exit 0 under `--dry-run` with the same note); the bash error is captured and dropped. A separate line ("cannot read lanework/scripts/lib.sh: install the skills side by side") would point at the real fault. This cannot happen in a normal side-by-side or symlinked install (see Checked).
2. `skills/work/scripts/post-ask.sh:60 @ bf3993d4` "below $WAITING_LIST_GUIDE, which reads a waiting list as no one": grammatically it is 105 that "reads a list as no one", but the older build does that. Suggested wording: "below 105: an older build reads a waiting list as no one". The same refusal also hits `--for kim --for kim` (a duplicate handle) at v104. The list was never deduplicated, so at v105 and later the same input writes `[kim, kim]`. That is older behaviour, not this branch's, and worth a one-line dedupe someday.
3. `tests/smoke.sh:1994` and `:2047 @ bf3993d4` "for g in 120 128; do" and "for g in 120; do FQB": the `none` values were dropped from the loop lists, but each loop body still carries `[ "$g" = none ] ||`. That guard is now dead code. Cosmetic.
4. `skills/lanework/scripts/lib.sh:140,145 @ bf3993d4` "[ -z "$v" ] ||": "no readable stamp" now also covers a board whose guide exists but whose line 1 has no number, or whose two guide files are both unreadable. Measured: line 1 `lanework-agent-guide vNEXT` gives `key_only_asks`, `waiting_lists_ok` true and `ask_handle` `anyone`, and `post-comment.sh --ask` writes, exit 0. With both guide files chmod 000 the result is the same. This sits inside the first card's stated Risk (a missing guide reads as current); it is recorded here because it is wider than "no guide file".

**Checked**

- **Correctness vs done-when**:
  - First card: on a `found-board.sh` board with no guide, `post-ask.sh` writes the `ask` key with `for: anyone`, Recap last and a prose body, and `file-question.sh` writes `for: anyone` in both `waiting` and `ask`. Both new smoke cases pass. The gate case and the `ask_handle` case assert the new no-stamp reading (true / `anyone`, exit 0).
  - Second card: `post-comment.sh --ask` at v129 exits 1 with one stderr line naming 129 and 130, and the board is byte-identical (own shasum over every file). `migrate-asks.py` at v129 exits 1, one line, board unchanged. `--dry-run` exits 0 with its plan and the note "applying would refuse". `post-ask.sh --for kim --for bob` at v104 exits 1 with the board byte-identical, and one `--for kim` still posts. At v105 and later, and with no stamp, the list lands.
  - Far-newer stamp (v9999): every gate passes. Measured.
- **Project conduct**:
  - No literal guide version under `skills/`: the messages build both numbers at run time, and the `names_guide_version` scan is part of the smoke sections that passed.
  - Each number lives once, in `lib.sh`. `migrate-asks.py` reads it through `bash -c '. "$1"; key_only_asks "$2"' _ LIB board`, with both values as positional arguments, so nothing is interpolated.
  - Board writes and skill changes are in separate commits.
  - No "assume Y" shapes, except the fail-closed `?` in Note 1, which is flagged in the code's docstring.
- **Both paths**: every caller of `key_only_asks` / `ask_handle` / `waiting_lists_ok` was read on the branch:
  - Writers: `post-ask.sh`, `post-comment.sh`, `discovery/scripts/file-question.sh`.
  - Readers: `discovery/scripts/settle-question.sh`, `work/scripts/lint-ask.sh`, `work/scripts/lint-waiting-clears.sh`, `watch/scripts/arm-pass.sh`, and migrate.
  - On a no-stamp board all of them now take the key-only path. Old-form asks already sitting on an unopened board stop counting for the readers. That is the card's stated Risk, and `migrate-asks.py` still converts such a board because no stamp passes its gate.
  - One visible side effect, measured and consistent with the current guide: a plain comment opening with a handle on an unopened board is now refused by `post-comment.sh` as a look-alike ("post it with post-ask.sh"), where before it was linted as an old-form question.
  - `cite_enabled` and `relations_enabled` are untouched, as both cards decided.
- **Fail-before**: FIXER RUN checked, OWN RUN agreed.
  - Own run: the branch's `tests/smoke.sh` checked out into the scratch worktree at `550aedc4` (since restored). `--only lint_ask` stops at "key_only_asks: at 130 true, below it false, with no guide (read as current) true". `--only post_comment` stops at "post-comment --ask on a v129 board: want exit 1, one line naming 129 and the gate, nothing written (rc 0)". `--only migrate` fails in its new gate case after converting the v129 board ("converted 21, skipped 5").
  - The list gate and the no-stamp `post-ask` case sit behind earlier failures, so both were run by hand on the merge-base scripts. At v104, `--for kim --for bob` exits 0 and writes `waiting: {for: [kim, bob], ...}`. On a no-guide board, `post-ask.sh --for anyone` exits 0 and writes `Options:` lines with no `ask:` key. Both are the cards' observables.
  - Discrimination: every new assertion would fail if its gate were dropped or inverted (it checks the rc, the stderr line and the digest), and the no-stamp cases check the written shape, not only the exit code.
- **Test adequacy**:
  - New cases sit beside their neighbours: the gate cases in `sec_post_comment` after the below-gate `post-ask` block, the migrate gate after the byte-order-mark migrate case, and the no-stamp writer cases in `sec_lint_ask` beside the file-question gate cases.
  - Edited cases were not weakened. The old-form coverage that used an unstamped board moved to boards stamped below the gate: `mkguide ... 128` on the lint-ask `--board` board, the Clears board, the byte-order-mark waiting board and the Unmarked board. The below-gate lint and file-question loops keep their v120 / v128 boards. The `none` iterations of the reader loops now assert the at-gate result.
- **Blast radius**: matches Phase 1. Nine files: `lib.sh`, the three writers, the migrate script and two migrate docs, `writing.md`, README sizes, and `smoke.sh`. No unexplained churn.
  - Docs say what the code does. `rules.md` § Refusals holds the refusal rule. `SKILL.md` steps 1 and 4 give the flow and the remedy. `writing.md` § The ask, Older boards gives the writers' side in one clause each.
  - `check-sizes.sh`: 61 rows, 0 wrong. `wc -w` gives 492 / 1,064 / 2,301, as in the README.
  - `check-refs.sh`: 283 references, 0 missing.
  - Migrate quoting, measured: a board named with a space, a single quote, double quotes and `$x`, and a board named `-dash.lanework` passed as `./-dash.lanework`, both refuse at v129, `--dry-run` exits 0, and both convert at v130. Run through symlinked skill folders it works too. The joined `..` path is left un-normalised, so the kernel resolves it physically, and it works even with only `migrate/` linked.
  - Braces (REASONED, not run): its boards are a v118-stamped discovery board, which is stamped and so unaffected by the no-stamp change, with only single `--for anyone` and no direct `--ask`; plus an unstamped plan board and a pipeline board whose scripts (`claim-ticket`, `resolve-ticket`, `start-card`, `move-card`, `label-card`, and `post-comment` without `--ask`) never call the changed helpers. No braces case can change.
  - Timing (REASONED): `refuse_same_second real` posts without `--ask`, so the new `post-comment.sh` line short-circuits on `[ -z "$ASKK" ]`. `lib.sh` grew three definitions, which is parse-time noise. The case is as load-sensitive as at the merge-base, and its five-try retry is unchanged.
- **Population**: own scoped run at `bf3993d4`, `--only lint_ask,post_comment,migrate,lint_waiting,arm_pass`: "smoke: 97 passed (sections: lint_ask, lint_waiting, post_comment, arm_pass, migrate)". That matches the fixer's per-section counts: 17 + 22 + 13 + 34 + 11 = 97. The fixer's other 15 sections and the full smoke were not rerun here; that is the lead's gate.

**Hypotheses**, written before reading the fixer's records ([plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63/61712544-efc3-4616-8f0a-86e0327a7739), [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63/1b420036-3eac-4c50-8422-4462792bf843), [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397/3b336cda-7688-4683-8cfc-4d181ee54dc0), [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397/118514df-98bf-4fbe-8f66-7b69ceaecfae)) and the full diff. By then I had read both card bodies, the shaping and START records, the board guide's sections on the `ask` key, `anyone` and `waiting` lists, the merge-base `lib.sh` helpers, and a branch-wide grep of the helpers' callers, which showed the new refusal lines. 2 of 10 held, and both are notes, not blocking.

1. A guide that exists but has no readable number reads as current, so writers write the key. Held (Note 4); within the card's Risk.
2. A far-newer stamp trips a gate. Refuted (v9999 passes).
3. A refusal writes something first (staging, `waiting`, a lease record). Refuted: every check sits before `card()` and staging, and digests were byte-identical in all three scripts.
4. One `--for` below the list gate is refused too. Refuted. A duplicate handle is refused, which is older behaviour (Note 2).
5. Quoting in `migrate-asks.py`'s `bash -c` breaks on spaces, quotes or a leading dash. Refuted: the board is passed as an absolute path in a positional argument.
6. A symlinked install loses `lib.sh`, and migrate silently passes or fails. Refuted for real installs. A truly missing `lib.sh` fails closed but names the wrong remedy (Note 1, which I count as held only in part, so not in the 2).
7. Edited smoke cases lost their old-form coverage. Refuted: it moved to boards stamped below the gate.
8. Readers on an unopened board stop seeing old-form asks. Held, by design (card Risk), and migrate can still convert them.
9. The branch made "same second (real)" more load-sensitive. Refuted (reasoned: the new line short-circuits without `--ask`).
10. Docs restate a rule in two files, or the README counts drift. Refuted: the rule is in `rules.md`, the others are flow and pointers, and the counts match `wc -w`.
