---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:01:44Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:01:44Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: on a valid board whose last `title` or `cite-as` is not a string, `read-board.sh` still prints the first one, so it splits from `arm-pass.sh`. There are 4 notes.

- **Stance**: adversarial. The fixer ran at sonnet and put the cases and the fix in one commit.
- **Round**: 1
- **Card**: [read-board reads a duplicated title or order first-wins where the app reads last](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ff97f06-8be4-4283-8009-db6fe939e588)
- **Branch**: `card/read-last` at `bc115cb2`, one commit on base `6f007f52`. The patch is the fixer's `a8084182` rebased (`git range-diff` shows it `=`).

**Blocking**

1. `skills/lanework/scripts/read-board.sh` `title_of` and `cite_of` @ `bc115cb2` "s = fm_value(path, \"title\")   # fallback": `parsed` now returns `Doc.last`. When that last value is not a `str` (a number, a boolean, an empty value), the code falls back to `fm_value`, which reads the first line. Repro on a throwaway board that passes `lanework-validate.py` (0 failures over 3 documents), with a card holding `title: Real`, `cite-as: Q1`, `cite-as: 7`, `title: 2027`: `read-board.sh` prints `Q1: Real`, while `arm-pass.sh` (`fm_title`) prints `2027` and the app reads `7` and `2027`. At base, both listings printed `Real`, so this change splits them. The card's own rule ("the fallback line read stays first-wins" because it has no parse) does not apply here, because the file did parse. Fix: when `d` parsed and `has(key)`, take the fallback from the last span (`raw(d, path, key)` through `scalar_text`), and keep `fm_value` only for `d is None`. Add a smoke case with a non-string last title.

**Notes**

1. `tests/smoke.sh` `sec_arm_pass` @ `bc115cb2` "RLA=$(\"$SK/watch/scripts/arm-pass.sh\" \"$RLB\"": the fixture covers only the card sort, which is the third of `arm-pass.sh`'s three `order` reads. Its lanes come from the template with one `order` each, and its Approved lane is empty. Mutants that revert one read to `fm_value` were run through `--only arm_pass`, and the lane-order and Approved-pick mutants stay green (53 passed), and only the card-sort mutant goes red. Add a lane with two `order` lines and two Approved cards whose duplicated `order` flips the pick. On my own board, the head moved both the lane and the pick correctly (`P2` picked when `P1` reads `order: 1` then `order: 100`).
2. `skills/lanework/scripts/lib.sh` `fm_last` @ `bc115cb2` "NR==1 && $0==\"---\" { fm=1; next }": this copies `fm_value`'s CRLF blindness. In a CRLF file, `---\r` never opens the frontmatter, so `order` reads empty and the card sorts last in `arm-pass.sh`, while `read-board.sh` sorts it by its value. This is not new: base `fm_value` had the same gap. Measured on a CRLF card with `order: 60` then `order: 14`: read-board places it at 14, arm-pass places it last. The header line "arm-pass.sh reads `order` the same way" holds for LF files only.
3. `skills/lanework/scripts/lib.sh` `card_ref` / `cite_of` @ `bc115cb2` "c=$(cite_of \"$1\")": `cite_of` is still `fm_value` (first-wins). For a duplicated `cite-as`, a link's text (`file-ticket.sh`, `file-record.sh`) shows `Q1` where `read-board.sh` shows `Q2`. The body's Risks covers this for `title` but not for `cite-as`.
4. `fm_title` matches the key only as `title:` written exactly. With `title: A` then `title : B` (valid YAML, and the validator passes it), `read-board.sh` (`Doc` `split_key`) prints `B` while `arm-pass.sh` prints `A`. At base, both printed `A`. The gap itself is older: a lone `title : B` already split the two at base. A smaller point: the `fm_last` comment says `title` reads through it, but `fm_title` has its own awk.

**Checked**

