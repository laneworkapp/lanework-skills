---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:20:52Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:20:52Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Delta review of `71045fb4..a5f5604f`, round 2: notes 1 to 3 of [the round-1 verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/d5d036b6-c969-4f6b-9a10-1e34ad0aeb83) are fixed, and 152 hostile titles read the same under `LC_ALL=C` and UTF-8, equal to Python's `" ".join(s.split())`. 2 notes.

- **Stance**: adversarial (the fixer ran at opus)
- **Round**: 2 (delta review of `71045fb4..a5f5604f`)
- **Card**: [arm-pass and fm_value readers mishandle folded and tabbed titles](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979)
- **Branch**: `card/fm-title` at `a5f5604f` (`94e9d1e1` case, `a5f5604f` fix)

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh:245 @ a5f5604f` "t=${t# }; printf '%s' \"${t% }\"": the one-space trims on the unflagged path still grow faster than the title in bash 3.2 under UTF-8, though only far past any real title (measured, one `fm_title` call, a title of short words). 3000, 9000 and 27000 chars take 0.014, 0.023 and 0.088 s. 81000 chars take 0.655 s and 243000 chars 5.557 s. Under C the same two take 0.083 and 0.542 s. Attributed: at 243000 chars `scalar_text` takes 0.068 s and the two trims 9.350 s. Not worth a change now; if one is wanted, do the trim in the awk, which already folds the runs.
2. `tests/smoke.sh @ 94e9d1e1` "alarm 10": the 9000-character bound catches the old collapse only under UTF-8. At `71045fb4`, `LC_ALL=C` read the title in 6 s, inside the bound, and UTF-8 was killed at 10 s (rc 142). The sub-case still fails before the fix through its UTF-8 half and its locale half. Against the fix (0.02 to 0.03 s) the bound leaves a margin of about 300x, so it cannot flake.

**Checked**

- **Correctness vs done-when** (measured):
  - Equal to Python: `r2/cmp.py` writes 152 titles and compares `fm_title` under C and under UTF-8 with Python's `" ".join(d.split())`, where `d` is the base `scalar_text` of the same joined title. Result: `cases 152 bad 0`. The titles cover:
    - every character in the header's whitespace set, literal in double quotes, literal in a plain title, and as a `\uXXXX` escape;
    - near misses that share a lead or trailing byte with a matched sequence: U+2010, U+2014, U+200B, U+2030, U+205E, U+2060, U+3001, U+30A0, U+1681, U+167F, U+00A1, U+0084, U+0086, U+009F, a CJK ideograph, an emoji, a private-use character;
    - invalid UTF-8: a lone A0 byte, E2 80 cut short at the end and before a space, a stray lead before E2 80 A8, a lone C2, FF, overlong C0 A0, and a stray continuation byte before C2 85;
    - CJK and emoji text with U+3000 and U+2003 between the characters;
    - a folded title ending in U+00A0 with a U+3000 continuation.
  - Python's whitespace set equals the header's list exactly: `isspace` over every code point, no difference.
  - Byte matching is safe: every multi-byte alternative starts with a UTF-8 lead byte (C2, E1, E2, E3), which never occurs inside another character, and the single-byte alternatives are ASCII. The near-miss and invalid-UTF-8 rows confirm it.
  - Folding before decoding changes nothing that `scalar_text` decodes. Checked rows: runs inside double and single quotes, a quote holding `''`, a ` #` comment after a tab run, a `#` after a tab inside plain text, `"a\  b"`, a backslash before a literal tab, `\t\t`, a trailing backslash in double quotes and in a plain title, a backslash inside a plain title, `\_`, `\N\L`, `\x85`, `\v\f`, a title of blanks only, and an empty title. Every row equals Python's reading.
  - The awk prefixes a `0`/`1` flag to its output. Titles that themselves start with a digit read whole: `1abc  x` gives `1abc x`, `"0\tq"` gives `0 q`, and `1` gives `1`.
  - The round-1 board's 29 titles were rerun on `a5f5604f`. `arm-pass.sh` prints 29 lines, all 7 fields, and `lease.sh list` 9 lines, all 5 fields; the CRLF card is not listed, as at base. The output is byte-identical between `LC_ALL=C` and UTF-8. U+00A0, U+2003, U+3000 and U+001C now match `read-board.sh`. The remaining differences are the 3 titles the validator refuses and the 2 `read-board.sh` readings already in round-1 note 4.
