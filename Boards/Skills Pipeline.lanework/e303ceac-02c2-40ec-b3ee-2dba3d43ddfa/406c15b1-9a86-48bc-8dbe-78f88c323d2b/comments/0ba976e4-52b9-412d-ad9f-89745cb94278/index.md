---
schema: 1
kind: comment
created:  {at: 2026-11-30T13:06:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-30T13:06:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: new pipeline boards get the eight lane icons and tints of this board, merged to `main` at `8f540ffc` and pushed.**

- **Result (measured)**: a pipeline board founded by `found-board.sh` has the eight icon lines of the card table, each compared whole by the smoke, Done as `{glyph: checkmark.circle, color: "#FFFFFFD8"}`. Design loop, datapoint, discovery and plan boards found as before.
- **Review**: one round, approved. The reviewer founded boards from `main` and from the branch: 24 lanes of the other four kinds identical, the 8 pipeline lanes differing in the icon lines only; parsed values equal the real lanes of this board.
- **Gate (measured)**: full smoke on merged `main`, 32 sections in 6 groups, every group exit 0: 62, 115, 84, 131, 67 and 17 passed.
- **Different from the card**: the `writes.md` line names the pipeline lane template, since the plan and discovery lane templates stay untinted.
- **Worth knowing**: the validator does not catch a mistyped icon colour, which only loses its tint. The whole-line smoke compare is what holds the Done hex.
- **Not released**: rides the next release, the owner call.
- **Changelog**: New pipeline boards now start with coloured lane icons.
