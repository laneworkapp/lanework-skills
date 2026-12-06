---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:29:38Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:29:38Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written, Build after the bad-escape and lossy-shapes branch is on `main`**

- Body rewritten to counsel's ruling: the strict read in `read_double` (`ParseError`), `ask-key.py` digits matched whole, no guard in `lib.sh`. `work` label added.
- Checked on `main` at `6966f0a5`: every shape in the record reproduces through `read_double` and `compact_fm`; the heal run on a board with no board healer writes `"\u+041"` as `"A"` and dies in a traceback on `\uZZZZ`. `ask-key.py` reads `"\u41a<LF>"` and `"\x4<LF>"` as characters.
- Wrong in the first body: there is no `lib.sh` copy of the reader; the three loaders load `heal-board.py`.
- Orders: builds on one landing branch with the writer card, one run, cut after the bad-escape and lossy-shapes cards are on `main`.
- Out of scope, for the app's board: the board healer's identical line.
- Open calls: none.
