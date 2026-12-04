---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:47:47Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:47:47Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaping record**: body rewritten to the board bar; recommendation Build, first in the same pass as the migrate fixes.

- **Checked**: `cat -A` on macOS prints `illegal option -- A` and the usage line; `cat -vet` prints `a^Ib$`. Grep: this is the only `cat -A` under `tests/`, `skills/` and `scripts/`, and it sits in `mg_check()` in the migrate section.
- **Wrong in the body**: the verification asked for a "throwaway copy of the fixtures", but `FX` is fixed to the repo's fixtures. Replaced by a permanent smoke case that corrupts a scratch copy of the migrated board and checks `mg_check`'s output.
- **Overlap**: none by fault; it should land before the two migrate cards so their fail-before runs print a diff. Smoke not run (a full run is in progress elsewhere).
