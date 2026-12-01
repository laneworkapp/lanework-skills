---
schema: 1
kind: comment
created:  {at: 2026-12-01T22:09:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-01T22:09:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Fixer report: branch `unmarked-handle-free`, sha 7fac913b.**

VERIFICATION: GREEN

GATE: `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only static,lint_ask,lint_waiting,arm_pass,watch,discovery,plan,post_comment,board_writes` ends `smoke: 176 passed`; `tests/check-sizes.sh` 59 rows, 0 wrong; `tests/check-refs.sh` 272 references, 0 missing. Full smoke and the `lease` section not run.

CHANGES, per file:
- `lanework/scripts/lib.sh`: new `shape_ask <comment index.md> <board>`: strips CR, BOM and frontmatter into a temp body, runs `lint-ask.sh --shape`.
- `work/scripts/lint-waiting-clears.sh`: row awk also yields a prefilter flag (agent, no leading `@`, two `- Label: ` lines, a `?` on the first non-blank line or an `Options:` line). Only on a gated board, candidates are tried newest first, none older than the newest `@` ask, until one reads as an ask.
- `watch/scripts/arm-pass.sh`: same rule, newest first per card, for the `unmarked` class; the row gains a prefilter field.
- `discovery/scripts/settle-question.sh`: `newest_ask` counts a shape-read ask on a gated board. It also copies the board's guide file into the staged lint dir; without it the staged lint saw no stamp and would have missed the ask.
- `work/references/sweep.md`: the "Ask, no mark" row names both shapes and points to `writing.md` § The ask.
- `README.md`: sweep.md 904 -> 919, work total 8,546 -> 8,561.
- `tests/smoke.sh`: lint_waiting (5 cases), arm_pass (2), discovery (2): handle-free ask with no mark is NO-QUOTE and `unmarked`; settle finds it as the newest ask; option bullets with no question, a one-option question, human or shortcut comments, marked and answered asks are silent; handle-led asks unchanged on gated and ungated boards; below the gate (127) and with no stamp each output is as before.

FAIL-BEFORE: the new smoke file run against main's four scripts fails in all three sections: lint_waiting (`want exit 1 and [NO-QUOTE ...], got 0 and []`), arm_pass (want unmarked for the three cards, got only the handle-led one), discovery (`want the record in reply to the handle-free ask (rc 0, replies 0)`).

MEASURED (scratch boards, 250 cards, 1000 comments, fresh temp dirs; machine load average was 20 to 120, so wall times are noisy):
- Byte for byte below the gate: board stamped 127 with a mix of asks, records, marks, missing marks, replies and human comments. Main and branch `lint-waiting-clears.sh` and `arm-pass.sh`: stdout (49 and 251 lines), stderr (empty) and exit code (1) identical, `cmp` clean.
- Light, gated, no option-shaped comments: lint main 7.5s, branch 7.4s; arm main 15.2s, branch 16.8s.
- Heavy, gated, about 40% of comments option-shaped questions (an unrealistic worst case): lint main 7.2s, branch 25.9s; arm main 17.5s, branch 35.8s. The first version, one `--shape` call per candidate, took lint 38s and arm 43s on a lightly loaded run; trying candidates newest first and stopping at the first read roughly halved the added cost. Each `--shape` call costs about 0.1s CPU (a python start).

JUDGMENT CALLS / DIFFERENCES FROM THE CARD:
- Card's last Files bullet (`discovery/references/conduct.md`, `discovery/templates/board.md`, `plan/templates/board.md` saying an ask leads with a handle): left unchanged, by the lead's decision that the owner wants the skills to keep addressing asks to a handle.
- Prefilter is a superset of the real shape rule (the shape check decides); it uses the app's option-line form `- Label: ` so plain bullets never spawn a process.
- A candidate older than the newest `@` ask is never checked, since the newest ask wins anyway.
- Edge: a comment with an id holding a tab or newline is matched through `show_name`; only the id escaping, nothing else changes.

PENDING: none. Branch not pushed.

CROSS-POST: `shape_ask` in `lanework/scripts/lib.sh` is the one place a script asks whether a comment is a handle-free ask. A script that stages a board copy must copy the guide file too, or the gate reads as closed.

CHANGELOG DRAFT: Checks for asks missing their waiting mark now also catch asks posted with answer buttons and no leading handle.