- **Project conduct**: the case and the fix are separate commits with plain messages; no board writes. The header comment states the whitespace set, the byte matching and the cost model, and each matches the code.
- **Both paths**:
  - A flagged title takes one `perl` pass after `scalar_text`; an unflagged title starts no new process.
  - The flag regex was checked against every whitespace character: none was missed. A miss would leave the character on the unflagged path, which never collapses it.
  - An empty title or a missing `title:` key prints empty.
  - Hostile shell text goes to `perl` as an argument or on stdin: no injection. a command substitution and a backquoted command in a title printed as text and no file appeared.
  - Without `perl` on the PATH, a flagged title fails loudly (`perl: command not found`, rc 127), as base `scalar_text` already does on its slow path. An unflagged title still reads.
- **Fail-before**: OWN RUN agreed with FIXER RUN.
  - I put `71045fb4`'s `lib.sh`, `lease.sh` and `arm-pass.sh` and `a5f5604f`'s `tests/smoke.sh` into the scratch worktree and ran `--only arm_pass`. It failed at the new case with the stated reason, 26 ok before it: under `LC_ALL=C`, U+00A0, U+3000 and U+001C were kept as bytes.
  - The 10 s part, timed separately at `71045fb4`: C 6 s, UTF-8 killed (rc 142).
  - Afterwards I restored the scratch worktree to its base files.
  - Pass-after: OWN RUN `--only arm_pass` at `a5f5604f`: `smoke: 49 passed`.
- **Test adequacy**: the new sub-case sits beside the round-1 `fm_title` cases in `sec_arm_pass`, with one `ok` line. It covers the two locales, a decoded and a literal Unicode space, U+001C, and a U+00A0 before `#` that stays text.
- **Blast radius**: `71045fb4..a5f5604f` touches only `fm_title`, its comment and the moved `cite_of` comment in `lib.sh`, plus one smoke block. `fm_value`, `scalar_text`, `lane_by_title`, `next_cite` and `cite_of` are byte-identical to `81b413a8` (hash of each function body). The `cite_of` comment is directly above `cite_of()` again.
- **Linear cost** (measured, one `fm_title` call):

  | title | 3000 chars | 9000 chars | 27000 chars |
  |---|---|---|---|
  | quoted, short words (unflagged) | 0.011 s C, 0.014 s UTF-8 | 0.013 s C, 0.023 s UTF-8 | 0.023 s C, 0.088 s UTF-8 |
  | flagged by U+00A0 and `\t` | 0.017 to 0.018 s | 0.022 s | 0.030 to 0.032 s |
  | plain, U+3000, tab and U+2003 runs | 0.014 to 0.017 s | 0.015 to 0.021 s | 0.018 to 0.031 s |

  Round 1 measured 2.387 s at 3000 chars. Past 27000 chars, see note 1.
- **Population**: 152 titles in `r2/cmp.py`, all compared in 2 locales; 29 board titles through both scripts in 2 locales; 9 timed titles in 2 locales, plus 2 longer ones.

**Hypotheses**, written before reading [the fixer's round-2 record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979/cc9e6425-d857-409f-85ef-df268069a240). 1 of 6 held.

1. The flag regex wrongly matches inside a CJK or emoji character, or misses a whitespace character: refuted (near-miss rows, every set member).
2. Folding space and tab runs before `scalar_text` changes a decoded escape or a `#` comment: refuted.
3. The macOS awk handles octal byte escapes in a bracket wrongly under `LC_ALL=C`: refuted (every whitespace character flagged).
4. The `0`/`1` marker strips a leading digit of a title: refuted.
5. A trim on a long UTF-8 string is still superlinear: held, only past about 50000 chars (note 1).
6. The 10 s bound would pass at `71045fb4` and so not discriminate: refuted for UTF-8, held for C (note 2).
