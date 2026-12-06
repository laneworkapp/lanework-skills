---
schema: 1
kind: card
title: "Write the fold marker in agent records once the app folds comments"
order: 33792
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T16:47:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:12:26Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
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

- **Touches**:
  - `work/references/writing.md` § The record: the rule, in one place.
  - Templates that open a record: `work/templates/` `review-verdict.md`, `counsel-record.md`, `research-record.md`, `fixer-phase1-report.md`, `fixer-phase2-report.md`; `discovery/templates/` `record.md`, `ruling.md`; `plan/templates/resolution.md`.
  - `lanework/scripts/lib.sh`: one gate constant beside `ASK_KEY_ONLY_GUIDE`. `work/scripts/post-comment.sh`: drops the marker below the gate, refuses it in an ask.
  - `merge/scripts/lanework-merge.py`: the merge comment it writes.
  - The `docs/` page of each, and the guide stamp in repo `CLAUDE.md` when the gate version is known.
- **Check at post time**: with a marker, the text above it is one paragraph and states a conclusion, since it is all most readers see. Warn only.
- **Done when**: smoke cases for the marker in each template's filled example, for a marker refused in an ask, for a marker dropped on a board below the gate, and for the warning on a first line that is a heading or a list.

## Decided here

- **Short records fold past 80 words.** A guess, cheap to change: one number in `writing.md`. Revisit against real threads after the app folds.
- **The script drops the marker below the gate**, so templates carry it always and no agent reads a guide version.

## Risks

- The app's final marker or rules differ from the app card as filed. Held by: nothing is built until the guide names the marker, and the guide wins.
- An older app shows the marker's board unfolded. Harmless: an HTML comment renders as nothing.
- Readers stop opening folds, so a weak first line hides a finding. Held by: the post-time warning, and a REQUEST-CHANGES verdict keeps **Blocking** above the marker.

## Recommendation

Approve now, build when the app card ships. One commit for the rule, gate and script, one for the templates, one for the merge writer.
