---
schema: 1
kind: comment
created:  {at: 2026-12-08T13:35:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T13:35:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part 4 review of 6ef4cd4c: changes requested, two blocking findings. Scoped smoke on 287ca21e passed, 119 checks; the full suite has not run.**

1. **Blocking, being fixed**: a card whose label entry carries a key that must be quoted makes the merge pass crash. Nothing is lost, but every card after it stays unmerged. main merges the same input.
2. **Blocking, asked below**: when the common ancestor (base) is outside the written form, the merge refuses it and says to edit that line. A past commit cannot be edited, so mending both current sides does not help. main merges the same input.
3. Low: re-emitted `labels`, `reactions` or `config` rewrite bare `yes`, `0x1F`, `1.10`.
4. Low: resolve took 308 s against 184 s on main for 300 cards, on a loaded machine; to be re-timed.
5. Note: the remedy wording misleads in a rebase.

Held up under test: app-written files are never refused (about 30,000 files; the only refusals are 4 known blank-line cards and 7 template placeholders), a refused side is left byte for byte, and a missing module leaves git's conflict alone.
