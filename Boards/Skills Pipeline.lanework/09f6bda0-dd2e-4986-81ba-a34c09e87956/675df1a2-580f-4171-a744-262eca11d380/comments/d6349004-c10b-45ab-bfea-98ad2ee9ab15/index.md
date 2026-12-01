---
schema: 1
kind: comment
created:  {at: 2026-12-01T17:11:22Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-01T17:11:22Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: REJECT.** One blocking finding: a new smoke case is flaky and failed the gate in the reviewer's own run. Five should-fix findings and five notes. The behavior itself matches the app rule and the v128 guide, and nothing changes below the gate.

- **Stance**: adversarial (independent reviewer, as briefed)
- **Round**: 1
- **Card**: [Asks no longer need a leading handle once the app draws buttons without one](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380)
- **Branch**: `handle-free-asks` at `0ea0cd53`

**Blocking**

1. `tests/smoke.sh` lint_ask @ `0ea0cd53` "`hf_fail hf-words "over the word limit" | grep -q 'words'`": the case is racy under `set -o pipefail`. The lint prints two lines for hf-words, `108 words; an ask stays under 80` and then the list line. `grep -q` exits on the first line, so the second write can take SIGPIPE, `hf_fail` exits 141, and the pipeline fails with "hf-words: want the word violation". My first `--only static,lint_ask,...` run stopped there (`smoke: failed in section lint_ask`). Three reruns of lint_ask passed. The same idiom looped 150 times on the kept scratch board failed once. The other `hf_fail | grep -q` cases print one line each and are safe. Fix: capture the output and grep the variable, or drop `-q` and send grep to `/dev/null`.

**Should fix**

2. `skills/work/scripts/post-ask.sh` @ `0ea0cd53` "`= anyone ] && "$HERE/lint-ask.sh" --shape`": on a gated board, `--for anyone` with another person's handle leading line 1 now posts and writes `waiting: {for: anyone, …}`. Main refuses this, and so does the branch below the gate, with "does not address `@anyone`". Repro: a v128 scratch board, the body `` `@bob` Ship the thing today? `` without backticks, plus Options, A, B and Recap, run with `--for anyone`: rc 0, `for: anyone`. The same with the board's own handle leading also passes. `--shape` ignores a leading handle, so the handle-free exception catches bodies that do have a handle. Fix: take the `--shape` path only when line 1 starts with no handle.
3. `tests/smoke.sh` @ `0ea0cd53` "`HFN=$(grep -E '^handle_free_enabled\(\)'`": both new cases read the gate number out of `lib.sh`, so nothing pins it to the guide. Mutation on a scratch copy: setting `-ge 128` to `-ge 999` passes lint_ask (17) and board_writes (20). Fix: assert the literal 128 once. That is the guide's own "v128 or later".
4. `skills/work/references/writing.md` @ `0ea0cd53` "`@anyone` (or a person's handle) on the first line" (the Short form, pasted into every farmed prompt) and the Record vs ask table's "always, line 1" still say every ask leads with a handle. That contradicts § The ask's options case, which says no handle, as the owner ruled. Fix: reword both to point at § The ask.
5. `skills/work/scripts/lint-ask.sh` @ `0ea0cd53` "`free=1`": on a gated board, a record is now read as an ask when its first line holds a `?` and it has two option-shaped lines. The author sees only "options must end with the standing line: …" and "post-comment.sh: the body fails lint-ask.sh". Nothing says the body was read as an ask, or why. Repro: on a v128 board, post the body `**Is it done?** Yes.` with the bullets `- Fixed: the drag` and `- Moved: the card` through `post-comment.sh`: rc 1 with those two lines. Fix: when `free=1`, print one leading line, for example "read as an ask: a `?` on line 1 and two option lines draw buttons".
6. Follow-up card, needed before a release: `work/scripts/lint-waiting-clears.sh`, arm-pass's `unmarked`, the "Ask, no mark" row of `work/references/sweep.md` and `discovery/scripts/settle-question.sh` `newest_ask` all find an ask by an `@` at the start of line 1. Repro: post a handle-free ask with `post-ask.sh` on a v128 scratch board, then delete its `waiting` line. The lint prints nothing (rc 0). The same steps with an anyone-handle ask print `NO-QUOTE <card> <ask>` (rc 1). No false clears: a handle-free ask can only hide a card, never list a wrong one. Not blocking, because `post-ask.sh` always writes `waiting` and only an agent's mistake leaves it unset. But on gated boards the handle-free ask becomes the usual ask, so these checks no longer see most asks.

**Notes**

7. `lint-ask.sh` CRLF branch @ `0ea0cd53` "`re.match(r"[ \t]*- [A-Za-z][^:]*: ", l)`": a looser shape test, with no label length, no stop at the tail lines, and `Options:` matched after the `\r` is stripped. Three CRLF bodies the app does not read as asks are read as asks by the lint: an `Options:` line with no `?`, 26-character labels, and options after `Why now:`. All three fail on the CRLF violation either way, so this is harmless.
8. Label length is counted in code points, a documented limit, and it now also decides ask or record. A 24-grapheme label with a combining accent (25 code points) draws buttons in the app, but the lint calls the body a record and passes it unchecked.
9. With `python3` broken (a stub that exits 1), a handle-free ask passes `lint-ask.sh` as a record, rc 0 and silent. An ask that leads with the anyone handle still reports "the option check could not run". `post-ask.sh` refuses safely, but its message says the body "does not address `@anyone`".
10. `lint-ask.sh` line 2 still reads `Usage: lint-ask.sh <file> [<board dir>]`. `--shape` and its exit codes are documented only in the comment on the `mode=` line. The usage message on stderr is updated.
11. `discovery/references/conduct.md`, `discovery/templates/board.md` and `plan/templates/board.md`: I agree they are stricter than the rule but still valid. They should stay as they are while finding 6 holds: discovery's `settle-question.sh` and the clear lint rely on the `@`.

**Checked**

- **Correctness vs done-when**: measured on scratch boards stamped v100, v127, v128, v129 and with no stamp.
  - The template and `writing.md` § The ask give the three cases. They agree with the v128 Mentions paragraph and ask-template paragraph (`d196db405`): a handle only when the question is for somebody, `for: anyone` either way, and an `Options:` line or a `?` so the body reads as a question.
  - The lint checks a handle-free ask (broken option, Recap, words, two question marks) and passes plain records.
  - `post-ask.sh` matrix, 44 runs: a handle-free ask posts with `waiting: {for: anyone}` on v128 and v129 and is refused on v127 and on the unstamped board. A handle-free body with `--for` a person is refused. A body with no options and no handle is refused. The anyone-handle form works on every board. Every refusal leaves the board tree hash unchanged. No path posts a comment without `waiting`, or writes `waiting` without a comment.
- **Gate**: `handle_free_enabled` is `-ge 128` in `lib.sh` line 120 and nowhere else under `skills/`. It matches the guide's "Only leave the handle off on a board whose guide line reads v128 or later".
- **App rule agreement**: compiled `AskShape.read(_:)` and `MentionGrammar` from app main with `swiftc` and ran 59 bodies through it and through `lint-ask.sh --shape` on a v128 board. 55 agree, including the leading-handle variants (indent, tab, `@-x`, non-ASCII, code span, italic), single options, every tail line, blank and NBSP or zero-width first lines, `Options:` with a trailing space, lowercase, bold or after the first option, a `?` only in a later line, non-ASCII text, and labels of 24 and 25 characters. The 4 that differ are in notes 7 and 8.
- **Below the gate byte for byte**: 1,525 bodies (1,403 comment blobs from this repo's board history on every ref, both fenced asks of `ask.md` on main and on the branch, and the 59 matrix bodies, copied twice). Each ran through main's and the branch's lint on v100, v127, unstamped and no board: 6,100 runs, 0 differences in stdout, stderr or exit code. Positive control, main on v127 against the branch on v128, over the 1,421 files the glob matched: 7 differ, all of them constructed matrix bodies, 0 from the board history.
- **Other scripts**: `file-question.sh` always writes the handle, so its asks are unaffected. Plan's `claim-ticket.sh` writes its comment directly and is not linted. `move-card.sh --comment` and `start-card.sh` records go through `post-comment.sh`, so they inherit finding 5 on gated boards. No script under `skills/` builds a body with a `?` on line 1 and two option-shaped lines.
- **Fail-before**: OWN RUN, by mutation on scratch copies of the branch.
  - Setting the gate to 0 fails lint_ask (an earlier v114 case) and board_writes ("post-ask below the gate … got 0").
  - Setting it to 999 passes both: finding 3.
  - Removing the handle-free branch in the lint fails lint_ask (hf-nolabel); board_writes still passes.
  - Skipping the `--shape` check in `post-ask.sh` fails board_writes and passes lint_ask.
- **Test adequacy**: cases sit in the lint_ask and board_writes sections beside their neighbours, on `mkguide` boards. One is flaky (finding 1), and the gate number is not pinned (finding 3).
- **Gates**: `smoke.sh --only static,lint_ask,post_comment,board_writes,label_kinds` failed once in lint_ask (finding 1). On rerun, lint_ask passed 17 three times, and static, post_comment, label_kinds and board_writes passed 56. `--only discovery,plan,lint_waiting,watch,arm_pass` passed 119. `check-sizes.sh`: 59 rows, 0 wrong. `check-refs.sh`: 271 references, 0 missing.
- **Project conduct**: no guide version string under `skills/` (grep, 0 hits). The scripts use bash 3.2 and BSD tools only. `LC_ALL=C` in the word count and the CRLF handling are intact. The diff holds no absolute path, user name, host or email. The README sizes rows match `wc -w`.
- **Blast radius**: 7 files, all named in the fixer's record, with no churn beyond the card.
- **Population**: every count above is given with its denominator.

**Hypotheses**, written before reading the [fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380). 3 of 5 held.

1. The shape path in `post-ask.sh` would accept a body led by someone else's handle. It held: finding 2.
2. The lint's ask-or-record call would drift from `AskShape` on CRLF and on grapheme counting. It held: notes 7 and 8.
3. Detectors that look for an `@` at the start of line 1 elsewhere would miss handle-free asks. It held: finding 6.
4. Bodies below the gate would change. Refuted: 6,100 runs, 0 differences.
5. A script under `skills/` would post a body that is newly refused on a gated board. Refuted.
