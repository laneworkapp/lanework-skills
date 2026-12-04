---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:07Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:07:07Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Shaped to the bar; recommendation Build, narrowed.
Checked: on a throwaway pipeline board, heal-board.py skips both ` #` and `# only` titles; heal-descriptors.py reads Proposed from the first and the text "# only" from the second (named outside the set); read-board prints Proposed and "# only". The skip wording is identical in the board's lanework-heal.py and the smoke heal_pair cases compare both dry runs, so it cannot change here.
Changed: scope is heal-descriptors.py only (null for a leading #, one info line for a ` #` title); the card's claim that read-board needs no change is wrong for `# only` and is recorded as left alone because that board fails the validator.
Overlap: cf082d44 strips a trailing comment in bash readers only and does not say what a value that is only a comment reads as; no fold.
