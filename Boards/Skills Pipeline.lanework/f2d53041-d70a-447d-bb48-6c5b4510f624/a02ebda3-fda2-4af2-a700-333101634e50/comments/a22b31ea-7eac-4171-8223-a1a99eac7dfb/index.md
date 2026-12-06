---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:31:22Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:31:22Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: Build. Five scripts, with every carry-on stderr line named in the body, and the card retitled to match.**

- **Worse than filed** (measured): in `commit-board.sh` a failed write leaves the lock behind. On a rejected push the commit also stays on the branch, unpushed.
- **Added by the counsel rule**: the EXIT-trap lines, the restore-failure lines, both `sed` fallbacks, and the release-failed line in `resolve-ticket.sh`. No "Back if" condition fired.
- **Prototype** (scratch copy, `commit-board.sh` only): every case run against the original passed once routed. With stderr open, the saved-entries block was not compared byte for byte.
- **Not run**: `resolve-ticket.sh`, `file-question.sh`, the two `interrupted` lines, the index-sync warning and the waiting-on-lock line. Those rest on reading the code.
- **Incident**: a setup script of mine ran git in the real repo and pushed four stray commits to `main`, adding a root file `f`. Reported to the session. Settle that before a build branch is cut.
- **Lease**: checked by reading the card's claim, not by the script's own check, which can run git.
- **Labels still to add**: `plan`, `discovery`, `lanework`.
