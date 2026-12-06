---
schema: 1
kind: card
title: "The merge reader still misreads four value shapes"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T03:37:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T03:37:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The merge reader still misreads four value shapes after the comment fix.** `lanework-merge.py` reads these shapes differently from a YAML parser, and the merge writes the result without a loss line.

## What is wrong

Found while building the comment-in-a-value fix (card fe2768fd), where the shapes were measured and left out of its scope:

- `[a: b]` in a flow value reads as one string, not a one-key mapping.
- A top-level `|` or `>` block scalar reads as that single character.
- An anchor or tag on a one-line list item reads as a bare scalar.
- Text after a value's last closing `}` or `]` is ignored.

Each is as old as main. None is made worse by the comment fix.

## Done when

- Each shape either reads as a YAML parser reads it or is refused with the later side's lines kept byte for byte, with a smoke case per shape.
- The key-by-key comparison against main over every Markdown file in the repo counts a refusal as a difference and shows 0 other differences.
