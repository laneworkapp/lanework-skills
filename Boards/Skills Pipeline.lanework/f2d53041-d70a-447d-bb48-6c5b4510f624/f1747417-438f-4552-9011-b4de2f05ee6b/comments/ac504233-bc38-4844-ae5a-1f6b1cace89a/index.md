---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:43:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:43:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `watch-boards.sh` gains a `--check` run that makes every refusal and exits 0, and arming calls it before the arming pass.**

- **Approach**: `--check` with the Monitor's own arguments runs the checks already in the script (usage, the skills root, each board path, duplicate folder names, `fswatch`), then exits 0 before the first snapshot. It writes nothing and watches nothing. `arming.md` runs it after § Boards and before § Arming pass. Exit 2 → the message goes to the user, no arming pass, nothing armed. One copy of the checks, and all five stop the watch before a board write, not only the missing `fswatch`.
- **Not**: a `command -v fswatch` line in `arming.md`. It covers one refusal of five and puts the script's check in a second place. Not moving § Monitor above the arming pass either: events would arrive while the pass is still classifying.
- **Split and order**: one worker. Files: `skills/watch/scripts/watch-boards.sh` (flag, header), `skills/watch/references/arming.md`, `docs/scripts/watch.md` (flag row, exit 0 row), `docs/skills/watch.md` step order, `tests/smoke.sh`. No dependence on the five fixes in build: none touches these files beyond other hunks of `tests/smoke.sh`. [The braces section](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858) may change which sections a `watch-boards.sh` change selects: either order.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: new smoke cases beside the existing no-`fswatch` case: `--check` with no `fswatch` on PATH exits 2 with the same message; with it, exit 0, no state file written, no process left; a path that is not a board exits 2. The run without `--check` behaves as before.
- **Open calls**: none
- **Back if**: a check cannot run without the state file or a snapshot; the build needs the Monitor command line in `arming.md` to change.
