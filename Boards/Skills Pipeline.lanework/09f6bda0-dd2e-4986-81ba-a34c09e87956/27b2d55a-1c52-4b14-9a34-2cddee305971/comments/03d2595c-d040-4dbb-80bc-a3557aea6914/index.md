---
schema: 1
kind: comment
created:  {at: 2026-12-01T23:12:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-01T23:12:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Fixer report, round 2: branch `unmarked-handle-free`, sha 35db2b69 (round 1 was 7fac913b).**

VERIFICATION: GREEN

GATE: `tests/smoke.sh --only static,lint_waiting,headers,usage_guard` ends `37 passed` on the final tree. The wider `--only static,lint_ask,lint_waiting,arm_pass,watch,discovery,plan,post_comment,board_writes,headers,usage_guard` ended `186 passed` just before the last header-comment edit. `lint_waiting` (27), `arm_pass` (35) and `discovery` (45) each passed 10 of 10 serial runs. `check-sizes` 59 rows, 0 wrong; `check-refs` 272 references, 0 missing.

CHANGES:
- Blocking, `lint-waiting-clears.sh`: a candidate is flagged only with a UTC stamp, so a comment with an offset stamp or no created.at is no ask (as for an `@` ask on main) and orders nothing. The candidate list splits on `\037` (not IFS whitespace, which dropped the empty field) and each path is checked with `[ -f ]`, so `shape_ask` never gets an empty path and no path meets a stamp. `arm-pass.sh` already needed a UTC stamp; `settle-question.sh` passes real paths, and a stampless handle-free comment sorts oldest there, as a stampless `@` ask does on main.
- Prefilter, all three scripts: a `?` or `Options:` anywhere plus two option-shaped lines, so a miss can only come from `--shape`. Covers a first line of only U+00A0 or U+200B and `Options:` followed by U+00A0.
- `settle-question.sh`: stages both CLAUDE.md and AGENTS.md, so `newest_ask` and the staged lint read the same gate.
- `lib.sh` `shape_ready`: when `lint-ask.sh` or python3 is unavailable, one stderr warning per run (`LW_SHAPE_WARNED` carries it to child scripts), no handle-free ask read, no abort, no false ask. Choice: in `settle-question.sh` the warning comes from its own preflight, outside the lint's merged output, so it never turns a valid settle into a refusal; handle-led asks do not need python3 and are unaffected.
- `sweep.md` row names `handle_free_enabled`; README Sizes 917 and 8,559.
- Left out as asked: the BOM note for `arm-pass.sh`.

TESTS (fail-before shown on the round-1 scripts): lint_waiting 3 new (offset and unstamped candidates with no stderr, the three Unicode bodies, python3 missing), arm_pass 1 (offset stamp and Unicode bodies), discovery 2 (CLAUDE.md at the gate, and CLAUDE.md unstamped with AGENTS.md at the gate, each after a Recap click with a newer handle-free ask; stampless candidates beside the ask settle with rc 0 and no stderr). Round 1 gave `lib.sh: line 129: : No such file or directory` and `newest ask is ... record has no answer to it`.

MEASURED, scratch boards of 250 cards and 1000 comments:
- Below the gate, main vs branch, stdout, stderr and exit code identical (`cmp`), with candidates holding offset stamps, no created.at, BOM, CRLF, U+00A0 and fractional seconds: guide 127, 100 and unstamped. Lint 62 lines, rc 1, stderr empty each time; arm pass 263 lines (264 unstamped), rc 0, stderr empty.
- Gated (guide 128), 62 option-shaped comments (about 5%), three runs each: lint main 7.11, 7.43, 7.31s, branch 11.68, 10.48, 10.55s; arm pass main 15.25, 15.65, 15.51s, branch 19.74, 19.69, 19.99s. About 3 to 4s more, about 60ms per shape check. Machine load was 10 to 14.

PENDING: none. Branch not pushed.

CHANGELOG DRAFT: Checks for asks missing their waiting mark now catch asks posted with answer buttons and no leading handle, and skip comments with no usable timestamp.
