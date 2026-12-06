---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:38:48Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:38:48Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped as counsel ruled: build four items on one branch; `start-card.sh` is under Not covered.**

- **Decided**: no open calls. The body carries the proposal, files, red-first cases and done-when.
- **Corrected from the old body**: the `fm_title` trim cost is quadratic well before 81,000 characters, in both locales. Folded titles are read one line at a time in `read-board.sh` only on its fallback. The citation fault is a missing decode, then one correct escape. Only one test bound is concerned.
- **Evidence** (scratch board): `frontier.sh` printed a folded title's first line only; `card_ref` gave `A\\\\B` for `cite-as: "A\\B"`; `read-board.sh` with no `bash` on PATH exited 1 with `FileNotFoundError`. Trim timings are counsel's, not rerun.
- **Detail for the builder**: the tab case in `frontier.sh` needs a literal tab. An escaped `\t` is already decoded to a space there.
- **Order**: branch after the five fixes in flight merge.
