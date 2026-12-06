---
schema: 1
kind: card
title: "A frontmatter rewrite writes a control character raw, so the file no longer parses"
order: -512
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T14:57:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:29Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
`emit_str` in `lanework/scripts/heal-board.py` writes every character libyaml will not read back from a quoted string as a `\uNNNN` escape, so a rewrite never leaves a control byte in a file or loses a value to a traceback.

## What is wrong

The card as filed said a value read as `"\u0000"` is written back as a space and that `lib.sh` has a copy of `emit_str`. Both are wrong. There is no copy: `compact_fm`, `union_labels` and `union_lane_defaults` load `heal-board.py` by path, and the heal's H13, H17 and report lines call the same function. `emit_str` escapes backslash, quote, line feed, carriage return and tab, and writes every other character raw.

Measured on `main` at `6966f0a5`, a block `labels` entry run through `compact_fm` and read back with libyaml 0.2.5 (`CSafeLoader`):

| Value read from the file | Written | Read back |
|---|---|---|
| `\u0000`, `\0`, `\u0001`, `\u001b`, `\u007f`, `\u009f`, `\ufffe`, `\uffff` | the raw character | libyaml refuses the whole file; the board validator still passes it |
| `\u0085` | raw U+0085 | read as a space (the one value that changes) |
| `\ud800`, and the pair `\ud83d\ude00` | `UnicodeEncodeError` traceback out of `compact_fm`, exit 1 (the staged file only) | not written |
| U+00A0, U+00E9, an emoji, U+E000, tab, LF, CR | unchanged or already escaped | read back the same |

- Heal run, throwaway board with no board healer, `heal-board.py --apply --ignore-board-copy`: a label `"\u0001"` is re-stamped (H13) with the raw byte; a label `"\u0085"` is rewritten (H17) with raw U+0085; a label holding the escaped pair dies in a traceback, because the repair line is printed through `emit_str` too.
- Brute force over every code point against libyaml: raw characters it refuses are U+0000-0008, 000B-000C, 000E-001F, 007F-0084, 0086-009F, FFFE-FFFF; raw U+0085 is read as another character; every `\uNNNN` and `\UNNNNNNNN` escape of a non-surrogate reads back as itself. U+2028, U+2029 and U+FEFF read back unchanged raw. Surrogate escapes, single or paired, are refused by libyaml: a pair does not read as an emoji.
- The board's own healer (`.schema/bin/lanework-heal.py`, v11) has the same `emit_str`, byte for byte. Out of scope here (see below).

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc/40b6ae30-b5b1-46dd-9551-6c3ef66ec52c): fix the writer, in `emit_str`, beside the escapes it has.

- One substitution after the existing replaces, over the class: U+0000-U+001F less tab, LF and CR; U+007F-U+009F; U+2028, U+2029; U+FEFF; U+D800-U+DFFF; U+FFFE, U+FFFF. Spelling `\uNNNN`, lower-case hex: the one form `read_double` reads back. Applied after the backslash replace, so the inserted backslash is not escaped again.
- The set is the measured libyaml set (U+0000-001F less tab, LF and CR; U+007F-009F; U+FFFE and U+FFFF; U+0085 included) plus U+2028, U+2029 and U+FEFF, which libyaml reads back unchanged raw. Counsel's record keeps those three, so they are built as ruled: an escape reads the same under libyaml and costs nothing, and they do not fire H17, which looks at layout, not quoting. A smaller set would also pass libyaml. Surrogates: the value goes back as it came in (`\ud83d\ude00` stays `\ud83d\ude00`); libyaml refused the file before and refuses it after, and the crash is gone.
- Reason: `.schema/HEAL.md` H17 says "every value reads the same", so the port is fixed toward its own specification and the value survives, instead of the key being frozen.
- **Not** a sixth test in `HIDDEN_KEYS_PY` that hides the key: it leaves `union_labels`, `union_lane_defaults` and the heal itself writing raw bytes, and a value that can be written correctly needs no hiding. Not a `HEAL_VERSION` bump or an edit under `.schema/`: the version names the board healer's. The header of `heal-board.py` gets one line naming the difference from heal v11. Not a wider decode table in `read_double` (`\x`, `\e`, `\N` raise `ParseError`, so the key stays as written, which is safe).
- **Out of scope, defects of the app with these repros**: the board healer's identical `emit_str`, so on a current board (where the board's v11 healer runs, not the port) a heal still writes the raw byte; and the board validator, which passes a raw control byte. Neither is fixable here. They are Issues for the app's board, the session's to file. The same applies to `read_double` in the board healer ([the reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1)).
- A lone surrogate refused on read stays with the reader card, which does not change what `read_double` returns for a surrogate escape.

## Files

- `skills/lanework/scripts/heal-board.py`: `emit_str`, and one line in the header naming the difference from heal v11.
- `tests/smoke.sh`: the cases below, in `sec_heal_board` and `sec_compact_form`.
- `docs/scripts/lanework.md` (the `compact_fm` row) and `docs/scripts/heal.md`: read for a line the change makes untrue; edit only such a line.

## Verification

Red first, in smoke, with the `yaml` module smoke already imports.

- A block `labels` entry holding each of `\u0000`, `\u0001`, `\u007f`, `\u0085` filed through `compact_fm`: the frontmatter parses with libyaml after, and the value equals the value before. Fails on `main` for all four.
- The range edges: `\u009f`, `\ufffe`, `\uffff` parse; `\u2028`, `\u2029`, `\ufeff` are written as escapes and read back equal.
- The surrogate pair and a lone `\ud800`: exit 0 and the key's text unchanged byte for byte (not libyaml-readable, as before). On `main`: exit 1 with a traceback.
- The same value through `union_labels`, and through `heal-board.py --apply --ignore-board-copy` on a throwaway board (H13 and H17), and the dry run's output line printed without a traceback.
- Control: U+00E9, an emoji, U+00A0 and U+E000 stay raw, so no healthy board gains an H17 finding. The side-by-side heal cases stay green: no fixture holds a character in the set.
- Round trip: write, then `read_double` reads the escape back to the same character.
- `bash -n`; `tests/scope.sh main` names `full`: one run, on the landing branch.

## Done when

- Every value in the set is written as an escape and reads back equal under libyaml (a surrogate: text unchanged, no crash), the heal's own repair lines print without a traceback, the controls stay raw, and the header names the departure from heal v11.

## Risks

- Persisted data on the write path of every filing script. Adversarial review at opus. Attack: a caller of `emit_str` that needs the raw character (a stderr note, a record body); a double escape (`\\u0001`); a plain key or timestamp pulled into the escape (`plain_ok` returns first); a value outside the set that libyaml still refuses; the report line of a heal now showing an escape where a person read the character.
- One landing branch and one full run with [the reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1): different functions, the same file and smoke section. Neither blocks the other, but the branch is cut after [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925) and [the lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566) are on `main`, since the reader card needs them. Once they land, `compact_fm` hides a surrogate key before `emit_str` sees it; the heal and `union_labels` still reach it, so the pair case is kept for them.
- Back to counsel if a side-by-side heal case goes red, a value outside the set is still refused by libyaml, a caller needs the raw character, or the reader card changes what `read_double` returns for a surrogate.

## Open calls

None.

## Recommendation

Build, sonnet, on the landing branch with the reader card: a routine write leaves a file libyaml refuses, or a value read back changed, with the validator still green.
