---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:24:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:24:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: fix the writer, `emit_str` in `lanework/scripts/heal-board.py`: every character libyaml will not read back from a quoted string is written as a `\uNNNN` escape**

- **Found** (scratch run on main, `compact_fm` over a block `labels` list, read back with libyaml):
  - `"\u0000"`, `"\0"`, `"\u0001"`, `"\u001b"`, `"\u007f"` → the raw byte is written. libyaml then refuses the whole file. The board's validator still passes it.
  - `"\u0085"` → raw U+0085, which libyaml reads as a space. This is the only "space" case; the card body's `"\u0000"` example is wrong.
  - `"😀"` and a lone `"\ud800"` → `UnicodeEncodeError` traceback out of `compact_fm`, exit 1 (the staged file only).
  - U+00A0, U+2028, U+2029, U+FEFF and tab, LF, CR read back the same today.
  - `lib.sh` has no copy of `emit_str`: `compact_fm`, `union_labels` and `union_lane_defaults` load `heal-board.py`. One fix covers all three and the heal's own H01 and H17 writes.
  - The board's own healer (`.schema/bin/lanework-heal.py`, v11) has the same `emit_str`, byte for byte.
- **Approach**: escape in `emit_str`, beside the three escapes it has. Set: U+0000–U+001F less tab, LF, CR; U+007F–U+009F; U+2028, U+2029; U+FEFF; U+D800–U+DFFF; U+FFFE, U+FFFF. Spelling `\uNNNN`, lower-case hex: the one form `read_double` reads back. The shaper confirms the set against libyaml in scratch and lists it in the body. Reason: `.schema/HEAL.md` H17 says "every value reads the same", so the port is fixed toward its own specification, and the value survives instead of the key being frozen.
- **Not**:
  - Not a sixth test in `HIDDEN_KEYS_PY` that hides the key: it leaves `union_labels`, `union_lane_defaults` and the heal itself writing raw bytes, and a value that can be written correctly needs no hiding.
  - Not a `HEAL_VERSION` bump or an edit under `.schema/`: the version names the board healer's, and the board's files are the app's. The header of `heal-board.py` gets one line naming the difference.
  - Not a decode table widened in `read_double` (`\x`, `\e`, `\N`): those raise `ParseError` today, so the key is left as written, which is safe.
  - Not a fix for the heal on a current board: there the board's v11 healer runs, not the port. The proposal names that, and the validator passing a raw control byte, as defects of the app with this repro, out of scope here.
- **Split and order**: one fix per card, one shaper for both. [3439b409](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1) is the reader (`read_double` takes `\u+041`), this card is the writer: different functions, the same file, the same smoke section, the same question of parity with the board's healer. Keep two cards and two proposals; build them on one landing branch with one run. Neither blocks the other. The surrogate crash is fixed here by the escape (a pair goes back out as it came in); whether a lone surrogate is refused on read belongs to 3439b409.
- **Tier**: sonnet, shaper and fixer.
- **Review**: adversarial: persisted data, on the write path of every filing script.
- **Verify**: red first, in smoke, with the `yaml` module smoke already imports:
  - a block `labels` entry holding each of `\u0000`, `\u0001`, `\u007f`, `\u0085`, filed through `compact_fm`: the frontmatter parses after, and the value equals the value before. Fails on main for all four.
  - the surrogate pair: exit 0 and the key's text unchanged.
  - the same value through `union_labels`, and through `heal-board.py --apply --ignore-board-copy` on a throwaway board (H17).
  - control: U+00E9, an emoji and U+00A0 stay raw, so no healthy board gains an H17 finding. The side-by-side heal cases stay green.
  - `docs/scripts/lanework.md` and `docs/scripts/heal.md` read for a line the change makes untrue.
- **Open calls**: none
- **Back if**: a side-by-side heal case goes red; the set above is wrong against libyaml in either direction; a caller of `emit_str` needs the raw character (a stderr note, a record body); the 3439b409 proposal changes what `read_double` returns for a surrogate.
