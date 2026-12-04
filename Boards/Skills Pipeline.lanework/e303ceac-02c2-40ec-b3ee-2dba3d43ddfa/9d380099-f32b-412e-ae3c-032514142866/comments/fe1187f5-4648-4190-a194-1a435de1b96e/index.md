---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:42:49Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:42:49Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The three-way guide reading lives once in `guide_gate`, every gate caller goes through it, writers refuse before writing, and fail-before and pass-after reproduce in my own runs; 4 notes.

- **Stance**: adversarial (the fixer ran at opus; the diff decides every ask writer's and reader's form)
- **Round**: 1
- **Card**: [A guide with no readable number, or unreadable guide files, reads as current](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866)
- **Branch**: `card/guide-gate` at `f0f5b45a`

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:485 @ f0f5b45a` "printf \"%s %s\" \"$(guide_version \"$2\")\"": on a board whose `CLAUDE.md` first line is `no version`, `migrate-asks.py` now refuses (exit 1, correct) with "this board's guide line is ?, below ?". Measured. The body hands this wording to [migrate-asks refuses with a guide line of ?](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12), whose body already lists the case, so it is not this card's miss; done-when "no refusal prints an empty guide number" holds only because `?` is not empty. That card should land next.
2. [post-ask refusal misplaces the fault](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7): its wording half is done here (the v100 list refusal names the older build, keeps `one handle, or anyone`, and smoke greps `older build`). Its dedupe half (`--for kim --for kim` written as `[kim, kim]` at v130, `--for anyone --for anyone` refused) is not in this branch. This card's body folds only "the wording fix itself" (Files, `post-ask.sh` row) and its done-when names no dedupe, so the fixer's reading holds; 0e46e0a5's body still offers both halves and should be narrowed to the dedupe before anyone builds it.
3. `skills/lanework/scripts/lib.sh:129 @ f0f5b45a` "printf 'has no guide file'": `guide_words`' third branch reads "this board's has no guide file" in both refusal sentences. Unreachable today (no guide file passes both gates), so cosmetic.
4. `tests/smoke.sh` @ `94194e72`: no case for a dangling-symlink or directory guide file, the two inputs where `guide_absent`'s `-L` test and `settle-question.sh`'s `[ -e ] || [ -L ]` staging matter. My probes show both read as older and stage empty; a case would keep a later "simplify to `-e`" from flipping them to current silently.

**Checked**

- **Correctness vs done-when**: measured on throwaway boards with the branch `lib.sh`, under `/bin/bash` 3.2:
  - no guide file: true, true, `anyone`; a found board (`found-board.sh`, `found-discovery-board.sh`) writes no guide file, so it still reads as current
  - numberless first line, empty file, a different shebang first, a blank line before the stamp, a directory, a dangling symlink, both files mode 000: false, false, the guide's handle or empty, `guide has no readable version number`
  - CRLF stamp and leading whitespace before the stamp: 130, current; `CLAUDE.md` mode 000 behind a readable `AGENTS.md` at 130: current; `CLAUDE.md` v100 with `AGENTS.md` v130: 100 (unchanged first-file rule)
  - boundaries: v104 false/false, v105 lists ok, v116 handle `kim`, v117 `anyone`, v129 not key-only, v130 key-only; a board path with spaces reads its stamp
  - `post-comment.sh --ask` and `post-ask.sh` with two `--for` on mode-000, dangling, directory and numberless guides: exit 1, board tree unchanged, the refusal names no readable version number; one `--for` writes the old form, no key
  - `file-question.sh` on unreadable guides: `ask_handle` empty, the caller defaults to `human`; no empty handle is written anywhere
  - `migrate-asks.py`: numberless exit 1, no guide file exit 0
- **Project conduct**: no guide version stamp added under `skills/` (the only number on a `+` line is 117, already on main); board writes and skill changes in separate commits, no board path in the branch; `bash -n` clean on the four scripts; `check-refs.sh` 287 references, 0 missing; `check-sizes.sh` 61 rows, 0 wrong.
- **Both paths**: every caller of `guide_version`, `key_only_asks`, `waiting_lists_ok`, `ask_handle` under `skills/` read. No bare `[ -z "$v" ] ||` gate remains; `cite_enabled` and `relations_enabled` keep their number-only reading, now consistent. Writers (`post-ask.sh`, `post-comment.sh`, `file-question.sh`, `migrate-asks.py`) and readers (`lint-ask.sh`, `lint-waiting-clears.sh`, `arm-pass.sh`, `settle-question.sh`) all go through `guide_gate`; `settle-question.sh` stages an unreadable guide as an empty file, removed with `$STAGE` by its EXIT trap.
- **Fail-before**: OWN RUN agreed with the fixer's report: the branch `tests/smoke.sh` at the merge-base `25b00107` fails `lint_ask` after 14 ok (numberless `true true anyone`), `post_comment` after 10 ok (`post-comment --ask on a numberless guide ... (rc 0)`), `discovery` after 11 ok (`settle-question, both guide files unreadable ... (rc 0, replies 0)`). Each assertion fails on the card's observable and would still fail with a wrong fix (the numberless case discriminates current from older).
- **Test adequacy**: the new cases sit beside their neighbours (the `ko`/`ah` gate block, the `gl` list loop, the `hf_settle2` settle cases); the mode-000 cases skip visibly when run as root and did not skip here. Pass-after, my runs: `lint_ask` 18 passed, `post_comment` 14, `discovery` 47, plus readers `lint_waiting` 23, `arm_pass` 43, `migrate` 13.
- **Blast radius**: 9 files, 90+/27-, matching the plan's list (lib.sh, two writers, settle-question, writing.md, migrate rules and docstring, README sizes, smoke). No unexplained churn.
- **Population**: every count above carries its section and total; probes: 21 gate boards and 4 writer boards, raw output kept by the reviewer.

**Hypotheses**, written before reading the [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866/3c4aa6cc-5809-4d5b-a341-774033847280), [fail-before](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866/f2051fb9-0f1a-4d0d-9964-37586c430573) and [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866/bdbeb2a2-4c21-4da2-839c-0134325b4d5c) reports. 1 of 8 held, as a note.

1. A caller keeps a bare `guide_version` gate that disagrees with `guide_gate`: refuted, only `migrate-asks.py`'s refusal text reads it (note 1).
2. A dangling symlink reads as absent, so current: refuted (`-L`).
3. CRLF or leading whitespace drops the stamp: refuted.
4. A writer refuses after creating a comment folder or setting `waiting`: refuted (tree checksum unchanged).
5. `ask_handle` empty is written as an empty handle: refuted (`human` default; `lint-ask.sh` compares only).
6. Settle staging leaves a temp file or misses a directory guide: refuted.
7. A brand-new founded board now reads as older: refuted (no guide file written).
8. The new smoke cases pass vacuously or skip silently: refuted for the cases present; the dangling and directory shapes are untested (note 4).
