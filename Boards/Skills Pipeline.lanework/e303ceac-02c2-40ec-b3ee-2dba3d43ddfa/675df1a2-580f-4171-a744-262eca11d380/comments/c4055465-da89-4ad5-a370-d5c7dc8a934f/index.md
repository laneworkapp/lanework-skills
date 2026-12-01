---
schema: 1
kind: comment
created:  {at: 2026-12-01T16:47:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-12-01T16:47:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Built on branch `handle-free-asks`, commit `0ea0cd53`: an ask with options needs no leading handle on a board whose guide line is at the gate; everything below the gate is unchanged.**

**Changed**
- `lanework/scripts/lib.sh`: `handle_free_enabled <board>`, cite_enabled's shape, true from guide line number 128 (read from the stamp, false below or with none). The number lives only in that one line.
- `work/scripts/lint-ask.sh`: on a gated board a body is also an ask when it has two or more option lines and reads as a question (a `?` on the first non-blank line, a leading handle, or an `Options:` line above the first option). It then gets every check but the handle on line 1. A named person still needs their handle on line 1. A body with no options is an ask only through a mention. The option scan became a function that also reports the app-shape marker; the CRLF case still reports one violation. New `--shape <file> <board>` mode (exit 0 when handle-free ask on a gated board). Below the gate: byte-identical output.
- `work/scripts/post-ask.sh`: on a gated board `--for anyone` with no handle on line 1 is accepted when `lint-ask.sh --shape` says so; `waiting: {for: anyone, ...}` is written as before. `--for <person>` always needs that handle on line 1.
- `work/templates/ask.md`, `work/references/writing.md` § The ask: the three cases (options: no handle; named person: handle leads; no options: keeps the anyone handle), gate named by pointing at `handle_free_enabled`, no guide version string anywhere under `skills/`.
- `tests/smoke.sh`: 28 new checks across two new `ok` lines in lint_ask (gated and ungated scratch boards) and one in board_writes (post-ask).
- `README.md`: Sizes rows (writing.md 2,083, ask.md 345, work total 8,532 words).

**Judgment calls**
- `--for anyone` with the anyone handle on line 1 keeps working on every board (the form for an ask with no options, and still valid for options asks). Documented in post-ask.sh's header.
- The lint treats a gated body that names someone else mid-sentence AND reads as an ask as an ask: that person must lead line 1 (the several-people rule applies), same as on an ungated board.
- A CRLF handle-free ask is still read as an ask (so it gets the CRLF violation) via a CR-stripped shape check.
- The tests read the gate number out of lib.sh, so a changed number needs no test edit.

**Measured**
- `bash tests/smoke.sh --only lint_ask,post_comment,label_kinds,discovery,plan,static,board_writes`: 132 passed, 0 failed.
- `tests/check-sizes.sh`: 59 rows, 0 wrong. `tests/check-refs.sh`: 271 references, 0 missing.
- Fail-before: the broken-option handle-free ask (Hold-style bare bullet) exits 0 on the old lint (read as a record) and 1 on the new, with the option-shape violation.
- Regression scan: 1,473 comment bodies from the board history on main, each linted by the old and new scripts on a gated and an ungated scratch board: 0 differences in output or exit code. Both fenced asks in `templates/ask.md` pass on gated and ungated boards.
- Full smoke not run, as instructed.

**Other skills (reported, not changed)**
- `discovery/references/conduct.md` line 5, `discovery/templates/board.md` line 17 and `plan/templates/board.md` line 20 say an ask carries the anyone handle (or the person's) on its first line. Still valid on every board, but now stricter than the rule for options asks.
- `discovery/scripts/file-question.sh` always writes the handle on line 1 and `waiting.for`; valid, no change needed. `discovery/references/rounds.md` points at work's ask template.
- `work/references/sweep.md` line 26 and `work/scripts/lint-waiting-clears.sh` find an ask by `@` starting line 1. A handle-free ask is missed by the "ask, no mark" sweep and by the clear lint (the `waiting` mark itself is still written). Needs a follow-up card.
- `work/scripts/post-comment.sh` lints through lint-ask.sh, so on a gated board a record holding two option-shaped lines and a `?` on line 1 is now linted as an ask (the card's accepted risk).
- `watch/references/responding.md` points at post-ask.sh; no change needed.

**Differs from the card**: nothing in scope. The final gate number may differ from the guide; it is one line in lib.sh.

**Changelog draft**: Asks with answer buttons no longer need a leading handle on boards from the newer guide; named people and no-option asks keep theirs.
