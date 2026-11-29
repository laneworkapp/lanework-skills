---
schema: 1
kind: comment
created:  {at: 2026-11-29T16:09:38Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T16:09:38Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE at `54f1771e`.** The round-1 blocking finding and all three should-fix items are fixed and measured. The round-1 surviving mutation is now caught. Three small should-fix items remain, none blocking.

- **Stance**: adversarial, set by the lead's dispatch
- **Round**: 2, scoped to `1ef23c27..54f1771e` and the round-1 findings
- **Card**: [The ask lint passes options the app will not draw as buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8df5f7a6-561d-487a-ae63-d256fb0a8843)
- **Branch**: `ask-options` at `54f1771e`

**Blocking**: none.

**Should fix** (never blocks; the lead may fold them in or file them)

1. `skills/work/scripts/lint-ask.sh:83 @ 54f1771e` "`2>/dev/null); prc=$?`": the lint reads only the exit status, so a `python3` on PATH that exits 0 without running the code still reads as clean. Repro (measured): a stub `python3` (`#!/bin/sh` plus `exit 0`) first on PATH gives exit 0 for the bare-phrase ask. Fix: python prints a final sentinel line, and the lint requires it.
2. `lint-ask.sh:50 @ 54f1771e` "`z = lambda c: c == "\t" or unicodedata.category(c) == "Zs"`": the app's `CharacterSet.whitespaces` is Zs plus tab plus U+200B. That was measured by enumerating every scalar with Swift, and U+200B is the only difference. A zero-width space before `Why now:` ends the span in the app but not in the lint, so the lint is looser. Repro (measured): `- Yes: a`, then `​Why now: x`, then `- No: b` and the Recap line. The lint gives exit 0, while the app reads 1 option and draws no buttons. Fix: add U+200B to `z`. The header line "trims Unicode spaces like the app" is then exact.
3. `lint-ask.sh:74 @ 54f1771e` "`unicodedata.category(label[1])[0] == "M"`": the app's first grapheme also absorbs extenders that are not category M, so a label can start with an ASCII letter in the lint's eyes and not in the app's. Those extenders are ZWJ U+200D, ZWNJ U+200C, the emoji modifiers U+1F3FB–1F3FF and the tag characters U+E0020–E007F. The lint accepts such a label, and the app drops that option. Repro (measured): `- A‍: text` among two other options. Fix: also reject when `label[1]` is in that set. These are real misses, but nobody types them.

**Notes**: none new. Round-1 Notes 1 and 2 (the stricter classes, `* ` and `1. ` bullets, the question-reading rule, CRLF) are tracked on cc89f5ee, as the lead ruled.

**Checked**

- **Round-1 blocking, both repros**: an invalid `\377` byte under `LANG`/`LC_ALL=en_US.UTF-8` now prints the bullet violations and the count line, exit 1. Under `LC_ALL=C` it also exits 1. With no `python3` on PATH (PATH reduced to symlinked base tools), the lint prints "the option check could not run (python3 exit 127)" and exits 1, and a clean ask also exits 1, so it fails closed. A stub that exits 1 gives the could-not-run line and exit 1.
- **Other ways the python step can fail**: a body with a NUL byte gives the right violations and exit 1 (bash drops the NUL, and the quoted line is cut there). A 5.7 MB body with 200,001 bullets gives 200,000 violation lines in 30 s, no crash. A stub that exits 0 silently passes (should fix 1).
- **Round-1 should-fix, my own repros**: Recap as the only bullet prints only the count line, exit 1. The NBSP before `Why now:` gives exit 1 (round 1: 0). `Étude` is flagged, exit 1 (round 1: 0).
- **Mutation** (scratch copy of `54f1771e`, `--only lint_ask`): 6 of 6 caught.
  - `good < 2` → `< 1`: caught at `ob-only-recap`, the round-1 survivor.
  - `prc` ignored: caught.
  - The status masked with `; true`: caught.
  - Strict decode: caught.
  - Space-and-tab trim: caught at `ob-nbsp`.
  - No combining check: caught at `ob-comb`.
- **Differential** against the compiled app reference (`parseOption`, `labelSplit`, `isOptionLabel` and the `read` span loop, `swiftc`): I reran the 29,955 round-1 bodies on the new script. 27,202 agree, and every one of the 2,753 that disagree falls in the two accepted stricter classes: 2,604 with a combining mark right after `- `, and 157 with emoji labels counted in code points (one case can hold both). The round-1 looser classes are gone: the decomposed first letter (81 cases) and the NBSP tail (1 case) now agree. A new set of 231 bodies covered 13 extenders after a first letter and 18 space-like characters before or after each tail prefix, on blank first lines and before a bullet. 211 of them agree. The other 20 split three ways: 16 looser from ZWJ, ZWNJ, the emoji modifier and a tag character (should fix 3), 3 looser from U+200B before a tail line (should fix 2), and 1 stricter, `Why now:` followed by U+0301, which ends the span in the lint only. 0 stderr in either run.
- **History**: all 1,355 unique comment blobs under `Boards/` (`--all`) were run through the old and the new lint. 1,317 pass both, 38 fail both, and 0 newly fail. The 114 asks that passed before still pass.
- **Shipped examples**: both fenced asks in `work/templates/ask.md` give exit 0. The discovery question-card shape goes through `file-question.sh` with no warning.
- **Callers**, on a scratch discovery board under `mktemp -d`, since removed:
  - `post-ask.sh`: a bare ask gives exit 1 with 0 comments written. A comma-label ask gives exit 0 and `waiting` set.
  - `post-comment.sh`: a bare ask gives exit 1, and a bulleted record gives exit 0.
  - `file-question.sh`: bare options give the warning and exit 0 with the card filed. Good options give no stderr.
  - `lint-ask.sh`: no argument gives 2, an unreadable file 2, a record 0.
- **Gates**: `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only lint_ask,post_comment,label_kinds,discovery` from the worktree root: rc 0, "smoke: 86 passed". `check-sizes.sh`: 59 rows, 0 wrong. `check-refs.sh`: 270 references, 0 missing.
- **Conduct**: no `__pycache__`, no guide version string under `skills/`, no user path, email or host in the diff. The worktree is clean. The header comment matches the code, except for U+200B (should fix 2). The script now calls `python3` from PATH like its siblings.
- **Not checked**: the full smoke, a `python3` older than 3.7, the app itself drawing buttons, and the blob-count method the fixer questions (1,355 is `git rev-list --all --objects` unique blob shas on comment paths). The ask populations agree.
