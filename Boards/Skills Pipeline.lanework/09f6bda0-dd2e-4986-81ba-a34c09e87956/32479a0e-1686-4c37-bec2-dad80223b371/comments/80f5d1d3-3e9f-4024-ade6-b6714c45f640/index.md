---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:29:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:29:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: this card delivers an inventory and changes no script: every literal in `skills/**/scripts` that names something a board is free to rename, with what each script does when the name is gone.**

- **Approach**: scope follows the ruling on this thread. In = a literal the guide and `.schema/` do not define: lane titles (the bulk), label kinds and values that are a skill's own (`record`, `status`, ADR, PDR), instruction-sheet anchors (`- **Two human gates**`), record markers matched in comment bodies (START, Lease lost). Out = frontmatter keys, file and folder names, stamps, version lines, the `priority` kind, anything else the guide states. One row per literal: file and line, what it names, where the value comes from (inline, a `lib.sh` constant, a template or `board-kinds.md` table read at run time), and the result on a board that renamed it (refuses with a message, skips silently, acts wrongly). The last column is the point: it separates a stated contract from a trap.
- **Not**: no fixes here. Whether lane titles stay the contract or boards declare lane roles is a direction, and it is judged with the table in hand. Not the board's own healer either: it is the app's, and it and `heal-board.py` carry no lane title (grepped). Not `tests/` or `docs/`.
- **Split and order**: one worker. Shaping writes scope, columns and done-when into the body; the build fills the table, attached to the closing record, then files follow-ups: one Issues card per row that skips silently or acts wrongly, and one Ideas card for the direction (titles as contract, kept in one place and documented, against board-declared roles). No dependency on the fixes now in worktrees: read `main` as it stands, and name the commit read.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: the closing record carries the grep commands that produced the rows, so a second run reproduces the count. Spot rows that must appear: `[Dd]one` and `Approved` inline in `watch/scripts/arm-pass.sh`, `Approved` and `Frontier` in `work/scripts/start-card.sh`, `WORKING_LANES` in `lanework/scripts/lib.sh`, `OLD_BODIES` keyed by title in `heal/scripts/heal-descriptors.py`, the lane titles in the `plan` and `discovery` scripts. Each result column entry is read from the code or run on a scratch board, and says which.
- **Open calls**: none
- **Back if**: a row cannot be placed in or out by the ruling; a row's result is destructive (a write to the wrong lane or card); the worker starts editing a script.
