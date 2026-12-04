---
schema: 1
kind: card
title: "The merge comment for a lost question reads oddly, names no stamps, and equal stamps are unruled"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T06:07:36Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T06:07:36Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
The merge comment for a lost question reads oddly and names no stamps, and the merge rules say nothing about equal stamps.

## What is wrong

Two small gaps around how the merge records an `ask` that lost.

- `skills/merge/scripts/lanework-merge.py:595` writes the line "The ask: kept the later key; the earlier is below." Once the merge prefixes the comment id it reads `Comment 3225a00f: The ask: kept the later key; ...`, beside the sibling line `Comment 3225a00f: kept the later edit (<stamp>); the earlier (<stamp>) is below.` The capital "The ask:" sits oddly after the prefix, and the line names no stamps, so when only the `ask` differs a reader cannot tell whose edit the quoted key was.
- `skills/merge/references/rules.md:29` says a comment's `ask` goes to the side with the later `modified`, and nothing about equal stamps. The code gives the tie to ours (`later()` in `lanework-merge.py:409` returns `ours` unless theirs is strictly later), so the "earlier" key quoted is theirs even though the line says "later". Row 10 of the same file states the tie rule for state keys, but not for this row.

## Proposal

- Reword the line to match its sibling, for example `the ask: kept the later key (<kept stamp>); the earlier (<lost stamp>) is below.`, with both stamps read from the two sides' `modified`.
- Add the tie to the rules row: on equal stamps ours wins, and theirs is the key quoted.

## Files

- `skills/merge/scripts/lanework-merge.py`: the `ask` loss line near 595.
- `skills/merge/references/rules.md`: the row for a comment's `ask`.
- `tests/merge-case.sh`: the grep on the old wording (line 961) and a row for equal stamps.
- `README.md`: the merge word counts if the rules text grows.

## Verification

`tests/merge-case.sh` in merge, rebase and no-driver modes, and `tests/smoke.sh --only merge`. A new equal-stamp row: both sides edit the `ask` with the same `modified`, ours stays in place and theirs is in the merge comment.

## Done when

- The merge comment names both stamps and reads naturally after the id prefix.
- The rules row states the tie, matching what the script does.
- `tests/check-sizes.sh` passes.

## Risks

- Anything that greps the old wording, including the test, must change with it.

## Source

A note from the review of [The board merge drops one side's ask without a trace](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f).
