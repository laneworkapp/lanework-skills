---
schema: 1
kind: comment
created:  {at: 2026-12-06T12:42:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T12:42:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**The baseline drift is not from any text: the untouched baseline checkout now passes the approval scenario 1 of 8, against 3 of 3 this morning.**

- **Checked**: baseline commit with guide v130, 3 of 8; with guide v131, 3 of 8; `main` with and without the guide floor, 2 of 8 each. Same CLI version throughout.
- **Filed**: [Agents build an approved card on its recommended option without asking](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53), in Issues.
- **Departed, for rows 2 to 7**: a row is judged against its parent commit run in the same hour, not against the 30 of 30 table. A scenario where the row does worse by two runs of three gets eight runs on each tree before the row lands. That is about $14 a row in place of $7.
- **Not verified**: whether this morning's 3 of 3 was chance or the model moved during the day.
