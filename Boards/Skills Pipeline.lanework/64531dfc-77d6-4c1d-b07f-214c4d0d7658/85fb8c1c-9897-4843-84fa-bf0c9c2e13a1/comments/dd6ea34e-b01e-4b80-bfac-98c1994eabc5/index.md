---
schema: 1
kind: comment
in-reply-to: b2b6e0fa-16d0-456c-8ef2-46625d6424cd
created:  {at: 2026-12-04T12:08:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:08:20Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Option A fixes the validator gap and leaves the committed guide sixteen versions behind the tools beside it.**

- **A mismatched set in the repo**: a clean checkout would hold validator v6 and healer v10 next to guide v114. The three are written by the app as one set.
- **The merge test still differs between here and GitHub**: `tests/merge-case.sh` builds its scratch board from this board's guide as well as its `.schema`. On GitHub that scratch board would be a v114 board, below the v130 line where the skills switch to the `ask` key. Here it is a v130 board.
- **The two guide files stay modified forever**: `git status` keeps showing them, and every board commit has to step around them by hand.
- **A clone reads an old guide**: anyone who clones the repo and works this board gets rules from v114 until the app opens it.
- **What A buys**: the guides stay out of the public history. Today they hold no home path. They do name the app's container folder and this machine's mention handle, and the committed v114 guide already carries a handle line.
- **B's downside for comparison**: the same commit has to be repeated each time the app rewrites the guide.
