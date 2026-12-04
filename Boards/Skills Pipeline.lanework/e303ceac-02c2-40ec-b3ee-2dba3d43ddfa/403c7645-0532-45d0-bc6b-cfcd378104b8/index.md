---
schema: 1
kind: card
title: "Heal passes and the read disagree on a plain title with a space before a number sign"
order: 173056
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T05:17:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:18:13Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The heal's descriptor pass reads a plain lane title with a space before a number sign, and a title that is only a comment, the way YAML does, and says what it read, so it no longer sits beside the data-repair pass's "quote it by hand" with no word of how the two fit.

## What is wrong

YAML reads ` #` in a plain value as the start of a comment, so `title: Proposed # gate` is the title `Proposed`. Measured on a throwaway pipeline board with Proposed written that way and a lane written `title: # only`; both pass `lanework-validate.py` except the null title:

- `heal-board.py`, rule H01 in `heal_title`: `skip <lane>: title carries ` #`, which YAML reads as a comment: quote it by hand`, and for the `# only` lane `skip ...: title reads as null: write its text by hand`.
- `heal-descriptors.py`, `Document.title`: reads `Proposed` from the first (a plain value ends at the first `#` that follows a blank), prints `lane Proposed: fill-body`, and fills the body. For `title: # only` it returns the text `# only`, so the dry run prints `lanes outside the set, left as written: # only` where the other pass says the title is null.
- `read-board.sh` prints `Proposed` for the first, the same cut. For `title: # only` it prints `# only`, not what YAML or the other pass reads: the parser gives null, so `title_of` falls to its `fm_value` line read. The card's earlier claim that read-board shows what the app shows holds only for the first case.

One dry run of `/heal` shows both lists, so the owner sees "quote it" and "lane Proposed needs a body" for the same lane. Quoting would give the title `Proposed # gate`, which is not a lane of the set, so the instruction the first pass gives would break the match the second pass makes. That the app reads the ` #` as a comment is YAML's rule and what HEAL.md H01 states ("YAML reads the rest as a comment"); the app's Swift source is not here, so it could not be confirmed past that.

## Proposal

- The skip wording in `heal-board.py` stays as it is. It is a byte-for-byte port of the board's own healer (`.schema/bin/lanework-heal.py`, same strings), and the smoke `heal_pair` cases compare both dry runs line by line, so rewording one side breaks the match with the app's healer, which this repo cannot change. Reword it upstream if the owner wants it reworded.
- `heal-descriptors.py`:
  - `Document.title` returns None for a value that starts with `#` (YAML null), as `heal_title` reads it. Such a lane then drops out like any lane with no title, instead of being named "outside the set".
  - When a lane's plain title carries ` #`, the dry run adds one info line naming what it read and what quoting would do, for example `lane Proposed: title carries a # comment: read as "Proposed"; quoting it by hand would make the title "Proposed # gate", outside the lane set`. An info line is not a change, so the digest and `--apply` are unchanged.
- `read-board.sh` is not changed: a null title is not a valid board (the validator refuses it) and the heal's own skip tells the owner to write the text by hand.
- Out of scope, as the card said: a rule that quotes such titles automatically. It changes what the app shows, so it needs its own decision.

## Files

- `skills/heal/scripts/heal-descriptors.py`: `Document.title` (null for a leading `#`), the lane loop in `find_changes` (the info line).
- `tests/smoke.sh`: two cases in `sec_lane_actors`, next to the trailing-comment loop that already holds the `plain` case.

No change to `skills/heal/references/descriptors.md`: it says only that a depth-1 folder with a title is a lane, so the README word counts stay.

## Verification

Smoke section `lane_actors`, throwaway board founded from the pipeline templates:

- Proposed written `title: Proposed # gate`, body emptied: the dry run prints the `lane Proposed: fill-body` line (as today), the one info line above, and the title line is byte-identical after `--apply`. Before the fix the info line is absent, so the case fails.
- An extra lane `title: # only`: the dry run's "outside the set" line does not name it. Before the fix it names `# only`, so the case fails there. This board does not validate, so the case does not call `validate`.
- The existing `quoted`, `plain` and `order` cases and every other heal case pass unchanged, including the `heal_pair` cases (heal-board.py was not touched).

## Done when

- A dry run over a board with a plain title carrying ` #` says what the descriptor pass read and what quoting does, once.
- `title: # only` reads as null in `heal-descriptors.py`, as in `heal-board.py`.
- `heal-board.py` is byte-identical, and no heal output changes for a board without such titles.

## Risks

- No test greps the skip wording: a search of `tests/`, `skills/` and the board's `.schema/` finds the `title carries` text only in `heal-board.py` and the board's `lanework-heal.py`, and neither is changed.
- An extra info line shifts the output of a dry run that carries such a title; no existing case writes one outside the `plain` case, which only greps for its `fill-body` line.
- The done-when of the earlier draft ("one instruction, not two") cannot be met in this repo while the skip text must match the board's healer; the narrower reading above is what can be built.

## Recommendation

Build, narrowed: fix the descriptor pass's reading of a leading `#` and say what it read, leave the data-repair wording to the board's healer.

## Source

A note from the review of [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) and [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
