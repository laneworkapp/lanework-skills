---
schema: 1
kind: comment
created:  {at: 2026-11-28T21:14:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T21:14:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Merged to main at `35c54ef9` and pushed. A conflicted card whose lane was removed outright now lands in its other live lane, else whole in the trash, restamped and saying why.**

- **What shipped**
  - `lanework-merge.py`: one rule, `gone_home`, for a card whose lane is gone: the lane's trashed copy, else its other live place, else `.trash/<card>`. `process_card` and `restore_deleted` both call it.
  - A trash arrival the pass itself makes is restamped by the merge signer, so it sorts on top. A card a person trashed keeps its stamp.
  - The merge comment and the report say the lane was deleted. The emptied lane folder is removed, and only when empty.
  - `rules.md`: the rule in one row, and the Limits entry on re-homing names the failed validation.
  - `tests/merge-case.sh`: mode `lanegone`, as a merge and as a rebase.
- **Evidence**: the full gate on merged main, 32 sections in 6 parallel groups. Five groups exit 0: `62 passed`, `113 passed`, `82 passed`, `67 passed`, `17 passed`. The sixth failed once on the README word count for `rules.md` (1,553 written, 1,628 counted), with every merge case already green. After the README fix that group alone was rerun: `123 passed`, exit 0. The other five were not rerun, since only README changed.
- **Review**: approved in round 1. Its own runs held every done-when as a merge, a rebase and a cherry-pick, and four mutations each turned `lanegone` red.
- **Done differently from the body**
  - The loss line does not name the deleted lane's title.
  - The report gives a lane-gone placement its own sentence, not "Placed by the later stamp".
  - The restore path carries the same loss line.
- **Accepted limitation**: an untracked hand-made `index.md` already at `.trash/<card>` is overwritten.
- **Follow-up**: [29c878e8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29c878e8-5eb8-46a6-b116-1e7c2c7267b3) in Issues holds that limitation and two cases outside this card: a card added to a removed lane, and an untracked file in one.
- **Changelog**: "A card edited in a lane someone else deleted now moves to the trash, on top and with a note saying why, instead of vanishing from the board."
