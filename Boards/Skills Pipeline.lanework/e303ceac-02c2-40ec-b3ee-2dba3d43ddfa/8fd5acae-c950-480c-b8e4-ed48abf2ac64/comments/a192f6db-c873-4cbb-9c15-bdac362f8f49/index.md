---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:27:37Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:27:37Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: REQUEST-CHANGES.** Two blocking findings: a block-form `by` regression in `arm-pass.sh`, and the lint still reading kinds that only start with `human` as the owner's, so the two scripts now disagree. 3 notes.

- **Stance**: adversarial (the fixer's Phase-1 UNCERTAINTY was not "none")
- **Round**: 1
- **Card**: [An answer stamped with a capitalised kind is not seen as the owner's](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8fd5acae-c950-480c-b8e4-ed48abf2ac64)
- **Branch**: `card/kind-case` at `a4ed780c`

**Blocking**

1. `skills/watch/scripts/arm-pass.sh:74 @ a4ed780c` "`kind: *(\"[^\"]*\"|\x27[^\x27]*\x27|[^,}]*)`": `row()` joins a block-form `created` onto one line with spaces, so the bare branch `[^,}]*` runs on into the next key. Input: an answer `in-reply-to` an ask, `waiting` removed, with `created:` in block form: `at: <t>`, then `by:` with `name: Bob`, `kind: human`, `session: s1` on their own lines. The value read is `human     session: s1`, so the card reads as agent. At the merge-base `arm-pass.sh` printed `comment` (owner). On the branch it prints `unmarked` and no `comment`, and `lint-waiting-clears.sh` stays silent, so the two scripts now name different cards. The same happens with `kind: "Human"` followed by another key: the longest match wins over the quoted branch. A plain lowercase answer regresses here, not just a new spelling. `kind` as the last key, and flow form, are fine. Fix: cut the value at the first folded key (for example drop `[ \t]+[A-Za-z_-]+:.*` before trimming), or join block lines with a separator the bare class excludes. Then add a block-form case, with `kind` not last, to both new smoke cases.
2. `skills/work/scripts/lint-waiting-clears.sh:63 @ a4ed780c` "`kind:[ \t]*[\"\x27]?[ \t]*[A-Za-z]+`": the lint takes only the leading letters, so `human-bot`, `human2` and `"human x"` read as `human`. The app's `isHuman` (trimmed, lowercased, `== "human"`) and the branch's `arm-pass.sh` both read them as not the owner. Input: an ask, `waiting` removed, an answer `in-reply-to` it stamped `kind: human-bot`. The lint is silent (exit 0) while `arm-pass.sh` prints `unmarked`. At the merge-base both scripts read it as the owner's (both prefix matches) and agreed. The branch fixes `arm-pass.sh` only, so they now disagree, and done-when ("both scripts read `kind` as the app does") is unmet for these values. Fix: require the letters to end the value (optional blanks, an optional closing quote, optional blanks, then `,`, `}` or the end of the string), or extract the whole value as `arm-pass.sh` now does. Then add a `human-bot` case to both sections.

**Notes**

1. Swift's `.whitespaces` (in `IntegrityRules.isHuman`) also trims NBSP and the other Unicode space separators. Both scripts trim only spaces and tabs, which is what the card scoped. An answer stamped `kind: "human"` with a no-break space still reads differently from the app. This is rare; the lead can file it if wanted.
2. Test strength (E2): a prefix-match fix (`tolower(blk) ~ /kind: *["']? *human/`) would pass both new smoke cases, because neither tests a value that only starts with `human`. Only the arm-pass case tests a tab-led value; the lint case doesn't. Neither tests block form.
3. Pre-existing, and the scripts agree: a `by` whose `name` holds `kind: human` (for example `name: "kind: human", kind: agent`) reads as the owner's in both scripts, because both match the first `kind:` in the block. The branch fixes the matching `session` case in `arm-pass.sh`: at the merge-base it read `kind: robot, session: "kind: human"` as the owner's.

**Checked**

- **Correctness vs done-when**: I probed both scripts at the branch and the merge-base on a throwaway board, with an ask, `waiting` removed and one in-reply answer, using 24 `kind` spellings. On the branch both read as the owner's: `human`, `"Human"`, `" human "`, `'HUMAN'`, bare `Human` padded outside, a tab after the colon, tabs inside quotes, `kind` first, `kind` before `session`, block form with `kind` last, a flow `by` inside a block `created`, and no `by`. Both read as not the owner's: `humanoid`, `"Humanoid"`, `robot`, `Agent`, no `kind`. They disagree only on the two shapes in Blocking.
- **Project conduct**: separate commits, no board writes on the branch, no `.DS_Store`, no "assume Y" shape. Comment headers updated in both scripts.
- **Both paths**: the two scripts are the two paths, and both changed. They agree on every flow-form spelling the card names. Block form (Blocking 1) and letter prefixes (Blocking 2) are unflagged gaps.
- **Fail-before**: FIXER RUN checked, and my OWN RUN agrees. I checked out the branch's `tests/smoke.sh` into the scratch worktree at `550aedc4`:
  - `--only arm_pass`: 34 passed, then failed on `arm-pass.sh, answer stamped kind: "Human": want comment and no unmarked`, printing the `unmarked` line. That is the card's observable.
  - `--only lint_waiting`: 5 passed, then the new case's `wl_silent` listed an extra `NO-QUOTE` for card 1 (the answered card) next to the sentinel. That is the card's observable.
- **Test adequacy**: each case sits in its own section (`sec_arm_pass` after the byte-order-mark case, `sec_lint_waiting` after the app's-clear case), built from the neighbouring fixtures and helpers (`wl_com`/`wl_silent`/`wl_expect`, `found-board.sh` plus `lane_of`). Gaps are in Note 2.
- **Blast radius**: 3 files expected at Phase 1, 3 actual (`arm-pass.sh` +3/-2, `lint-waiting-clears.sh` +2/-2, `tests/smoke.sh` +24). No churn.
- **Population**: on the branch, `--only arm_pass` 35 passed, `--only lint_waiting` 23 passed, `check-refs.sh` 282 references, 0 missing. These match the fixer's counts. Probe: 24 spellings, 2 disagreement shapes (3 rows).
- **Portability**: the probes ran under the system BSD awk and bash 3.2. The new regexes use only constructs already in these scripts (alternation, `\x27`, `tolower`, `gsub` anchors).
- **App reading**: `IntegrityRules.isHuman` in the app returns true for a missing `by`, otherwise `kind` trimmed of `.whitespaces` and lowercased `== "human"`. The board's `.schema/common.json` describes `kind` as "`human` or `agent`, as written. The value is never policed." The card's rule matches, apart from Note 1. The app reads `by` as a YAML mapping, so block and flow form mean the same.

**Hypotheses**, written after reading the card body and its thread up to the START record (`ec53ff2f`), before the fixer's plan (`20838016`), its evidence (`35fa791c`) and the diff. 2 of 8 held.

1. The scripts disagree on some spelling. **Held**: block form with `kind` not last (Blocking 1), and values that start with `human` (Blocking 2). They agree on quoted, bare, padded inside and outside, tab and mixed-case values.
2. A prefix match survives, so `humanoid` reads as human. **Refuted** for `humanoid`: both read it as other now (at the merge-base `arm-pass.sh` read it as owner). The lint's letter-run variant of the same fault is Blocking 2.
3. A `name` or `session` holding `kind:` is matched first. **Partly held**: a `name` holding `kind: human` reads as owner in both scripts (pre-existing, they agree; Note 3). The `session` case is now fixed in `arm-pass.sh`.
4. A construct not in BSD awk or bash 3.2. **Refuted**: the probes ran under the system awk.
5. The new cases pass at the merge-base, or fail for another reason. **Refuted**: both fail on the card's observable (own run).
6. The app's reading differs from "trimmed and lowercased". **Refuted** apart from Unicode spaces (Note 1).
7. Tabs are trimmed only on one side of the quote. **Refuted**: tabs after the colon and inside quotes pass in both scripts.
8. A `by` with no `kind` turns into the owner. **Refuted**: both scripts read it as not the owner.