- **Correctness vs done-when**: on my duplicate board (base against head), the following read the last occurrence in both listings:
  - a duplicated `title`, `order`, the board `id` and title, and a lane `order`, which moved Approved after Shaping in both
  - the Approved pick by a duplicated `order`
  - a folded first title followed by a second title, with no leak (`Second`)
  - a multi-line quoted last title, a tabbed last title, and a single-quoted last title

  A nested `title:` or `order:` under a map, a `title:` inside a `|` block scalar, and a `title:` in the body all leave the result unchanged. An empty last `order` sorts last in both. The empty last `title` case is not counted, because the validator fails it (null title).
- **Project conduct**: one commit, the board left alone, no guide version string under `skills/` (the grep found nothing), `bash -n` under `/bin/bash` 3.2.57 clean on all four files, and no bash-4 or GNU-only constructs in the changed lines (`END { print v }` works in BSD awk). `heal-board.py` is untouched, as the body says.
- **Both paths**: read-board has a parsed path (now last-wins) and a fallback path. The fallback is reached for an unparsed file, as intended, and also for a parsed file whose last value is not a string. The second case is Blocking 1.
- **Fail-before**: OWN RUN agreed with the fixer. Running the head's `tests/smoke.sh` against base scripts in the scratch worktree with `--only arm_pass` stops at the new read-board case and prints `20 first`, `Q1: Cited` and `Folded one and more`, with 10 sorted before 20. That is the card's observable, not a script error. The later new cases are not reached at base.
- **Test adequacy**: the cases sit in `sec_arm_pass` beside the read-board ties and title group, as the body names, and each ends in an `ok` line like its neighbours. Mutants, each reverting one `arm-pass.sh` read to `fm_value`, run through `--only arm_pass`: the lane-order mutant passed 53 (green), the Approved-pick mutant passed 53 (green), and the card-sort mutant failed. Note 1 asks for the two missing cases.
- **Blast radius**: 4 files, as the body's Files list names, plus `fm_title` (assigned by the START comment). On a varied board with no duplicates (folded, quoted, single-quoted, tabbed, escaped, CRLF and non-UTF-8 titles; block and flow values; a missing `order`; a quoted `order`; an `order` with a trailing comment; a board `id`; 4 lanes × 11 cards), base and head were byte-identical in `read-board.sh`, in `arm-pass.sh` (with the non-UTF-8 cards removed, because `lease.sh list` fails on them under a UTF-8 locale at base and head alike), and in `fm_value`, `fm_title` and `card_ref` on all 49 files. `fm_title` stays linear: a 60,001-character last title folded over 20,000 lines reads in under 1 s under C and in 2 s under UTF-8, and a file with 20,001 `title:` lines reads in under 1 s. Both match `Doc.last`.
- **Population**: scoped smoke at head with `arm_pass,founding,lease,cite_as,watch,static,versions` gave 166 passed, exit 0 (the 1200-card case at 0.324 s, and the 9000-character title case, both green). `check-refs.sh`: 290 references, 0 missing. `check-sizes.sh`: 61 rows, 0 wrong.

**Hypotheses**, written before running anything, after reading the thread (the fixer's evidence comment included, because it sits in the thread). 3 of 7 held.

1. In read-board, a non-string last value falls back to the first-wins read. Held: Blocking 1.
2. `fm_last` copies `fm_value`'s CRLF blindness. Held, but it predates this change: Note 2.
3. A folded first title leaks into a second title in `fm_title`. Refuted: `got = 0` on the next column-0 line.
4. A nested, block-scalar or body `title:`/`order:` counts. Refuted: indented lines never match the key, and the `---` line ends the scan.
5. `raw` from `d.spans` breaks on a multi-line value or the board `id`. Refuted: `ls[0]` is the key line, and the `id` prints the last one.
6. The new smoke case would stay green with one of the three `arm-pass.sh` reads reverted. Held: 2 of the 3 mutants stay green (Note 1).
7. `fm_title` turns quadratic or depends on the locale now that it scans the whole frontmatter. Refuted by the timings above.
