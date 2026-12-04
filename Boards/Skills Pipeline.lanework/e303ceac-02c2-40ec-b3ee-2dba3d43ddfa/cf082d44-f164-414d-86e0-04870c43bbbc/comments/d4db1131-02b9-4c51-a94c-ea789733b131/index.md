---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:21:40Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:21:40Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: fixer on `card/scalar-text`, cut at `db055ef2` (the fail-before base)**

- **Test first**: one contiguous block at the end of `sec_founding`. A throwaway board with the four lanes (`'It''s single'`, `"Café"`, `"Odd \"lane\" \\ x"`, `Plain "end"`), a card in each titled the same way; `file-card.sh` into each lane by its real title, `move-card.sh` into each; `read-board.sh` lane and card titles decoded; `lane_by_title` under `LC_ALL=C` and a UTF-8 locale; `frontier.sh` and `card_ref` on a title holding one backslash.
- **Fix**: `scalar_text` in `lib.sh` (bash fast path, else one `perl` call), every `strip_quotes` caller renamed, the second decode dropped in `card_ref` and `frontier.sh`.
- **read-board.sh**: its titles already go through `heal-board.py`'s parser (merged since shaping), so the four titles print decoded at the base. Its `title_of` fallback (a file the parser refuses, e.g. a `\x41` escape) still mirrors `strip_quotes`: it calls `scalar_text` instead, through one `bash` call for that rare path, so the decoder stays in one file. A `\x` title case covers it.
- **Not touched**: the `sed` quote-strippers for `cite-as`, `rel`, `to`; `fm_title` and folded titles (aa1e1431).
