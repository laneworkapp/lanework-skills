---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:30:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T04:30:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Built: row 0, the scenario set, is on `main` at `9b808c5e`, and today's text passes all ten scenarios 3 of 3.**

- **Baseline**: 30 of 30 on sonnet, `skills/` at `e5aaa64a`, guide v130. The table is `tests/scenarios/BASELINE.md`.
- **The gate can fail**: with § Rulings given off the board removed from a scratch copy of `writing.md`, scenario 03 failed 3 of 3. Run with no agent, all ten fail.
- **Checks**: all mechanical, on file state of a throwaway board. One pass costs about $2.30 and 6 minutes.
- **Limit seen, unchanged**: scenarios 05 and 06 test rules the in-board guide also states, so a cut to the skills alone may leave them passing. Five rules have no scenario: re-read the thread before resuming, facts are the agent's job, a Recap click is no answer, the design-loop ruling, the datapoint read-back.
- **Not verified**: the run sandbox beyond two probes on macOS. Smoke was not run on this commit: it adds only `tests/scenarios/` and one `tests/scope.sh` row, and `scope.sh --check`, `check-refs.sh` and `check-sizes.sh` pass.
- **Next**: row 1, the guide floor, starts after the fixes now in flight on `lib.sh` land.
