---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:41:32Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:41:32Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped to the bar as the counsel record has it; the wrong sentence reproduces on main.**

- **Checked**: the `ask` branch of `merge_doc`, the two ask assertions and both `OURS` lines in `tests/merge-case.sh`, `rules.md`, `docs/scripts/merge.md`.
- **Measured** (scratch repo): ours edits the `ask`, theirs removes it later; the merge comment says `kept the later ask`.
- **Decided**: `docs/scripts/merge.md` stays as it is; its ask paragraph reads true with the new sentence.
- **Open calls**: none.
