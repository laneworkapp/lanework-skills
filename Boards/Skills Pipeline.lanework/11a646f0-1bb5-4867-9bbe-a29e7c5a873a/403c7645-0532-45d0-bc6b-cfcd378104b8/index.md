---
schema: 1
kind: card
title: "Heal passes and the read disagree on a plain title with a space before a number sign"
order: 3072
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T05:17:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T05:17:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
A plain title that contains a space before a number sign is read three different ways by the scripts that touch it, and two of them point the reader in opposite directions.

## What is wrong

YAML reads ` #` in a plain value as the start of a comment, so `title: Proposed # gate` is the title `Proposed`. The scripts disagree about what to do with that.

- `skills/lanework/scripts/heal-board.py:1231` skips such a title with "title carries ` #`, which YAML reads as a comment: quote it by hand". Quoting would make the title `Proposed # gate`, which is a different title from the one the app shows.
- `skills/heal/scripts/heal-descriptors.py:323` reads the value as `Proposed` (a plain value ends at the first `#` that follows a blank) and fills the lane's body for that lane.
- `skills/lanework/scripts/read-board.sh` prints only `Proposed`, the same cut as the app, and drops the rest of the title without a note.

With a lane titled `Proposed # gate`, the data-repair pass and the descriptor pass of one heal dry run tell the reader two things at once: quote the title, and the lane `Proposed` needs a body.

A value that is only a comment shows a second split. For `title: # only`, `heal-board.py:1228` says the title reads as null (which is what YAML does), while `heal-descriptors.py` reads it as the text `# only`.

Neither reading is wrong against YAML. Together they point two ways.

## Proposal

- One reading across the three scripts: YAML's. `heal-descriptors.py` treats `title: # only` as null, as `heal-board.py` does.
- One message. When a plain title carries ` #`, the heal names it once, saying what the app shows (the part before the `#`) and that quoting by hand keeps the whole text. The descriptor pass names the lane by that same shown title.
- `read-board.sh` keeps printing what the app shows. It needs no change unless the heal grows a rule.
- Out of scope: a heal or lint rule that quotes such titles automatically. It changes what the app shows, so it is its own decision with its own card.

## Files

- `skills/lanework/scripts/heal-board.py`: the skip note at line 1231 and the null reading at 1228.
- `skills/heal/scripts/heal-descriptors.py`: `title()` at lines 312 to 323, and where the outside-the-set line names a lane.
- `skills/heal/references/descriptors.md`: one sentence on how a title is read, if the match rule mentions it.
- `tests/smoke.sh`: a dry-run case with `title: Proposed # gate` and one with `title: # only`.

## Verification

Smoke case on a throwaway board: a lane with a plain title carrying ` #`, then `--apply`. Both passes of one dry run must agree on the lane's name and give one instruction, and the title line stays byte-identical. The `title: # only` case must read as null in both scripts.

## Done when

- A dry run over a board with a title that carries ` #` gives one instruction for it, not two that conflict.
- `title: # only` reads the same in both scripts.
- No existing heal output changes for boards without such titles.

## Risks

- Reworded skip text may be matched by tests that grep it. Search `tests/` for the old wording first.
- This merges two follow-up notes: the disagreement between the heal passes, and the read-board note that a heal or lint rule could keep the text of such titles. The second part is left out of scope above and stays an open design thread on this card.

## Source

A note from the review of [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) and [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
