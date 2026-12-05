---
schema: 1
kind: card
title: "Write the fold marker in agent records once the app folds comments"
order: 15360
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:47:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:47:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Once the app folds a comment at `<!-- fold -->`, the skills write the marker, so a thread shows one line per agent record.

- **App side**: [Fold a comment at a marker the author places, showing only what is above it](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/6f471b0e-804f-4d25-a578-d0c79d12ca53), on the app board. Blocked until that ships and the in-board guide names the marker. The guide version it lands in becomes the gate.
- **Rule** (`work/references/writing.md` § The record): the first line is the conclusion, then the marker, then the rest. Below the gate version: no marker.

## Where the marker goes

| record | marker |
|---|---|
| review verdict, counsel record | always, after the first line |
| evidence, built, closing, research records, merge comments | always, after the first line |
| plan, start note, ruling record, reply to the owner | only when the body runs past about 80 words |
| ask | never |

- **Touches**: `work/references/writing.md`; the templates under `work/templates/` and `discovery/templates/` that open a record; `work/scripts/post-comment.sh` (refuse a marker in an ask); the merge driver's comment writer; `docs/` pages for each.
- **Check at post time**: with a marker, the text above it is one paragraph and states a conclusion, since it is all most readers see. Warn only.
- **Done when**: smoke cases for the marker written by each template's filled example, for a marker refused in an ask, and for no marker on a board below the gate.

## Open calls

- The 80-word line for short records is a guess. Settle it against real threads once the app folds.
