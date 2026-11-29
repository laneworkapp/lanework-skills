---
schema: 1
kind: comment
created:  {at: 2026-11-29T03:32:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:32:04Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Shaped and moved to Proposed: the bug is confirmed by measurement, and a trial fix cleared all eleven variants.**

- **Reproduced (measured)**: on throwaway repos, a plain file where a card folder is needed leaves the card split across two folders (exit 1, duplicate identity) or, in a stopped merge, kills the pass with a traceback. No text was lost in any variant.
- **Trial fix (measured, scratch copy only)**: 34 changed lines; every variant then reports and names the blocked file, a second run changes nothing, and 14 merge-case modes pass.
- **Not measured**: a symlink in the way; rebase and cherry-pick (same code path as the merge tried); the full smoke.
- **No open call for the owner**: the fix reuses the existing "both are kept" report and contract.
