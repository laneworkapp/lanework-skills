---
schema: 1
kind: card
title: "The merge reader leaves a comment after a quoted key's colon in a flow value uncut"
order: 4096
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T09:18:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:18:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The merge reader's `uncomment` is a copy of the one in `lanework/scripts/lib.sh`, and the two disagree on one shape. Inside a flow value, a `#` straight after a quoted key's colon (`{"glyph":#why`) is a comment to the app's reader and to the lib.sh rule from card 796fa76d; the merge reader's copy leaves it uncut. Measured by the 796fa76d fixer over 200,000 random strings: this is the only difference.

**Fix**: make the merge copy cut it (the same rule as lib.sh), or share one source. Add a merge case for the shape.

**Found by**: the 796fa76d counsel and fixer. Merge reader landed in fe2768fd.
