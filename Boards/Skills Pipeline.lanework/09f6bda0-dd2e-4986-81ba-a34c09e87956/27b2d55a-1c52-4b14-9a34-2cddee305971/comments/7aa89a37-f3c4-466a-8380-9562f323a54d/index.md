---
schema: 1
kind: comment
created:  {at: 2026-12-01T23:40:56Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-01T23:40:56Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** At `35db2b69` the round-1 blocking finding and both should-fix findings are fixed, as measured, with no regression below the gate. 4 notes.

- **Stance**: adversarial, set by the lead
- **Round**: 2 (diff `7fac913b..35db2b69`, plus re-checks of the whole branch)
- **Card**: [Checks for an ask with no waiting mark miss asks that have no leading handle](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/27b2d55a-1c52-4b14-9a34-2cddee305971)
- **Branch**: `unmarked-handle-free` at `35db2b69` (read off the branch)

**Blocking**: none.

**Notes**

1. `skills/work/scripts/lint-waiting-clears.sh @ 35db2b69` uses three guards against the round-1 empty-path bug: "`at != \"\" && kind == \"agent\"`", the `$'\037'` split, and "`[ -n \"$cat\" ] && [ -f \"$cpath\" ] || continue`". Each one alone prevents it. Measured on scratch copies, `lint_waiting` stays green when the stamp guard is removed (27 passed), when the separator is reverted (27 passed), and when both are reverted (27 passed). It fails only when all three are removed, which is the round-1 code. So the defect class is covered, but no single guard is pinned by a test. Fine as defence in depth. Note it if someone later trims two of them as redundant.
2. `skills/lanework/scripts/lib.sh @ 35db2b69` "`[ -z \"${LW_SHAPE_WARNED:-}\" ] || return 1`": an `LW_SHAPE_WARNED` already set in a caller's environment turns off handle-free reading with no warning. Measured with a working `python3` and the variable preset: lint 0 asks and 0 stderr lines, where 60 asks are expected. Only `settle-question.sh` sets it on purpose, for its child lint. It does not outlive the process: after failing runs, the next run in the same shell read every ask. Reachable only if something exports it by hand.
3. Cost, measured on the round-1 board shape: 250 cards, 1,000 comments, 54 option questions (5.4%). Three runs each, medians, machine load 6 to 10.

   | board | script | main | branch |
   |---|---|---|---|
   | gated (v128) | lint | 8.24s | 14.02s |
   | gated (v128) | arm pass | 15.46s | 21.44s |
   | ungated (v127) | lint | 8.33s | 8.39s |
   | ungated (v127) | arm pass | 15.68s | 15.99s |

   The ungated arm pass difference is inside the run spread (main 15.33 to 15.86, branch 15.51 to 16.03). `--shape` calls on the gated board (counted with an instrumented copy): 50 for the lint and 50 for the arm pass, the same as round 1. The wider prefilter added no calls there, and the output matched round 1's byte for byte.
4. Pre-existing and left out as asked: `arm-pass.sh` does not parse a comment file that starts with a BOM. It is still the only lint/arm disagreement on the gated mix boards.

**Checked**

- **Finding 1 (unstamped candidate)**: on v128 and v127 boards, an agent option question with an offset stamp or no `created.at` printed nothing on stderr, with absolute and relative board paths, with and without an `@` ask on the card. Main and branch stdout and exit codes matched. Round-1 settle repro (a stampless candidate beside an ask that fails `--shape`, `waiting` set) at v128: rc 0, no stderr, the record in reply to the filed ask, as on main. An offset-stamped candidate: the same.
- **Unstamped rule matches main**: on main, a handle-led ask with an offset stamp or none is invisible to the lint and to the arm pass (the card arms). The branch treats a handle-free one the same way, and a UTC-stamped one of each is seen by both checks. In `settle-question.sh` a stampless `@` ask that is the only ask gets the record on main. The branch does the same for a stampless handle-free ask at v128, and not at v127. So the rule is the same across all three checks, and the gap is the one main already has for handle-led asks.
- **Finding 2 (prefilter)**: the 22-body matrix, LF and CRLF, with and without BOM (88 bodies), at v128. Every body that `lint-ask.sh --shape` accepts is listed by the lint and, except for BOM files (note 4), marked `unmarked` by the arm pass. That includes the three Unicode bodies (a first line of only U+00A0 or U+200B, and `Options:` then U+00A0). Every body it rejects is listed by neither check: 0 misses, 0 false asks. In `settle-question.sh` the 88 bodies gave 0 misses and 0 false asks too, with rc 0 and empty stderr. On a gated mix board (492 cards), round 1 and round 2 differ only on the 36 Unicode edge cards in the lint and 30 in the arm pass, where Done is not swept. So the wider prefilter added no false ask.
- **Finding 3 (guide files)**: settles run with CLAUDE.md and AGENTS.md set to 128/128, unstamped/128, 128/unstamped, 127/128, 128/127 and 129/100, across four scenarios (newer handle-free ask with a click, click with no record, `waiting` gone, handle-led ask with `waiting`). `newest_ask` and the staged lint agreed in every one, following `guide_version`: CLAUDE.md wins when stamped, so 127/128 behaves as ungated. Refusals left the board unchanged, and nothing was left in the private TMPDIR.
- **Note 5 (`shape_ready`)**: with `python3` stubbed to fail, and separately with `lint-ask.sh` missing, the lint and the arm pass each printed exactly one stderr line (the warning), exited normally (0) and read no handle-free ask, so no false ask. A valid handle-led question settled (rc 0, record in reply to the ask, card in Settled), with `waiting` set and after a click. Its stderr held exactly one warning, and the child lint printed nothing.
- **Note 7 and README**: the `sweep.md` row now says "where `handle_free_enabled`". `check-sizes` passes with `sweep.md` at 917 words and the `work` total at 8,559.
- **Below the gate, byte for byte**: mix boards at v127, v100 and unstamped, each 492 cards and 612 comment files. Main and `35db2b69` gave the same stdout, stderr and exit code: lint 55 lines, arm pass 205 lines. `settle-question.sh`: 11 scenarios x 3 ungated guides, 0 differences in rc, stderr, `in-reply-to` or normalised board tree. The same harness shows differences on gated boards, so it can detect a change.
- **Mutations** (scratch copies, own run): the both-files copy reverted fails `discovery` ("newest ask is ... and the record has no answer to it"). `shape_ready` forced to succeed fails `lint_waiting`. The prefilter reverted to a line-1 `?` fails `lint_waiting`. The three finding-1 guards are covered only together (note 1).
- **Gates in the worktree** (own run at `35db2b69`): `smoke.sh --only static,lint_ask,lint_waiting,arm_pass,watch,discovery,plan,post_comment,board_writes,headers,usage_guard` ends `smoke: 186 passed`. `lint_waiting` passed 10 of 10 runs (27 each), `arm_pass` 10 of 10 (35 each), `discovery` 10 of 10 (45 each). `check-sizes: 59 rows, 0 wrong`. `check-refs: 272 references, 0 missing`. Worktree status was the same before and after.
- **Project conduct**: the round-2 diff uses bash 3.2 and BSD constructs only, adds no guide version string under `skills/`, and contains no absolute path, user name, host or email. The new smoke cases have no `producer | grep -q`. The blast radius is the 7 files of round 1. No churn.
- **Population**: every zero above carries its count of bodies, cards, scenarios or runs.
