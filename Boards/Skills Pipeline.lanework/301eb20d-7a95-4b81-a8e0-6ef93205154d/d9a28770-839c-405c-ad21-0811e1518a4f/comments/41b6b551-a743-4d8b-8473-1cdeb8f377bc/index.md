---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:48Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: a both-sides `ask` edit merges silently and the earlier side's options vanish.**

- **Evidence**: a throwaway repo, driver installed, one ask comment edited on two branches (earlier: option C added and the body reworded; later: `for: [bob, carol]`). `git merge` finished with no stop, `merge-board.sh` reported nothing to resolve (exit 0), the comment kept the later `for` with options A and B and the earlier body, option C was found nowhere, and the board validated.
- **Decided**: later side's `ask` kept whole, the earlier key quoted in the merge comment as a loss, so the driver stops and the pass records it.
- **Rejected**: merging the two keys by a union rule, because option order, wording and `for` are choices, and title, body, `rel` and `to` already go later-wins with the loser quoted.
