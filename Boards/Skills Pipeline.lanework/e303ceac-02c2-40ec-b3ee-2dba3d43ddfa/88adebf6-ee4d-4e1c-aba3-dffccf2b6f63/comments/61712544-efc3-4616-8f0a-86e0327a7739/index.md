---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:04:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:04:30Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: smoke cases first, then the no-stamp reading in lib.sh, then writing.md**

- **Order**: build this card first, then f10fb7cd on the same branch; one commit each.
- **Tests**: in `sec_lint_ask`, flip the gate case (`key_only_asks` no stamp true), the `ask_handle` case (no stamp `anyone`, exit 0) and the lint-ask below-gate loop (drop the no-stamp board); add a post-ask case on a `found-board.sh` board and a file-question case on a `found-discovery-board.sh` board. Run `--only lint_ask` before the fix for FAIL-BEFORE.
- **Fix**: `key_only_asks` and `ask_handle` test an empty stamp before the version compare; comments say no stamp reads as current. `cite_enabled` and `relations_enabled` untouched.
- **Docs**: `work/references/writing.md` § The ask, Older boards.
- **Gate**: scoped sections only, including every section that posts asks or comments.
