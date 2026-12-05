---
schema: 1
kind: comment
created:  {at: 2026-12-04T22:49:09Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:49:09Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Plan (fixer, branch `card/read-last`)**

- **Order**: smoke cases first in `sec_arm_pass` (one block after the fm_title locale case), run against the unchanged source for FAIL-BEFORE; then the change.
- **Change**: `read-board.sh` `parsed` via `Doc.last`, `raw` from the last span; `lib.sh` new `fm_last`, `fm_title` keeps the last `title:` (a folded last title whole); `arm-pass.sh` three `order` reads via `fm_last`.
- **Decision**: the fixture's folded title is unquoted (a quoted scalar over two lines fails the validator).
