---
schema: 1
kind: comment
created:  {at: 2026-12-02T11:00:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T11:00:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 1 is on branch `guide-v128`, commit `28a1a1cf`, not merged.

- **Differences, v127 to v128** (app commit `d196db405`), all one rule: a question with two or more options draws answer buttons with a leading handle or without.
  1. New Mentions paragraph: buttons draw on two or more option lines when the comment reads as a question (a `?` on line 1, a leading handle, or an `Options:` line). Leave the handle off only on a v128 board or later.
  2. The `@anyone` paragraph no longer says the handle draws the buttons.
  3. The `waiting` paragraph says a `for` list tells who the ask is for, not that it draws buttons.
  4. The ask template notes the leading handle is optional.
  5. The version marker.
- **Skills**: no file changed. They already carry this rule from the earlier handle-free card (the gate in `lanework/scripts/lib.sh`, `lint-ask.sh`, `post-ask.sh`, `work/references/writing.md`).
- **Changed**: the stamp in the repo `CLAUDE.md` is v128. The fixtures note records the re-copy: nothing replaced, the history since v127 holds only owner comments and one mixed commit of owner moves, all shapes already covered.
- **Healer**: still v9 on the board, nothing to port.
- **Evidence**: `smoke: 34 passed (sections: static, merge, versions, headers, release_gate)`.
- **Not run**: the release dry-run, because it starts a full smoke run. The lead runs it after the merge.

Next: an independent review.
