---
schema: 1
kind: comment
created:  {at: 2026-12-04T08:23:15Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T08:23:15Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The fixture-only commit `42c9b05a` is right under both cards' spec, and both changed cases still catch the bugs they were written for: no blocking findings, 1 note.

- **Stance**: adversarial (as in round 1), scoped to the delta
- **Round**: lead-ruled re-check of one commit, after the rebase onto main
- **Cards**: [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) and [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397); my round-1 verdict is [here](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63/6c32994b-fb77-4bbb-aa7b-00a6388130df)
- **Branch**: `card/ask-gates` at `42c9b05a` (the delta only: `tests/smoke.sh`, 3 lines, in `fixture_sentinel` and `sec_lint_symlinks`)

**Blocking**: none.

**Notes**

1. `tests/smoke.sh` in `sec_lint_symlinks` @ `42c9b05a`, the `UW="$T/UnrAsk.lanework"` case ("a board path starting with - is a path"): it adds a key-less `@anyone Which route?` comment to a copy of the unstamped discovery fixture. After the rebase that comment is no longer a question. The case still proves its point (a plain name and a name starting with `-` give the same exit code and the same number of lines), but only because the sentinel card copied in from `UB` supplies the finding. The added comment no longer does anything. Fix: key it the way `42c9b05a` keys the sentinel, or drop it. The case passes either way, so this is not blocking.

**Checked**

- **(1) Fix the fixtures, not the code**: correct. 88adebf6 decides that a board with no guide stamp reads as current, and that readers count a comment as a question by its key alone. f10fb7cd's gates build on that reading. The discovery fixture behind both changed cases has no guide, so a key-less `@anyone` comment on it is, by the spec, no question. A code change that made it one again would undo 88adebf6. The commit message says exactly this.
- **(2) Do the two cases still prove what they were written to prove?** Yes. Measured on mutants, each in a `git archive` copy of `42c9b05a` in my own mktemp dir, `--only lint_symlinks`:
  - Base: "smoke: 12 passed (sections: lint_symlinks)".
  - Mutant 1: `lint-waiting-clears.sh` never sets `haskey`, so a keyed ask is no question. Fails at the sentinel: "lint-waiting-clears.sh on …/Unread.lanework: want exactly the sentinel card's finding (NO-QUOTE …)". The sentinel still proves the lint read the cards.
  - Mutant 2: `irt` is no longer escaped by `show_name` while `id` still is, so ids holding a backslash stop matching. Fails at the backslash case: "want QUOTED with the id printed escaped", stdout `NO-QUOTE … 000000000009\\x`. The case still proves that ids match as written.
  - The keyed sentinel ask is a well-formed key: `ask-key.py check` exits 0, and `lint-ask.sh` only warns that there is no Recap. So the lints see a real question, not a malformed one.
  - `lint-stamps` and `lint-leases` read the sentinel's `modified.at` and its START, which the commit does not touch.
- **(3) Other fixtures leaning on a key-less ask on a board with no guide stamp**: I grepped every handle-led body in `tests/smoke.sh`, 56 lines across 11 sections, and traced each to its board:
  - Boards stamped below or at the gate, which is the intended old-form or at-gate path: the `post-ask` boards in `board_writes` (`Helpers`, v118), `lease` (`Lease`, v118) and the signatures section (v118); the `braces` discovery board (v118); `discovery`'s `hf_settle` boards (129 / 130); `headers` (v129); the `lint_waiting` Clears and byte-order-mark boards (128); `arm_pass` Unmarked (128, and its guide loop); and the `lint_ask` `--board`, below-gate and byte-order-mark boards (120 / 128 / 130).
  - Unstamped, but where being an ask does not matter: the `@kim` comments on `arm_pass` Unstaked and in `lint_leases`. Both cards carry `waiting`, and `arm-pass.sh` `unstaked` and `lint-leases.sh` both key off `has_waiting`, not off whether the comment is a question (`arm-pass.sh` header, `unstaked`: "no lease row at all and no `waiting`"). Also unstamped: the human comment in `lint_waiting` ("not an ask, a human wrote it"), and the `post_comment` look-alike and old-form bodies, which run on boards that are stamped or explicitly at the gate.
  - The only unstamped case left that passes on something other than what it added is Note 1. Its verdict is still earned, from the sentinel.
- **Population**: 56 handle-led lines over 11 sections, each read rather than counted. I stopped a `--only lease` run partway once reading had answered its question (its board is stamped v118 at its first line), so that run gives no result. Mutant evidence covers 2 mutants on 1 section, with the base run passing 12 of 12.
