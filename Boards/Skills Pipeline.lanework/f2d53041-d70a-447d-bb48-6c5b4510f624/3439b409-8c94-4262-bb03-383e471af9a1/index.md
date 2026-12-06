---
schema: 1
kind: card
title: "A unicode escape with a sign, a blank or an underscore is read as a character"
order: -614.4
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T15:10:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:33Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
`read_double` in `lanework/scripts/heal-board.py` takes a `\u` only before exactly four ASCII hex digits, and `ask-key.py` matches the digits of `\x`, `\u` and `\U` whole, so a key holding a shape libyaml refuses is left as written and never written back with a changed character.

## What is wrong

`read_double` reads a `\u` escape as `chr(int(text[i + 2:i + 6], 16))`. Python's `int(x, 16)` takes more than four hex digits. Each shape below is refused by libyaml 0.2.5, and the reader returns a character instead (measured on `main` at `6966f0a5`, read through `read_double` and through `compact_fm`):

| Between `\u` and the closing quote | Read as | libyaml |
|---|---|---|
| `+041`, `0x41` | `A` | refused |
| ` 41a`, `41a ` (a blank, tab, no-break space or line break either side of the digits) | `К` | refused |
| `1_23` | `ģ` | refused |
| `-000` | NUL | refused |
| four decimal digits outside ASCII (Arabic-Indic, fullwidth) | the character they spell | refused |
| `ZZZZ`, `12` | `ValueError`, not `ParseError` | refused |

- `compact_fm` writes each of the first five with the changed character, exit 0, no message, wherever the escape sits: a list item, a nested item, a quoted key, a mapping value, a flow.
- `heal-board.py --apply` on a throwaway board with no board healer: a label `"\u+041"` is re-stamped as `"A"` (H13), exit 0. `"\uZZZZ"` ends in a Python traceback out of `main`.
- `ask-key.py` (`read_quoted_scalar`, the `xuU` branch): the check is `re.match(r"^[0-9a-fA-F]+$", digits)`, and `$` matches before a trailing line break, so `"\u41a<LF>"` is read as `К` and `"\x4<LF>"` as U+0004. libyaml refuses both. A sign, a blank before the digits and a short escape are already refused there.
- Clean on `main`: the perl in `scalar_text` (`lib.sh`) and `unquote` in `lanework-merge.py` refuse every shape and keep the text as written.
- Wording of the first body, corrected: there is no `lib.sh` copy of the reader. `compact_fm`, `union_labels` and `union_lane_defaults` load `heal-board.py` by path, so one fix in `read_double` covers every loader and the heal's own run.

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1/53461ae2-4edb-4f8d-8610-d8761a1efc91): the strict read, in `read_double` itself, raising the reader's own `ParseError`. No guard in `lib.sh`.

- **`read_double`**: a `\u` is read only when the next four characters are all in `[0-9a-fA-F]`; otherwise `ParseError`. Every loader already answers `ParseError` (the key is left as written, or the card is refused with its own line), so none changes. A short or non-hex escape raises `ParseError` too, no longer `ValueError`.
- **`ask-key.py`**: the digits of `\x`, `\u` and `\U` are matched whole (`re.fullmatch`, ASCII hex), so a line break after the digits is a short escape.
- **A note at `read_double`** says the port departs from heal v11 on this line, so the next port pass keeps it. The header of `heal-board.py` gets no second note from this card; the writer card adds its own line there.
- **Not** the guard in `lib.sh`: it covers `compact_fm` alone, leaves `union_labels` and the heal's own run reading a changed character, and needs a second reader of quoted text to tell `\u` from `\\u`. Not a patch of the loaded copy at each loader: four sites for one line.
- **Not** `\x` or `\U` in the port (refused today as a bad escape), a lone surrogate, or an escape that decodes to a control character: [the writer card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc) fixes what is written.
- **Out of scope, an app defect**: the board's own healer (`.schema/bin/lanework-heal.py`, heal v11) holds the same `read_double` line, and the app writes that file. It is an Issue for the app's board, filed by the session with this card's link; nothing here waits on it.

## Files

- `skills/lanework/scripts/heal-board.py`: `read_double` and its note.
- `skills/work/scripts/ask-key.py`: the digit check of the `xuU` branch.
- `skills/lanework/scripts/lib.sh`: only the comment in `union_labels` that names a short `\u` escape as a `ValueError` (the tuple stays: bad UTF-8 and a lone surrogate still raise it).
- `tests/smoke.sh`: the cases below, in `sec_lease`, `sec_heal_board` and `sec_board_writes`.
- `docs/scripts/lanework.md` and `docs/scripts/heal.md`: a row only where one states what is refused or read.

## Verification

Red first, as the branch's first commit.

- Real `lease.sh stake`, `renew` and `release` on a throwaway board: one card per shape in the table (the first five rows) and per place (item, nested item, quoted key, value, flow). Each: exit 0, the lease landed, the key's lines byte for byte, the validator's verdict unchanged; a healthy key beside it compacted. A quoted key at column 0: refused, the card untouched. Fails on `main` for every shape.
- `label-card.sh` on a card holding a shape: its unreadable-card line, the card untouched.
- `heal-board.py --apply --ignore-board-copy` on a throwaway board holding one: the file byte for byte and named in the output, never a traceback; the same for `\uZZZZ`.
- `ask-key.py`: a line break after the digits of `\x`, `\u` and `\U` is refused as a short escape is; a valid one of each reads as on `main`.
- Pins, green at both ends: `"é"`, `"\\u12"`, `"\\u+041"`, a literal `"😀"`, upper and lower case hex, `\u0000`, an escape as the last four characters before the quote, two in a row, and every pin of [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925).
- The side-by-side heal cases stay green: no fixture holds a shape.
- `bash -n`; `tests/scope.sh main` names `full` (`heal-board.py` is a `full` row): one run, on the landing branch.

## Done when

- Every shape in the table is left as written with the write landed (or refused with the card whole, at column 0), the heal names the file and never prints a traceback, `ask-key.py` refuses the line-break shapes, every pin holds, and the note at `read_double` names the departure from heal v11.

## Risks

- Persisted text, and every `lib.sh` writer loads this reader. Adversarial review at opus. Attack: a valid escape now refused (case of the hex, `\u0000`, an escape just before the quote, two in a row, `\\u` before a bad tail); a script's own key or a healthy key no longer compacted; a path that caught `ValueError` and now misses `ParseError`; a shape of `int()` not listed above.
- Order: the strict read turns the `\uZZZZ` and `\u12` red cases of the bad-escape card green before that card's own fix, so it must not land first. This card builds only after [that card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925) and [the lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566) are on `main`.
- One landing branch and one full run with [the writer card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc): the same file and the same smoke section, different functions. Neither blocks the other.
- Back to counsel if a side-by-side heal case goes red or a fixture holds a shape; a loader answers `ParseError` worse than it answered the changed read (a traceback, a staged file left empty, a write half landed); or the heal's own run on a bad escape cannot be had without a further edit to the port.

## Open calls

None. The app-board Issue for the board healer's identical line is the session's to file, not a call.

## Recommendation

Build, sonnet, after the bad-escape and lossy-shapes branch is on `main`: a routine write changes a person's text with no error.
