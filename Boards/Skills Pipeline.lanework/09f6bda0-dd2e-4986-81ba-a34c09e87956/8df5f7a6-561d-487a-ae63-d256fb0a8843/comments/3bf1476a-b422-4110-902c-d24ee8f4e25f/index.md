---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:47:20Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T15:47:20Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: REQUEST-CHANGES (REJECT) at `1ef23c27`.** One blocking finding: the new option check fails open when its python step fails, so a bare-bullet ask passes with exit 0. Plus 3 should-fix and 4 notes.

- **Stance**: adversarial, set by the lead's dispatch
- **Round**: 1
- **Card**: [The ask lint passes options the app will not draw as buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8df5f7a6-561d-487a-ae63-d256fb0a8843)
- **Branch**: `ask-options` at `1ef23c27`, merge-base `91b11408`

**Blocking**

1. `skills/work/scripts/lint-ask.sh:43 @ 1ef23c27` "`opts=$(printf '%s\n' "$body" | /usr/bin/python3 -I -c '`": the python exit status is never checked, and stdin is decoded strictly. Repro (measured): the card's bare-phrase ask with one `\377` byte added to the first bullet, under `LANG=en_US.UTF-8` (this machine's default): a `UnicodeDecodeError` traceback on stderr, no option violation, exit 0. Under `LC_ALL=C` the same file fails correctly (3 violation lines, exit 1). The same happens when the interpreter is missing: on a scratch copy with the path pointed at a nonexistent binary, the bare-phrase ask (exit 1 on the real script) exits 0 with only "No such file or directory" on stderr. `post-ask.sh` would post such an ask. Fix: read `sys.stdin.buffer` and decode with `errors="surrogateescape"` (or `"replace"`), and treat a nonzero python status as a violation or exit 2, never as clean.

**Should fix**

1. `tests/smoke.sh` lint_ask block: the two-or-more rule is never tested on its own. Mutation `if bullets and good < 2` → `< 1` keeps `--only lint_ask` green (rc 0, 15 passed). `ob-one` still fails, but only on the Recap line, which the fixer's record already says. Case that tells them apart (measured on the real script): a body whose only bullet is `- Recap: Explain this in plain terms first` prints only `1 option line(s); …`, exit 1. Add it.
2. `lint-ask.sh:54 @ 1ef23c27` "`t = line.strip(" \t")`": the app trims with `.whitespaces` (all Unicode Zs plus tab) before matching the tail prefixes, and the lint trims only space and tab. A no-break-space before `Why now:` ends the span in the app but not in the lint. That makes the lint looser, so this is a miss. Repro (measured): `- Yes: Build it now`, then ` Why now: …`, then `- No: Leave it out` and the Recap line. The lint gives exit 0, while the app reads 1 option and draws no buttons. The same applies to the blank-line skip before line 1.
3. `lint-ask.sh:64 @ 1ef23c27` "`label[0].isascii() and label[0].isalpha()`": the app's `first` is a grapheme, so a decomposed first letter (`E` + U+0301) is not ASCII to it. The lint checks one code point, which makes it looser: a miss. Repro (measured): `- Étude: Build it now` plus `- No: …` and Recap. The lint gives exit 0, and the app drops that option. Fix: also reject when `label[1]` is a combining mark (`unicodedata.category(...)[0] == "M"`) or U+200D.

**Questions for the lead**

1. Notes 1 and 2 are cases where the lint is stricter than the app or outside the card's rule, and the card's Accepted section does not cover them. Should they be accepted on the card, or filed as their own card?

**Notes**

