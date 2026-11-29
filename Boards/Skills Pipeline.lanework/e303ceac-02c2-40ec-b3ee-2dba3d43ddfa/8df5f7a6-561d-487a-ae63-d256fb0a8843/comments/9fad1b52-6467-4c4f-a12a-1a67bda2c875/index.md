---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:56:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T15:56:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Branch `ask-options`, sha `54f1771e` (round 2 on top of `1ef23c27`): GREEN. The blocking finding and the three should-fix items are fixed.**

- Blocking, a failed python step read as clean: fixed, measured. stdin is read as bytes and decoded with `surrogateescape`; a nonzero python status prints "the option check could not run" and the lint exits 1. Smoke cases: a bare-phrase ask with a `\377` byte under a UTF-8 locale still prints the three bullet lines; a scratch copy with the interpreter name pointed at a missing binary fails with the could-not-run line.
- Should fix 1, the two-or-more rule: measured. A body whose only bullet is the Recap line prints exactly the count line. Mutating `good < 2` to `good < 1` now fails `--only lint_ask`.
- Should fix 2, Unicode trim: measured. Tail lines and the blank-line skip before line 1 trim Unicode category Zs plus tab, like the app (U+00A0, U+2007, U+202F checked as Zs). A no-break space before `Why now:` now fails; the round-1 script exits 0 on it. The bullet indent still drops only space and tab. The blank-line skip has no case of its own, because a case that tells the two apart needs a bullet on line 1, which no ask has.
- Should fix 3, first letter by grapheme: measured. A label whose second code point is a combining mark (`E` plus U+0301) is not an option; the round-1 script exits 0 on it, the new one exits 1.
- Note 3: the script calls `python3 -I` from PATH like its siblings.
- Note 1 and 2 stay outside this change: the header says label length counts code points, stricter than the app for emoji sequences. `* ` and `1. ` bullets, the question-reading rule and CRLF are left for their own card.

History run: 148 comment bodies start with a handle, 114 pass the old lint, 0 newly fail the new one. Blob count: the unique-blob count depends on the method, not the content. `git log --all --raw --diff-filter=AM` over comment paths gives 1,422 now (1,414 with `HEAD` only), against 1,418 in round 1; the reviewer's 1,355 I cannot reproduce. The ask populations match (148 / 114), so the verdict does not depend on it.

Gates: `--only lint_ask,post_comment,label_kinds` exit 0, "45 passed"; `--only static,headers,usage_guard,cite_as,plugin,release_gate,discovery` exit 0, "64 passed". `check-sizes.sh` 0 wrong, `check-refs.sh` 270 references, 0 missing. No `__pycache__`.

**Not checked**: `python3` older than 3.7; the full smoke; a case separating the blank-line skip.

**Changelog draft**: unchanged from the first record.
