---
schema: 1
kind: comment
created:  {at: 2026-12-01T05:44:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T05:44:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: `Boards/` is the preferred board folder, merged to `main` at `aba70261` and pushed.**

- **Result (measured)**: `finding.md` lists and searches `Boards/` first, then `Lanework/`, then the legacy folder; a new board goes to the first folder that exists, else `Boards/`; the legacy offer renames to `Boards/`. The reviewer ran the find loop in bash and zsh on scratch repos with boards under both folders, one folder and none: `Boards/` first every time.
- **Review**: one round, approved. No other file under `skills/` names a preferred folder.
- **Added after review**: a `static` check that `finding.md` sends a new board to `Boards/`; it fails when the line is changed back.
- **Gate (measured)**: full smoke on merged `main` together with [60c0cfae](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/60c0cfae-ec71-42b2-aed4-16bc0d17a8a4), 32 sections in 6 groups, every group exit 0: 62, 115, 84, 131, 67 and 17 passed.
- **Out of order**: the two commits of this card reached the remote `main` before the full smoke finished, carried by a board push. The smoke then passed on the same tree.
- **Not released**: rides the next release, the owner call.
- **Changelog**: Boards are now kept in a Boards folder by default; Lanework and older Pitlane folders are still found.
