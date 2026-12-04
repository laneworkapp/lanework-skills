---
schema: 1
kind: card
title: "The committed board validator has no ask rules, so the merge test cannot fail on ask shape"
order: 5120
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T06:07:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T06:07:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The board validator copy that the merge test uses has no rules for the `ask` key, so the test's "board validates" check cannot fail on a malformed question.

## What is wrong

`tests/merge-case.sh` copies the board's validator (`Boards/Skills Pipeline.lanework/.schema/bin/lanework-validate.py`) and, after each merge, requires the merged board to validate (lines 101, 205). The copy committed in this repo has no `ask-` rules: a search of the committed file finds none, while the newer copy in the working tree has them. Against the committed one, a malformed `ask` (a numeric `for`, a bare `Yes` label, a label with a colon) passed with 0 failures. The newer validator caught all three.

So the question rows in `tests/merge-case.sh` check that the earlier key is quoted, but the check that the merged board stays valid cannot catch a bad `ask` shape. The merge code keeps one side's key byte for byte, so this is a gap in the instrument, not a defect in the merge.

## Proposal

Commit the board's `.schema` upgrade (validator, healer and schema files) that carries the ask rules. No change to the test is needed. This card closes when that commit lands.

## Files

- `Boards/Skills Pipeline.lanework/.schema/bin/lanework-validate.py` and the other app-written `.schema` files.
- `tests/merge-case.sh`: unchanged; a control case with a malformed `ask` could be added once the validator knows the rules.

## Verification

Run the merge case with a deliberately malformed `ask` on one side's comment, and see the validator report an `ask-` fault with the upgraded copy.

## Done when

- The committed validator has the ask rules.
- The merge test's validation step fails on a malformed `ask` in a control run.

## Risks

- The `.schema` upgrade is app-written and touches other files. Commit it as its own board commit, apart from skill changes.

## Source

A note from the review of [The board merge drops one side's ask without a trace](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f).
