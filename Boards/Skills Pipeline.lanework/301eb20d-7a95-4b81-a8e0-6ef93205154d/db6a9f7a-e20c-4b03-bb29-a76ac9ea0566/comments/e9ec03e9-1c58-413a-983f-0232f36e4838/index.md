---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:09:47Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:09:47Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: the five lossy shapes are real and wider than the card named; recommend Build, as the second part of one branch with the bad-escape card.**

- **Decided**: three widenings of `hide_unread` as counsel ruled (test 4 gains `-` and `?`, a new test 6 for a tab in a line's leading blanks, a new test 7 for a blank line inside a scalar and a flow-mapping key over a line). A blank-line probe is suggested in the body, not required.
- **Differs from the earlier records**: a one-line flow on the key's own line (`[- x, y]`, `[? a, b]`) is left as written, so the red cases use block, wrapped, nested or over-long forms. A blank line inside a quoted scalar in a block, and a tab on a later list line, are already left. `hkey` in the smoke block stops at a blank line, so the blank-line cases need another reader.
- **Evidence**: `compact_fm` run directly on throwaway files, each shape checked against libyaml 0.2.5: nested dash, `?`, tab (list and mapping, any line), blank in a plain, quoted-flow and flow-key scalar, stray flow key rewritten with a changed or newly valid read; every pin in the body left alone. A scratch prototype of the three tests over 24000 generated documents: 3754 rewritten on `main` with a changed read, all hidden, 0 false hides, 494 accepted tab hides. Not the proof run.
- **Accepted limitation**: `lease.sh` was read, not run; the board runs of the build do that.
- **Overlap**: no live branch edits `lib.sh` between `frontmatter_of` and `union_labels`; the Active cut-the-text card touches `lib.sh` comments and `smoke.sh`, so rebase before the full run.
- **Open calls**: none.
