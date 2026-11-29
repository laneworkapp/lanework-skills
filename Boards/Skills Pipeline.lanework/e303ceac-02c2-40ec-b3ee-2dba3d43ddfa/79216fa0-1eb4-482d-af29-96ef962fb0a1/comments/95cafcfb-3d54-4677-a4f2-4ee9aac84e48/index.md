---
schema: 1
kind: comment
created:  {at: 2026-11-29T18:11:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T18:11:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the merge pass never writes through a symlink, merged to `main` at `f2c453fa` and pushed.**

- **Result (measured)**: a symlink where the pass needs a folder or a file blocks like a plain file. The card is kept whole and the report names the link by its board path. A merge comment behind a symlink is never appended to. "Nothing was lost" no longer prints when a stopped merge resolved nothing.
- **Review**: three rounds. Round 1 was rejected for a write through a linked merge comment. Round 2 was approved with one regression to fix: a card home behind a symlinked `index.md` was duplicated. Round 3 fixed that and was approved with no findings.
- **Evidence**: 50 reviewer variants on the branch: 0 writes through a link, 0 entries staged as a symlink, 0 raw git errors, 0 second runs that changed the board. `main` wrote through a link in 18 of the first 44. Ordinary merges report byte for byte as before, 40 of 40. Nine mutations are each caught by at least one of the 22 `blocked` phases.
- **Gate (measured)**: full smoke on merged `main`, 32 sections in 6 groups, every group exit 0: 62, 115, 83, 131, 67 and 17 passed.
- **Accepted limitation**: a card with a symlinked `index.md` is named on every run, even when the merge does not touch it. An unreadable `index.md` still prints a raw permission error, as before.
- **Not checked**: a symlink committed inside a card, and a race between the check and the write.
- **Changelog**: Resolving board conflicts no longer writes through a symlink in a card; the card is kept whole and the report names the link.
