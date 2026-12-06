---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:24:49Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:24:49Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the strict read, in `read_double` itself, raising the reader's own `ParseError`; no guard in `lib.sh`; `ask-key.py` gets the same check for the one shape it lets through**

- **Scope**: stands, wider than the body. Measured on `main` at `9aa7a0cb`, against libyaml 0.2.5:
  - The board's own healer (`.schema/bin/lanework-heal.py`, heal v11, line 153) holds the same line as the port. The port is faithful; the fault is the healer's.
  - `read_double` takes more than the three shapes. Each is refused by libyaml and read as a character: a sign (`\u+041`), a blank, tab, line break or no-break space before or after the digits (`\u 41a`, `\u41a `), an underscore (`\u1_23`), a `0x` prefix (`\u0x41`), digits outside ASCII (Arabic-Indic, fullwidth), and `\u-000`, read as NUL.
  - `compact_fm` writes each with the changed character, exit 0, wherever the escape sits: a list item, a nested item, a quoted key, a mapping value, a flow, a quoted key at column 0.
  - `work/scripts/ask-key.py` has one such shape: `\u41a` followed by a line break is read as `К` (its `$` matches before the break, then `int()` strips it). The same line serves `\x` and `\U`.
  - Clean: the perl in `scalar_text` (`lib.sh`) and `unquote` in `lanework-merge.py` (`json.loads`) refuse every shape and keep the text as written.
- **Approach**: `read_double` in `lanework/scripts/heal-board.py` takes a `\u` only before exactly four ASCII hex digits and raises `ParseError` otherwise. One place covers every loader of the reader (`compact_fm`, `union_labels`, `union_lane_defaults`, the read-only ones) and the heal's own run. `ParseError` is the error each of them already answers. Tried on a scratch copy, `lib.sh` untouched: every shape above is left byte for byte with the write landed (exit 0) and the healthy key beside it compacted; `"é"` and `"\\u+041"` are written as on `main`; a quoted key at column 0 becomes a refusal with the file whole, as a quote left open there is. A short or non-hex escape (`\uZZZZ`) raises `ParseError` too, no longer `ValueError`.
  - The port departs from heal v11 on this one line. A note at `read_double` says so, so the next port pass keeps it.
  - `ask-key.py`: the digits of `\x`, `\u` and `\U` are matched whole.
  - The card gains the `work` label.
- **Not**:
  - Not the guard in `lib.sh`: it covers `compact_fm` alone, leaves `union_labels` and the heal's own run reading a changed character, and needs a second reader of quoted text to tell `\u` from `\\u`.
  - Not a patch of the loaded copy at each loader: four sites for one line, and the heal's own run is still wrong.
  - Not the board's healer: the app writes it. The same line there is an Issue for the app's board, filed with this card's link; nothing here waits on it.
  - Not `\x` or `\U` in the port (refused today as a bad escape), not a lone surrogate, not an escape that decodes to a control character: each has its card.
- **Split and order**: one worker, one branch, after the branch of [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925) and [the lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566) is on `main`: this fix turns that card's `\uZZZZ` and `\u12` red cases green before its own fix, so it must not land first. Files: `skills/lanework/scripts/heal-board.py` (`read_double`), `skills/work/scripts/ask-key.py` (the escape digits), `skills/lanework/scripts/lib.sh` (only the comment in `union_labels` that names a short `\u` escape as a `ValueError`), `tests/smoke.sh`, and a `docs/scripts/` row only where one states what is refused.
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial, opus: persisted text, and every `lib.sh` writer loads this reader. Attack: a valid escape now refused (upper and lower case hex, `\u0000`, an escape as the last four characters before the quote, two in a row, `\\u` before a bad tail); a script's own key or a healthy key no longer compacted; a path that caught `ValueError` and misses `ParseError`; a shape of `int()` not listed above.
- **Verify**:
  - Red first. Real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape under Scope and per place (item, nested, quoted key, value, flow): exit 0, the lease landed, the key's lines byte for byte, the validator's verdict unchanged. Column 0: refused, the card untouched.
  - `label-card.sh` on a card holding a shape: its unreadable-card line, the card untouched. `heal-board.py --apply` on a throwaway board holding one, with no board healer in it: the file byte for byte and named in the output, never a traceback; the same for `\uZZZZ`.
  - `ask-key.py`: the line-break shape after `\u`, `\x` and `\U` is refused as a short escape is; a valid one of each reads as on `main`.
  - Pins, green at both ends: `"é"`, `"\\u12"`, a literal `"😀"`, every pin of the bad-escape card.
  - The side-by-side heal cases stay green: no fixture holds a shape.
  - `tests/scope.sh main`, owed once on the landing branch.
- **Open calls**: none
- **Back if**:
  - a side-by-side heal case goes red, or a fixture holds one of the shapes
  - a loader answers `ParseError` worse than it answered the changed read: a traceback, a staged file left empty, a write half landed
  - the bad-escape branch is not on `main` when this is ready to build
  - the heal's own run on a bad escape cannot be had without a further edit to the port
