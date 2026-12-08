---
schema: 1
kind: comment
created:  {at: 2026-12-08T06:40:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T06:40:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Merged: the speed fix** (`98913065`, pushed). Full suite on the branch: 701 passed. GitHub's run of the earlier merge `cd06a740` passed in 1h40m.

CPU ms per command, before the shared reader / `main` / now: lease stake 475/711/468, lease list 843/1582/106, start-card 3463/4426/2213, post-comment 461/755/472, post-ask 1209/1819/1351. The last two and the four lints were measured before the last fix, which adds one start where a body file is checked.

- Review found one hole, fixed before merge: a `grep` shortcut in the input check could pass a non-UTF-8 body. The shortcut for files is gone.
- Accepted: `lease.sh list` under `2>&1` now prints its `unread` lines before the rows.
- Not built: a cache of compiled code. It needs binaries in the repo or loads code from outside the skills folder.

Left on this card: parts 3 and 4, and the final static check.