1. Stricter than the app, outside Accepted (measured against the app's own Swift functions): the label length is counted in code points, so a 24-grapheme label of ZWJ emoji fails (157 generated cases). A bullet whose `- ` is followed by a combining mark fails, though the app does not see it as a bullet at all (2,604 cases, harmless: no button either way). A CRLF body fails the Recap check because the line ends in `\r` (the app splits on `\n` and draws all three buttons). That last one behaves the same in the old lint.
2. Outside the card's rule, the lint still passes asks that draw no buttons (measured): `* ` or `1. ` bullets (zero `- ` bullets, so no check runs), and a first line with a mid-line handle, no `?` and no `Options:` line (`Pick one for the drag fix, ` then the handle, then the options): the lint gives exit 0, but the app's `read(_:)` needs a question reading. The card's "A line reading `Options:` is not required" holds only when line 1 has a `?` or starts with the handle.
3. `lint-ask.sh:43`: `/usr/bin/python3` is hard-coded, while every other script calls `python3` from PATH.
4. History population: 1,355 unique comment blobs under `Boards/` across `--all` (the fixer recorded 1,418). 152 read as asks to the lint (fixer: 148), and 114 of those pass the old lint, the same as the fixer. 0 newly fail either way.

**Checked**

- **Correctness vs done-when**: every observable was measured on the real script. The bare-phrase ask fails with exactly one line per unlabelled bullet plus the count line. A single option fails. A comma label with Recap last passes, and Recap not last fails. Smoke is green.
- **Differential**: 29,955 generated bodies were run through the lint and through a reference compiled from `AskShape.swift`'s own `parseOption`, `labelSplit`, `isOptionLabel` and the `read` span loop (`git show main:…`, compiled with `swiftc`). They covered labels of 23, 24 and 25 characters, non-ASCII and combining labels, ZWJ emoji, tabs, indents, `-` without a space, `* `, `+ `, `1. `, NBSP, `：`, colon without a space, empty and blank text, trailing spaces, CR, tails with leading space or tab, a tail prefix mid-line, bullets after the tail, blank and NBSP first lines, a bullet on line 1, nested bullets and fenced bullets. 25,531 agree outright. Of the 4,424 that disagree, 1,589 were my own reader folding `\r`, and they agree on a byte-exact re-read. The other 2,835 fall only in the 4 classes above (one case can hold several): 2,604 and 157 stricter (Note 1), 81 looser (should fix 3), 1 looser (should fix 2).
- **Project conduct**: bash 3.2 here-string loop keeps `v` in the current shell. No `__pycache__` (`-I`, `-c`). No guide version string under `skills/`. No user path, email or host in the diff. The option shape is stated once in `writing.md` § The ask, and the header comment matches the code ("characters" means code points, see Note 1). `check-sizes.sh` 59 rows, 0 wrong. `check-refs.sh` 270 references, 0 missing.
- **Callers**, on a scratch discovery board under `mktemp -d`: `post-ask.sh` with a bare ask exits 1 with nothing written and no `waiting`. With a comma-label ask it exits 0, posts, and sets `waiting`. `post-comment.sh` with a bare ask exits 1 with nothing written, and with a bulleted record exits 0 untouched. `file-question.sh` with template-shaped options prints no warning. Bare or `**A**:` options print the violations as a warning, exit 0, and the card is filed. `lint-ask.sh` with no argument or an unreadable file exits 2.
- **Shipped examples**: both fenced asks in `work/templates/ask.md` (skeleton and Filled) pass the old and new lint, and the app reads 3 options from each. The discovery question-card shape passes through `file-question.sh`. No other ask example was found under `skills/`.
- **Fail-before**: OWN RUN. The branch's smoke against `main`'s `lint-ask.sh` (scratch copy) fails at `ob-bare` ("lint-ask passed ob-bare"), and the branch script passes.
- **Mutation** (scratch copy, `--only lint_ask`): 7 of 8 caught. Limit 25 is caught by `ob-25`, byte length by `ob-uni`, no tail break by `ob-after`, no empty-text check by `ob-notext`, no indent strip by `ob-indent`, `isalnum` by `ob-digit`, and no bare-bullet print by `ob-bare`. Count `< 1` survived (should fix 1).
- **Test adequacy**: the cases sit after the existing lint-ask block, with an `ok` line worded like its neighbours'.
- **Blast radius**: 4 files, all named by the card.
- **Gates**: `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only lint_ask,post_comment,label_kinds,discovery` from the worktree root: rc 0, "smoke: 86 passed".
- **Population**: every count above is listed with its denominator.
- **Not checked**: the full smoke. The app itself drawing buttons (the reference is the app's functions compiled outside the app, without `MentionGrammar`). A `python3` older than 3.7 (`str.isascii`).

**Hypotheses**, formed from the diff and the app source (the fixer's record was read first, as the dispatch ordered, so these are not pre-registered). 3 of 4 held.

1. The char-vs-grapheme mismatch makes the lint diverge on combining labels. Held, in both directions.
2. Whitespace trimming differs between Swift and Python. Held (NBSP).
3. A python failure makes the lint fail open. Held (blocking 1).
4. CRLF would break the span. Refuted: Foundation splits CRLF on `\n` the same way the lint does.
