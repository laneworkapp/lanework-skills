---
schema: 1
kind: comment
created:  {at: 2026-11-30T01:49:09Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-30T01:49:09Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**REJECT at `b7e6e897`: one blocking regression. The new `tr -d '\r'` in the word count cuts its input at the first invalid byte under a UTF-8 locale, so an ask over 80 words now passes.** Verdict per the template: REQUEST-CHANGES, 1 blocking, 3 should fix, 5 notes.

- **Stance**: adversarial, set by the lead's brief ("try to break it")
- **Round**: 1
- **Card**: [The ask lint still passes some asks that draw no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc89f5ee-67fa-4cea-8e3a-64a35ad88a3c)
- **Branch**: `ask-reading` at `b7e6e897` (read off the branch), merge-base `7aa0109f`

**Blocking**

1. `skills/work/scripts/lint-ask.sh:107 @ b7e6e897` "`printf '%s\n' "$body" | tr -d '\r' | grep -v -x -F`": this change goes beyond the card. Under `en_US.UTF-8`, BSD `tr` prints `Illegal byte sequence` and stops writing at the first invalid byte, so `wc -w` counts only the words before that byte. Repro (measured): body `@anyone Should it go in? <0xFF> ` followed by 80 copies of `word`, on one line. `main` prints "86 words; an ask stays under 80" and exits 1. The branch prints nothing for the word count and exits 0. The smoke prelude already guards invalid bytes under a UTF-8 locale (`ob-bad-byte`), so this is a guarantee the project keeps. Fix: `LC_ALL=C tr -d '\r'`. On a scratch copy this gives 86 words and exit 1 again. Add a smoke case: an ask over 80 words holding an invalid byte.

**Should fix**

1. `skills/work/references/writing.md:49 @ b7e6e897` "two or more need a `?` or a handle on line 1": this is not exact. Every ask already has its handle on line 1, so a reader takes the condition as always met. `Pick one for the drag fix, @anyone` has the handle on line 1 and draws no buttons (the card's row 2, and smoke `rd-none`). Say "a `?` on line 1, line 1 starting with the handle, or a line reading exactly `Options:` above them". The rule is otherwise stated once: the lint header documents behaviour and does not restate the rule.
2. `lint-ask.sh:77 @ b7e6e897` "`rest.startswith(("* ", "+ ")) or re.match(r"[0-9]+[.)] ", rest)`": a tab after the marker gets past the check. CommonMark draws `*\tYes: …`, `-\tYes: …` and `1.\tYes: …` as list items, the app draws no buttons for them, and the lint passes. Repro (measured): `@anyone Should the fix go in now?`, a blank line, `*<TAB>Yes: Build it now`, `*<TAB>No: Leave it out`, a blank line, `If no answer: blocked.`. App: no shape. Lint: exit 0. The `-\t` part is older than this branch. `*\t` and `1.\t` are this card's item 1 class with a tab in place of the space, and nothing on the card flags them. Fix: `[ \t]` after the marker, and treat `-\t` the same way.
3. Smoke misses these mutants (they survive `--only lint_ask`): `Options: pick` read as `Options:` (looser); markers checked only before the first good option (looser); `2)`/`10)` replaced by `1)` only (looser); CRLF looked for only on the last line (looser); the first line taken as `lines[0]` and not the first non-blank line; `?` tested only at the end of line 1; `@_`/`@-` leading handles left out; digits after `@` left out; `Options: ` with a trailing space not trimmed; the `\r` strip in the word count removed. Add one case each for the four looser mutants and for the word count.

**Notes**

1. `lint-ask.sh:88 @ b7e6e897` "`unicodedata.category(label[1]) == "Cf"`": some second characters join the first letter's grapheme in Swift and still pass the lint. U+FF9E and U+FF9F (Lm, Other_Grapheme_Extend) and U+0E33 / U+0EB3 (Lo, SpacingMark) do this. Repro (measured): `- Y<U+FF9E>es: Build it now` plus the Recap line, under `@anyone Should the fix go in now?`. App: no shape (1 option). Lint: exit 0. Adding these four code points to the test would close it.
2. The other direction, stricter, covered by the card's item 3 wording ("a format character"): Cf characters that break the grapheme (U+00AD, U+FEFF, U+2060, U+061C, U+200B, U+200E) fail the lint, while the app draws that option. Measured: `- Y<U+00AD>es: …` app 3 options, lint exit 1. This is fine if the card meant it. The card's premise that every format character drops the option is wrong for these six.
3. The handle test does not match `MentionGrammar` for Other_Alphabetic symbols. `@ⓐ pick one for the fix, @anyone` with two options plus the Recap: the app sees a leading handle (Swift `isLetter`) and draws 3 buttons, while the lint says "options draw no buttons" (Python `isalnum` is false for U+24D0). The fixer's "Python isalnum is Unicode like the app" is therefore not exact. Stricter, and neither the card's items nor its Accepted section cover it. Nobody writes such a handle. The handles agree for a code span, an email, punctuation after the handle, uppercase, `é`, `ǅ`, `ⅰ`, `²`, `٣`, a combining mark or emoji after `@`, `_@anyone_` and `*@anyone*`.
4. A line-1 `?` followed by a combining mark (`… @anyone ?<U+0301>`) passes the lint, but the app finds no `?` there (Swift's `contains("?")` compares Characters) and draws no buttons. Measured: app no shape, lint exit 0. Exotic.
5. `skills/work/templates/ask.md:6 @ b7e6e897` "`@anyone <the ask in one sentence…`": the edit was needed, because the old first line starts with `[`, fails the new reading, and the smoke case lints the fenced block. The line above the block still says "`@<handle>` = `@anyone` by default", but no `@<handle>` is left in the block to refer to. Reword it as "the block's `@anyone` is the default; a person's handle instead only for…". The several-people form (`@a @b <the ask>`) is still stated there, and with a leading handle it still reads as an ask, so a reader loses nothing else. Smaller wording point: a body ending in a lone `\r`, or written with old Mac CR line ends, gets "CRLF line ends". It fails correctly, but the message names the wrong ending. A `\r` in the middle of a line passes, and the app keeps it in that answer (measured: 3 options).

**Checked**

- **Correctness vs done-when**: OWN RUN. I compiled the app's `AskShape.read(_:)`, its helpers and `MentionGrammar` from `main` with `swiftc` into a scratch tool, the `Comment` index section cut off and `HumanHandle.reservedAnyone` inlined. I compared it with both lints on 4,000 generated bodies. They vary the leading handle in 32 ways, blank leading lines in 6, the `Options:` line in 11, markers in 15, the hidden second character in 18, and line ends in 4. They include a seeded random mix.
  - Each card row, `main` against the branch: `* ` and `1. ` options (app 2 options, lint 0 to 1); mid-line handle with no `?` (app none, 0 to 1); the same with `Options:` (app 3, 0 to 0); ZWJ (app 2, 0 to 1); CRLF (Recap message to the one CRLF line).
  - The whole run: 852 bodies go from pass to fail, 0 from fail to pass. Bodies with option-looking bullets that the app draws no shape for (or drops an option from) and that the lint passes: 883 on `main`, 181 on the branch. 177 more are records the lint never reads as asks (the handle only in a code span, or `_@anyone_`), by design. The 181 fall into the classes in Should fix 2 and Notes 1 and 4, plus NBSP or U+3000 before `- `, which Markdown draws as text, not a list.
- **False positives**: 1,370 unique comment blobs, every `index.md` under `comments/` at any `Boards/` path in all refs. `main` passes 1,332 and fails 38. The branch passes the same 1,332 and fails the same 38: 0 newly failing. The app draws buttons for 142 of the 1,370. Both fenced asks in `templates/ask.md` pass (smoke `tpl1`, `tpl2`).
- **Earlier guarantees** (measured): a `python3` stub exiting 0 and one exiting 1 each give "the option check could not run" and exit 1. Invalid bytes do not crash the option check, but see Blocking 1. No argument and an unreadable file each give exit 2 with a stderr message. A record mentioning nobody, holding `* `, `1. ` and a CR, exits 0 with no output. CRLF, a CRLF body with bad options and no Recap, and alternating line ends each give exactly one line naming CRLF and no Recap line. The `\r` strip in the word count is right in intent: the CRLF Recap line was being counted. Its locale is the bug.
- **Project conduct**: `bash -n` clean. `check-sizes` 59 rows, 0 wrong. `check-refs` 270 references, 0 missing. No `__pycache__`. No guide version string added under `skills/`. No absolute path, email or host name in the diff. The header comment matches the code. The text is telegraphic.
- **Both paths**: every caller goes through the lint. `post-comment.sh` lints every comment, `post-ask.sh` lints through it, and `file-question.sh` only warns. Smoke from the worktree, `--only discovery,plan,braces,lint_ask,lint_waiting,post_comment,watch,arm_pass,start_card,label_kinds,filing_defaults,board_writes,commit_board,headers,cite_as,lease,signature`: "smoke: 351 passed", exit 0.
- **Fail-before**: OWN RUN agrees with FIXER RUN on every card row, as above.
- **Test adequacy**: the new cases sit in `sec_lint_ask` beside their neighbours, and each differs from a clean ask in one thing. Mutation: 23 of my own mutants across the four checks and the word count, 12 caught and 11 surviving (Should fix 3). One survivor is stricter only (`\r` anywhere) and one changes nothing that matters (`bullets >= 2`).
- **Blast radius**: `lint-ask.sh`, `writing.md`, `templates/ask.md`, `smoke.sh` and the README Sizes rows. The template edit and the word count change are beyond the card, and both are named in the fixer record.
- **Population**: every figure above has its denominator.

**Hypotheses**, written after reading the diff and the app source. The [fixer record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc89f5ee-67fa-4cea-8e3a-64a35ad88a3c) came with the brief and was read first. 5 of 5 held, and the blocking one came from the guarantee run.

1. Grapheme-extending characters that are not marks still get past item 3: held (Note 1).
2. Python `isalnum` and Swift `isLetter` disagree for some handle characters: held, only for Other_Alphabetic symbols (Note 3).
3. Format characters that break the grapheme make the lint stricter than the app: held (Note 2).
4. Swift compares Characters, so `?` with a combining mark differs: held (Note 4).
5. A tab after a marker gets past item 1: held (Should fix 2).

Not checked: the full smoke (not run, as briefed). The app's handle-addressed reading (`read(_:addressedTo:)`), because buttons draw on `read(_:)` alone. Label length in graphemes (accepted on the card). Locales other than `en_US.UTF-8`.
