---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:09:48Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:09:48Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: confirmed and wider than the card; recommend Build, as the first commit of the branch it shares with the lossy-shapes card.**

- **Decided**: `hide_commented` catches any error, `hide_unread` hides a key whose read cannot be encoded as UTF-8 (reported as 0, the number of every guard doubt), and `compact_fm` builds and encodes the whole text before it opens the file.
- **Differs from the cards' first wording**: a literal `"😀"` compacts fine; only the escaped surrogates (`"\ud800"`, the pair) die with `UnicodeEncodeError`, which empties the staged file.
- **Seen, not here**: Python's `int(x, 16)` takes `\u+041`, `\u 41a` and `\u1_23` as characters, libyaml refuses them, and the key is written with a changed character (`["A"]`) and no error. It is `read_double` in `heal-board.py`, which counsel keeps out. Worth its own Issue.
- **Evidence**: `compact_fm` run directly on throwaway files, exit 1 for the six escape shapes in the body (the column-0 key raises in `hb.Doc()`, before the guards, and stays a refusal); a scratch copy with the two fixes wrote every one of them but column 0, and a guard-stubbed run shows the empty stage (0 bytes) on `main`.
- **Accepted limitation**: `lease.sh` was read, not run.
- **Open calls**: none.
