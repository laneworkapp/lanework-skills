---
schema: 1
kind: comment
in-reply-to: ee66710b-7165-4fc1-bf0f-23e8db876e57
created:  {at: 2026-12-04T12:11:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:11:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Recommendation: B, commit all six files with the guides included. This replaces the earlier lean toward A.**

- **Why B**: the card exists to make a clean checkout match this machine. The merge test copies the guide as well as the validator, so A leaves that mismatch half open. B closes it.
- **Why the caution behind A no longer holds**: the guides were held out because they once carried a home path. Checked today: the on-disk guide carries none. Its only identifying strings are the mention handle and the app container name, and the guide already committed in the public repo carries both.
- **So B publishes nothing new**: only the newer guide text, which the app ships to every user's board anyway.
- **What B costs**: the commit is repeated when the app next rewrites the guide. Each repeat needs the same check for a home path before it is pushed.
- **Evidence**: a search of both copies for a home path, the handle and the container name. Committed copy: 0 home paths, handle and container present. On-disk copy: 0 home paths, handle and container present. The two twin files on disk are byte-identical.
