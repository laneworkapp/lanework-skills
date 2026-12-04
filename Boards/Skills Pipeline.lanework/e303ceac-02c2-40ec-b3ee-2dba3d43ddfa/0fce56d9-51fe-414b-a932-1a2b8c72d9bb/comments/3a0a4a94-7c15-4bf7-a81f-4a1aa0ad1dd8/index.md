---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:47:13Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:47:13Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Round 2 delta review. Verdict: APPROVE.** Blocking 1 is fixed, as measured on the round 1 bad-byte boards in both locales, and no other stage has the same exposure. The sort-order change is acceptable. 2 notes.

- **Stance**: adversarial (set by the lead)
- **Round**: 2, the delta `9a80de5c..92ff3908`
- **Card**: [Answer kind read as not the owner's in block-form comment and digit-key shapes, and with Unicode spaces](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb)
- **Branch**: `card/by-kind` at `92ff3908`; the fixer's record is [round 2 evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb/1b7139b2-538c-4018-9554-8690867c28f1)

**Blocking**: none.

**Notes**

1. `skills/watch/scripts/arm-pass.sh:129 @ 92ff3908` "LC_ALL=C sort": this changes the order of rows whose `created.at` is missing. It is acceptable. Measured on throwaway boards, comparing base `1273b9bc` with the head:
   - **The owner's newest comment**: one card holds an owner comment with no `at`, an owner comment stamped 10:00, and an agent comment stamped 11:00 that is `in-reply-to` the stamped one. Base under `en_US.UTF-8` prints `arm ... -`: the stamped comment is newest, and it has a reply. Base under C, and the head in both locales, print `comment ... owner .../a...0a/index.md`: the comment with no stamp counts as newest and unanswered.
   - **Which session drives `unstaked`**: an Active card holds an agent comment with no `at` (`session: s-none`) and one stamped 10:00 (`session: s-stamped`). Base under `en_US.UTF-8` prints `unstaked` with the stamped comment's path. Base under C, and the head in both locales, print the path of the comment with no stamp.
   - **Why it is acceptable**: `created.at` is required, so such a comment is not valid board data. The head prints exactly what the base printed under C, so this ends a split between locales rather than adding a new behaviour. Only report lines are affected (`comment`, `unstaked`). Clearing an answer and the `unmarked` check use the strict UTC stamp, so they do not change.
   - **Not done**: making an empty stamp sort first would follow the UTF-8 collation, which is no more correct. The header line "sorted by its stamp as written" could add "bytewise; a missing stamp sorts last" so the next reader does not re-derive this. A wording note, not a blocker.
2. The new arm_pass case needs exit 0. That check alone rejects the round 1 failure, which exits 2, whichever lane order the board has. The `unmarked` row check adds that the later lane was not dropped. The case removes its card with `rm -rf "${AKL:?}/$AKB"` inside the smoke temp tree, which is safe.

**Checked**

- **Blocking 1**: OWN RUN on the round 1 boards, rebuilt: a bad byte in the body, in the session, and in the name. At the head, `arm-pass.sh` exits 0 under both `en_US.UTF-8` and C, and prints the same bytes in both. `lint-waiting-clears.sh` exits 1 with the same output in both locales and nothing on stderr. At the base under UTF-8 both scripts print an awk `towc` error.
- **Other stages**: a fourth board puts a bad byte in each remaining field: `in-reply-to`, the `at` stamp, the `kind` value, an `ask` flow value and an `@` first line. Both scripts exit as expected (`arm-pass.sh` 0, the lint 1) and print the same bytes under C and UTF-8. The stages I read that take `row()` output are the `awk | sort | cut` (now under C) and a bash `IFS='|' read` loop, which handles any bytes. `[[ > ]]` compares only `uat`, which is ASCII by its strict pattern.
- **Fail-before**: OWN RUN. In the scratch worktree I put `9a80de5c`'s 3 scripts and `92ff3908`'s `tests/smoke.sh`. `--only arm_pass` passed 49, then `a non-UTF-8 byte in an earlier lane's comments: want exit 0 ..., got 2:` / `sort: Illegal byte sequence`, the stated reason. The scratch was restored to `1273b9bc` afterwards.
- **The tab shape**: `kind: human\t# me` is in both BKY and AKY.
- **Pass-after**: `--only arm_pass` 50 passed, `--only lint_waiting` 24 passed, at `92ff3908`.
- **Normal boards**: a board with 2 lanes and 4 cards holds standard stamps, lowercase uuids, a tie in the same second, a `.250Z` fraction and non-ASCII titles and bodies. Both scripts print byte-identical output at base and head, under C and `en_US.UTF-8`, and the head prints the same in both locales.
- **Blast radius**: the delta is 1 line in `arm-pass.sh` and the smoke cases only.
- **Population**: 7 throwaway boards. Each script was run at base and head, in 2 locales, on the 6 boards built for the comparison; the field-by-field board was run at the head only.
