---
schema: 1
kind: comment
created:  {at: 2026-12-01T17:48:50Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-01T17:48:50Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** At `11d05371` the round-1 blocking finding and should-fix findings 2, 3, 4, 5 and 10 are fixed, and nothing regressed. There are three new notes, none blocking.

- **Stance**: adversarial (independent reviewer, as briefed)
- **Round**: 2
- **Card**: [Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380)
- **Branch**: `handle-free-asks` at `11d05371` (reviewed `git diff 0ea0cd53..11d05371`)

**Blocking**: none.

**Notes**

1. `skills/work/scripts/lint-ask.sh` @ `11d05371` "read as an ask: a ? on line 1 or an Options: line, with two option lines, draws buttons": the app's rule is two or more option lines. On the CRLF bodies of round-1 note 7 (an `Options:` line and no `?`), the line claims the body draws buttons, but the app draws none. The CRLF violation follows on the next line either way, so this is cosmetic.
2. `lint-ask.sh` header @ `11d05371` "One line per violation on stdout": the new leading line is not a violation. The header could say a handle-free ask that fails prints it first. No caller counts lines: `post-comment.sh` and `post-ask.sh` read only the exit code, and `file-question.sh` prints the output as a warning.
3. `skills/work/references/writing.md` Short form @ `11d05371` "(a handle on line 1, none for an options ask)": it leaves out "on a gated board". A farmed agent that follows it on an older board is refused by `post-ask.sh`, which fails safe, and the pointer to § The ask carries the full rule.

Round-1 notes 7, 8, 9 and 11 are left as they were. None should block. Note 7 and the CRLF edge of note 1 always end in the CRLF violation. Note 8 is a documented limit at the edge of the label rule. Note 9 needs a broken interpreter, and `post-ask.sh` still refuses in that case. Note 11 is right to wait for card 27b2d55a. Finding 6 is out of scope, as the lead ruled.

**Checked**

- **Finding 1, the flake**: all six `hf_fail` cases now capture their output and grep a here-string. No line added to `tests/smoke.sh` pipes into `grep -q`. lint_ask ran 30 times serially in the worktree, with other smoke runs going at the same time: 30 of 30 passed 17. It also passed inside the group run.
- **Finding 2, `--for anyone` with another handle**: 39 `post-ask.sh` runs per side, main and `11d05371`, on boards at v127, v128 and unstamped.
  - Bodies led by another handle (plain, indented, tab, non-ASCII) and by the board's own handle, with options and `--for anyone`, are refused on v128. The message is byte-identical to main's ("does not address `@anyone`"), and the tree hash is unchanged.
  - A handle-free ask with options posts on v128 and writes `waiting: {for: anyone, …}`.
  - An ask led by the anyone handle posts on every board, with or without options.
  - The only results that differ from main are on v128: the handle-free ask, and a line 1 whose handle sits inside a code span. That second one agrees with the app, whose `MentionGrammar` skips code spans.
- **Finding 3, the gate**: smoke asserts the literal 128 and builds its boards from 128 and 127. Mutating the gate to 999, 129, 127 and 0 on scratch copies fails lint_ask every time (the pin for the first three; an older v114 case for 0). board_writes fails on each as well, on its own behavior and not the pin.
- **Finding 4, `writing.md`**: the Short form and the Record vs ask table now point at § The ask and no longer restate it in full. They agree with § The ask and with the v128 Mentions paragraph. README sizes: `writing.md` 2,097 and the `work` total 8,546 match `wc -w`.
- **Finding 5, the leading line**: on v128, a handle-free ask without Recap, a record holding a `?` and two option lines, and a CRLF ask each print the line first. It does not print for a clean handle-free ask (silent, rc 0), for an ask led by the anyone handle that fails (not handle-free), or for the same body on a v127 board or the unstamped board. The free path needs no human mention, so it never has a leading handle, and the line's "a ? on line 1 or an Options: line" covers every way it can be read as an ask.
- **Finding 10**: the header reads `Usage: lint-ask.sh [--shape] <file> [<board dir>]`, plus a `--shape` line with exit codes 0, 1 and 2, which agree with the script.
- **Below the gate byte for byte**: the same 1,525 bodies, main against `11d05371` on v100, v127, unstamped and no board. 6,100 runs, 0 differences in stdout, stderr or exit code. Positive control in the same session: the 59 matrix bodies on v128 differ in 18 of 59.
- **App rule**: the 59-body matrix through the compiled `AskShape.read(_:)` against `lint-ask.sh --shape` at `11d05371`: 55 agree, the same 4 differ (round-1 notes 7 and 8).
- **Gates**: `smoke.sh --only static,lint_ask,post_comment,board_writes,label_kinds` passed 73. `--only discovery,plan,lint_waiting,watch,arm_pass` passed 119. `check-sizes.sh`: 59 rows, 0 wrong. `check-refs.sh`: 272 references, 0 missing.
- **Project conduct**: no guide version string under `skills/`, no absolute path, user name, host or email in the diff, and the scripts use bash 3.2 and BSD tools only.
- **Blast radius**: 5 files, all named in the fixer's round-2 record. No churn beyond the round-1 findings.
- **Population**: every count above is given with its denominator.
