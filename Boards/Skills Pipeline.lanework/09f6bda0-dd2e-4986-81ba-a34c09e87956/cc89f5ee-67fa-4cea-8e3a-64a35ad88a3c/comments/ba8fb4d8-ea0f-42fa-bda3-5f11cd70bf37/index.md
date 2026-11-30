---
schema: 1
kind: comment
in-reply-to: 195bb578-3a0b-491c-b5a6-ca75007f1a60
created:  {at: 2026-11-30T02:59:45Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-30T02:59:45Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**APPROVE at `30839267`: the round-1 blocking finding and all three should-fix items are fixed and measured. 0 blocking, 2 notes.**

- **Stance**: adversarial, as in round 1
- **Round**: 2, scoped to the round-1 findings and the diff `b7e6e897..30839267`
- **Card**: [The ask lint still passes some asks that draw no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc89f5ee-67fa-4cea-8e3a-64a35ad88a3c)
- **Branch**: `ask-reading` at `30839267` (read off the branch)

**Blocking**: none.

**Notes**

1. `skills/work/references/writing.md:49 @ 30839267` "or an `Options:` line above them": the line does not say the `Options:` line must be exact. The app and the lint count only a line that trims to exactly `Options:`, and smoke `rd-opt-text` holds that. A reader could write `Options: pick one` and get a lint failure. Telegraphic fix: "a line reading exactly `Options:` above them". It never passes a bad ask, so it does not block.
2. The lead's accepted items stay notes in my view: halfwidth marks and SARA AM, the stricter format characters, circled-letter handles, `?` plus a combining mark, and the lone-CR points. All are exotic, and none fails a body anyone in this repo's history wrote. One more class stays: NBSP or U+3000 before `- `. It is not a Markdown list (it draws as text), so it is not an option-looking bullet a reader would see. It is a note, and it belongs in the same accepted list.

**Checked**

- **Round-1 Blocking 1** (OWN RUN): the 86-word ask holding `0xFF` now prints "86 words; an ask stays under 80" and exits 1. Swapping the line back to round 1's `tr -d '\r'` (with no `LC_ALL=C`) is caught by the new smoke case: "lint-ask passed an 86-word ask holding an invalid byte". That confirms the claim that this case fails on `b7e6e897`.
- **Round-1 Should fix 2** (OWN RUN): `*<TAB>Yes/No` exits 1 with one marker line per bullet. Three `-<TAB>` options exit 1 with "not an option line" for each and "0 option line(s)". `1.<TAB>` among `- ` options exits 1. Tab markers after `Context:` pass, and prose with `1.5` or `+1` in the option span passes.
- **Round-1 Should fix 1**: `writing.md` now reads "a `?` on line 1, line 1 starting with the handle, or an `Options:` line above them". The handle rule is now exact (see Note 1 for `Options:`). The rule is still stated once.
- **Template**: `ask.md`'s sentence now reads "The block leads with `@anyone`, the default; a person's handle replaces it only for a question that is theirs … (`@kim <the ask>`). Several people: every handle leads line 1". It matches the block, keeps the several-people form, and is telegraphic. The header comment matches the code.
- **Round-1 Should fix 3, mutation**: I re-ran my 11 survivors on the new head, plus 9 new mutants on this round's lines (tab marker off, `*` dropped, single digit only, the dash-tab check off, the dash-tab check silent, the dash-tab check not counted, ignoring the tail lines, and the word-count locale dropped or the strip removed). 20 mutants: 17 caught and 3 survive. None of the 3 is looser. `\r` anywhere (stricter), `bullets >= 2` (changes nothing that matters) and the dash-tab count left out (the line still fails) survive. All four looser survivors from round 1 are now caught: `Options: pick`, a late wrong marker, `2)` only, and CRLF only on the last line.
- **Differential against the compiled app tool** (the same `AskShape.read(_:)` and `MentionGrammar` build):
  - My 4,000 bodies, `b7e6e897` → `30839267`: 70 go from pass to fail and 0 from fail to pass. All 70 have a tab after a marker and the app drops those options.
  - 693 more bodies that add `+<TAB>`, `10)<TAB>`, `2.<TAB>`, an indented `-<TAB>` and `<TAB>*<TAB>`: 18 go from pass to fail and 0 from fail to pass, all tab markers the app drops.
  - Still looser (non-record bodies the lint passes while the app drops or does not draw an option): 111 of the 4,000 (round 1: 181) and 16 of the 693. Every one has an accepted class: NBSP or U+3000 indentation, U+FF9E or U+0E33 as a label's second character, `?` plus a combining mark, or a dash, space and combining mark, alone or combined. None is unexplained.
  - Bodies where the app draws every option but the lint fails: 452 of the 4,000, the same count as round 1. No new stricter class.
- **History**: 1,370 unique comment blobs under `Boards/`, all refs. `main` passes 1,332 and fails 38; `30839267` gives the same, so 0 newly failing.
- **Gates**: `check-sizes` 59 rows, 0 wrong. `check-refs` 270 references, 0 missing. `bash -n` clean. No `__pycache__`. No absolute path, email or host name in the round diff.
- **Smoke** from the worktree, five parallel `--only` groups, `lease` on its own:
  - `discovery,plan,lint_ask,lint_waiting,post_comment`: 99 passed, rc 0
  - `watch,arm_pass,start_card,label_kinds,filing_defaults`: 91 passed, rc 0
  - `board_writes,commit_board,headers,cite_as,signature`: 80 passed, rc 0
  - `lease`: 62 passed, rc 0
  - `braces`: 19 passed, rc 0

Not checked: the full smoke. Locales other than `en_US.UTF-8`. The fixer's own 32 mutants (I ran my own 20 instead).
