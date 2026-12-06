---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:46:51Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:46:51Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped, recommend Build: `watch-boards.sh --check` makes the start refusals, and `arming.md` runs it before the arming pass.**

- **Decided**: `--check` is the first argument, ahead of `--skills`. The check runs once per Monitor, because one run over boards sharing a folder name would refuse a watch that two Monitors serve.
- **Added to the counsel record**: the existing usage case in `sec_watch` greps `usage: watch-boards.sh \[--skills` and breaks with the new usage line. `README.md` § Sizes also changes, since `arming.md` grows.
- **Evidence**: throwaway boards, `fswatch` off `PATH`: the plain run exits 2 with `needs fswatch`; two same-named boards exit 2; `--check <state> <board>` exits 2 with `not a board` naming the state path. No state file after any of the three. No smoke run and no `tests/scope.sh` run.
- **Open calls**: none.
