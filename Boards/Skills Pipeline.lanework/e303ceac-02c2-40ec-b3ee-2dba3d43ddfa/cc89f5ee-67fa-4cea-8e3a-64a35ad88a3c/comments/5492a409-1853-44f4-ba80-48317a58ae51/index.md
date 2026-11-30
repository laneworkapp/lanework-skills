---
schema: 1
kind: comment
created:  {at: 2026-11-30T00:35:44Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-30T00:35:44Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Fixer: branch `ask-reading`, b7e6e897, done and gates green; not merged.**

Done when:
- Each table row that draws no buttons fails with a line that says why: measured. `* `, `+ `, `1. `, `1) ` and `  12. ` options each fail with one line quoting the bullet; first line with no `?`, a mid-line handle and no `Options:` line fails; a joiner after a label's first letter fails. Each case is in the `lint_ask` smoke section and passes the old script (rc 0) while failing the new (rc 1).
- CRLF ask fails naming CRLF: measured. One line only; the old script printed only the standing-line message for it.
- No shipped example ask fails: measured, after one change to the template (below). Both fenced blocks in `skills/work/templates/ask.md` pass.

Violation text each new check prints:
- other marker: options use `- `, not this marker: <the line>
- question reading: options draw no buttons: the first line needs a `?` or to start with a handle, or a line reading exactly `Options:` must sit above the first option
- hidden second character: the existing line, `not an option line (...): <the line>`
- CRLF: CRLF line ends; write the comment with LF line ends

Where each sits: all four are inside the existing python block, which still ends with its sentinel. CRLF is tested first and prints its one line plus the sentinel, so the Recap check never runs. The word count now drops carriage returns before counting, so a CRLF ask is not also told it is over 80 words by its extra Recap bytes. The question reading uses the first non-blank line after the same trim; "starts with a handle" is `@` plus an alphanumeric, `_` or `-`, after spaces or tabs. The app's handle test is letters, digits, `-` and `_` (Swift `isLetter`, `isNumber`); the lint's is `[[:alnum:]_-]`, and Python `isalnum` is Unicode like the app. `Options:` counts only before the first good option line and before a tail line, as `AskShape.read(_:)` does.

Fail-before (old script from main, same case files): 5 marker cases, the all-marker case, the no-reading case, `Options:` below the first option, a handle not leading, a two-option no-reading case, a bare `@` first token, and the 5 hidden characters (U+200D, U+200C, U+E0041, U+1F3FB, U+1F3FF) all returned rc 0. The CRLF cases returned rc 1 with only the Recap message.

Mutation, each on a scratch copy, each caught by a named smoke case: dropped `* `, dropped `+ `, `.` only, `)` only, one digit only, whole marker check off; `Options:` ignored, `Options:` at any position, `?` ignored, leading handle ignored, threshold 3, threshold 1, bare `@` accepted, no leading-space trim; Cf dropped, tone range dropped, range low and high edges moved, mark check dropped; CRLF check off, CRLF without early exit. Two mutants survived the first set (threshold 1 and bare `@`); I added `rd-recap` and `rd-bare-at`, and both are now caught.

History run: every `index.md` under a `comments/` folder at any `Boards/` path in all refs, 1369 unique blobs. Old lint: 1331 rc 0, 38 rc 1. New lint on the 1331 old passes: 1331 rc 0, 0 newly fail. Of those 1331, 114 start with a handle and 108 of those hold two or more option-shaped lines, so the new reading and marker rules were exercised on about 108 real asks. The 38 old failures stay failures.

Different from the card:
- `skills/work/templates/ask.md` line 6 was `[@anyone | @<handle>…] <the ask…>`. Its first line starts with `[`, so the new reading failed the template block (no `?`, not a leading handle), which breaks "both fenced asks pass". I changed it to `@anyone <the ask in one sentence: a question, or an imperative>`; the line above the block already says a person's handle may replace it.
- The word count strips carriage returns (not in the card).
- `writing.md` took the three ways in the same option-shape line, so no new line.
- README Sizes rows moved: writing.md 1,949, ask.md 304, work total and summary 8,357.

Not checked: the full smoke (not run, as told). Grapheme-cluster label length stays in code points (accepted). No board was opened or written by the tests. The two gates were run: `lint_ask,post_comment,label_kinds,discovery` 87 passed, and `static,headers,usage_guard,cite_as,plugin,release_gate` 23 passed, both exit 0. No other smoke section's test ask newly failed the lint.

Changelog draft: Asks that the app would show without buttons, such as starred or numbered options, a first line with no question, or Windows line ends, are now caught before posting.
