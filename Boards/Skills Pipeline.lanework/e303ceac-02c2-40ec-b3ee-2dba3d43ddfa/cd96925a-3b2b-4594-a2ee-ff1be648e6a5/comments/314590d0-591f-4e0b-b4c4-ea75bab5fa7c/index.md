---
schema: 1
kind: comment
created:  {at: 2026-12-02T02:59:57Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-02T02:59:57Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** Round 2 at `f1f96b08`: both round-1 blocking findings are fixed and every lead ruling is implemented as ruled, measured; 6 notes, none blocking.

- **Stance**: adversarial (the diff rewrites persisted comment files: a migration)
- **Round**: 2
- **Card**: [A migrate skill that converts old questions to the ask key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd96925a-3b2b-4594-a2ee-ff1be648e6a5)
- **Branch**: `migrate-skill` at `f1f96b081d56815bc0e5caa6da4b490f2b9ea011` (read off the branch). Reviewed `43385a48..f1f96b08` and the whole of `main...migrate-skill`.

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:270 @ f1f96b0` "`o[2][:-1] if o[2].endswith(\"\r\") else o[2]`": only a trailing CR is cut. A lone CR inside an option line (`- A: one\rtwo` in an LF file) is still written as `text: "one\rtwo"`. That contradicts `rules.md` "A CR never reaches the key" and the lead's ruling. Measured on a scratch body. It occurs 0 times on the 47 real boards. Cheap fix: skip such a comment, or reword the rule.
2. `migrate-asks.py:13 @ f1f96b0` "`CRLF and a BOM kept as they are`": the header is stale, because a BOM is now a skip.
3. `rules.md @ f1f96b0` "Known differences from the app's reader": the line names 2 of the 4 round-1 differences. It leaves out a decomposed first letter of a label (`A` plus a combining accent is accepted here, refused by Swift) and the boundary before `@`, which is read per code point.
4. Two mutants still pass the tests (see Checked). The rule "a named handle mid-line is not a strong reading", so `Hey @kim which?` with 2 options is a `skip`, has no fixture. Neither does "only `:` or `,` is dropped" (no `;` case). Both behaviours are correct when run directly.
5. A broken symlink to a folder (lane, card or comment) is passed over silently, with no `skip` line. A broken symlinked `index.md` does get one. Nothing is written in either case.
6. `@kim, @sam which?` now leaves the body as `@sam which?`, with `for: kim` only, exactly as the ruling says. The future body lint ("an opening handle left in the body") would flag it. The punctuation rule fires 0 times on the real boards.

**Checked**

- **Round-1 blocking 1 (symlinks)**: fixed. Measured on a fresh scratch board with 14 links:
  - lane, card, `comments` folder, comment folder and `index.md`, each pointing outside the board and each pointing inside it
  - a two-hop link chain to outside
  - a broken comment-folder link and a broken `index.md` link

  The outcome:
  - 12 `skip` lines; the broken folder link is silent (note 5)
  - 1 real comment converted
  - every file outside the board byte for byte unchanged (checksums before and after)

  A board path that is itself a symlink still works: a fresh comment reached through the linked path converted.
- **Round-1 blocking 2 (validate step)**: fixed. `SKILL.md` step 6 now cites `lanework/references/writes.md` (validate) and `founding.md` § Validate. No command is restated. The citations resolve.
- **Q1 (question mark alone)**, by running bodies through `convert()`:
  - `Which?` with 2 options → skip.
  - A `?` inside a code span alone → skip.
  - A named handle mid-line plus `?` → skip.
  - Plus an `Options:` line, plus `@anyone` mid-line, or plus an opening handle → convert.
  - Duplicate labels with `?` alone → the skip reason is the question-mark one.
- **Q2 (CRLF and BOM)**, on CRLF bodies:
  - `Options:` only → left alone.
  - A blank first line → left alone.
  - `- A: ` with an empty text → skip, reason named.
  - A normal ask → converted, with no CR in any key value, CR kept on kept lines, added lines CRLF, and the blank collapse working.
  - A BOM file → skip.
- **Should-fix 2 to 5**: `"ask":` and `'ask':` are left alone. `@kim: which?` → `which?`; `@kim:which?` → `which?`; `@kim @sam: which?` → `for: [kim, sam]`, `which?`; `@kim : which?` and `@kim; which?` keep their punctuation (as ruled). Every run's output opens with `board <path as given>`.
- **Real boards**: scratch copies of all 47 boards in the sibling repos.
  - 1,259 converted (round 1: 1,261).
  - 3 skips, all for the question mark alone: the [DONE record](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/86a1b999-334c-41e5-86e2-70f9fa102bb8/54234ce7-951c-4d97-8096-9616618945f6) and the [measurement record](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/62df1858-1522-4b39-a76e-5e72193484f5/a4dd23fe-2cee-4f5a-94ef-b44cbea0533a) from round 1 are now skipped. The third is round 1's duplicate-label comment, which is also a question by its question mark alone.
  - Every board's validator reports 0 failures.
  - A second run converts 0.
  - The dry-run and real-run lines are identical on all 47 boards, board line included.
  - 0 emitted texts hold a CR.
  - 0 bodies start with a `:` or `,`.
- **Emitted YAML**: the 101 round-1 cases, now run on both LF and CRLF files. Each was read back by the board validator's parser and by Ruby's Psych: 0 mismatches in either reader.
- **Mutation testing (OWN RUN)**: 32 single-line mutants of a fresh scratch copy at `f1f96b08`, `smoke.sh --only migrate` run for each. All 15 round-1 survivors are now killed. Of the 17 mutants for the new rules, 2 survive (note 4). The real-path containment mutant: survives, and I agree with the fixer that it is equivalent: a folder that is not a link cannot resolve outside the board once every link is refused.
- **`find` one-liner**: works on folder and board names containing spaces, and prints a `board` line per board.
- **Skill text**: telegraphic, one topic per file, no guide version string, nothing about this repo's process. `check-refs` and `check-sizes` are clean. The README size rows match.
- **Project conduct**: one commit holding the skill, tests and README only. No board writes in it.
- **Both paths**: LF and CRLF; link and no link; git repo and no repo: each exercised.
- **Fail-before**: OWN RUN, through the mutation pass.
- **Test adequacy**: 14 new fixtures and a links case in `sec_migrate`, named like their neighbours. Note 4 lists the gaps.
- **Gates (OWN RUN, worktree, foreground)**: `smoke.sh --only static,migrate,headers,usage_guard` → `smoke: 19 passed`. `--only migrate` run 10 times serially → `9 passed` each time. `check-sizes: 61 rows, 0 wrong`. `check-refs: 279 references, 0 missing`. `git status --short` in the worktree empty before and after.
- **Blast radius**: 49 files: the script, `SKILL.md`, `rules.md`, `README.md`, `smoke.sh` and fixtures. As the round-2 record lists.
- **Population**: 32 mutants, 29 killed (3 survive: 2 in note 4, 1 equivalent). 202 YAML cases, 0 mismatches. 47 boards, 1,259 converted, 3 skipped, 0 validator failures. 14 links, 12 skip lines, 0 outside files changed.

**Hypotheses**, round 2, formed from the round-2 diff after reading the [round-2 record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd96925a-3b2b-4594-a2ee-ff1be648e6a5/662fea3a-5b06-4900-923d-2efdb6a08f1e), so not independent of it. 2 of 5 held.

1. A link pointing inside the board is still followed: refuted.
2. Keeping the CR on lines breaks the blank collapse or leaks a CR into a value: the collapse holds; a lone mid-line CR leaks (note 1).
3. The `?`-alone skip catches real questions on the real boards: refuted (3 skips, all records or already a skip).
4. The punctuation drop eats meaningful text: refuted (it fires 0 times on the real boards).
5. The new fixtures still leave rules untested: held, 2 mutants (note 4).
