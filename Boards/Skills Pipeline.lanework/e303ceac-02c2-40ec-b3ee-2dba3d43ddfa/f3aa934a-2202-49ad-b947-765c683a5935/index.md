---
schema: 1
kind: card
title: "The merge comment for a lost question reads oddly, names no stamps, and equal stamps are unruled"
order: 186368
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T06:07:36Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The merge comment for a lost question reads like its sibling lines and names both edits' stamps, and the merge rules say that on equal stamps ours keeps the key.

## What is wrong

Two gaps around how the merge records an `ask` that lost, both checked against main.

- **The wording.** In `merge_doc` of `skills/merge/scripts/lanework-merge.py` the loss line for a comment's `ask` is `The ask: kept the later key; the earlier is below.` The body-loss line beside it is built as `The comment: kept the later edit (<kept stamp>); the earlier (<lost stamp>) is below.`, and the code that numbers the comment (`noun.capitalize()`, the short id) strips the leading `The comment: `. The ask line does not start that way, so it is not stripped and the comment reads `Comment 3225a00f: The ask: kept the later key; the earlier is below.`: a capital after the colon, a second label, and no stamps. When only the `ask` differs, a reader cannot tell whose edit the quoted key was.
- **The tie.** `skills/merge/references/rules.md`, the row for a comment's `ask`, says the later `modified` wins and is silent on equal stamps. The tie rule is stated in the intro's State bullet (`Equal stamps → ours`), which lists lane, `order`, priority, `waiting` and trash, not `ask`; the `reactions` row repeats it for itself. `later()` in `lanework-merge.py` returns `ours` unless theirs is strictly later, so on equal stamps ours stays in place and theirs is the key quoted as "the earlier".

Repro on a throwaway repo, as `tests/merge-case.sh` builds it: the AK card, both sides edit the `ask` of its comment with the same `modified` (give both sides `TA`), merge. Ours' key stays, theirs is in the merge comment under `Comment <id>: The ask: kept the later key; the earlier is below.`, with equal stamps nowhere in sight.

## Proposal

- Build the line like its sibling: `The comment: kept the later ask (<kept stamp>); the earlier (<lost stamp>) is below.`, both stamps from `stamp_desc` of the two sides' entries. After the existing strip it reads `Comment 3225a00f: kept the later ask (2026-01-03T00:00:00Z, bob); the earlier (2026-01-02T00:00:00Z, alice) is below.` The block label `The earlier ask` stays.
- Equal stamps need no second wording: the same line shows the same stamp twice, as the body line already does, and the rules row says why ours is kept.
- In the `ask` row of `rules.md`: add "equal stamps → ours, theirs is the key in the merge comment (in a rebase, ours is the upstream)".

## Files

- `skills/merge/scripts/lanework-merge.py`: the `ask` loss line in `merge_doc`.
- `skills/merge/references/rules.md`: the `ask` row, one clause.
- `tests/merge-case.sh`: the grep on the old wording in the ask checks of the main run (it names the old line verbatim and checks `label: C` and `for: anyone` in the comment), now matching the new line with both stamps; plus an equal-stamp row: a second question card (new ids in the `for n in` list and the `want` list of cards expecting one merge comment), `ASKFOR` and `ASKC` varying per side, both sides stamped the same, ours stays and theirs is quoted, in merge, rebase (ours is B there; the file's `OURS` variable) and nodriver modes.
- `README.md`: the `merge` rows of § Sizes (`rules.md`, the `merge` total and the summary row) after the clause is added; `tests/check-sizes.sh` is the check.

## Verification

- Fail-before: the new equal-stamp row and the changed grep fail against today's script (old wording, no stamps).
- Pass-after: `tests/merge-case.sh <dir> merge`, `rebase` and `nodriver`, then `tests/smoke.sh --only merge` (its first case runs the three modes).
- `tests/check-sizes.sh` and `tests/check-refs.sh` pass.

## Done when

- A merge comment for a lost `ask` reads `Comment <id>: kept the later ask (<stamp>, <name>); the earlier (<stamp>, <name>) is below.`
- The `ask` row of `rules.md` states the tie.
- The equal-stamp row passes in all three modes and ours stays in place in each.

## Risks

- Anything that greps the old wording must change with it; in this repo that is the one check in `tests/merge-case.sh`. A comment already merged keeps its old line.
- The `rules.md` clause moves the README word counts; `check-sizes.sh` fails until they are updated.
- Same files as the approved [5d8b23f7](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d8b23f7-5822-42c1-83cd-1953fbddd775) (`rules.md`, `tests/merge-case.sh`, `lanework-merge.py`), in different places: its validate step in `resolve`, line 11's rule and the Pass bullet, a new `retired` mode. A text conflict at most; build in either order and rebase the second.

## Recommendation

Build: a one-line wording change with a rules clause and one new test row; 5d8b23f7 touches other parts of the same files, so no fold.

## Source

A note from the review of [The board merge drops one side's ask without a trace](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f).
