---
schema: 1
kind: card
title: "The board merge drops one side's ask without a trace"
order: 11264
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T01:00:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:30:06Z
---
This card makes the board merge keep a question's losing `ask` key in the merge comment, as it already does for a losing title or body.

## What is wrong

When both sides edit one comment's `ask`, the driver takes the later `modified` side's key whole through the generic later-wins branch. Nothing is recorded as lost, so the driver exits 0, git finishes the merge on its own, and the earlier side's options and addressees are gone from the board. That breaks the merge rule that content from both sides is kept, in place or in a merge comment.

Repro: one ask comment with options A and B. Side one adds option C and rewords the body (earlier stamp). Side two changes `for` to `[bob, carol]` (later stamp). `git merge` finishes with no stop. The comment ends with `for: [bob, carol]`, options A and B only, and side one's new wording. Option C appears nowhere on the board, `merge-board.sh` says there is nothing to resolve, and the board validates.

## Proposal

- In `merge_doc`, give `ask` on a comment its own branch, beside `title` and `rel`/`to`: the later side's key stays whole (a question is one unit, and its labels are what answers match), and when the losing side has an `ask` that differs from the kept one, a loss goes on the list: one line saying the later `ask` was kept and the earlier is below, plus the earlier side's `ask:` lines as the fenced text.
- A loss makes the driver exit 1, so git stops and `merge-board.sh` writes the merge comment on the card, as for any other loss. No new machinery.
- A side that removed the `ask` (a question turned into a record) against a later edit keeps the edit, and nothing is lost. A later removal against an earlier edit quotes the edited key.
- Union of the two keys was weighed and rejected: options carry order and wording, `for` is a deliberate choice, and every other one-value content field (title, body, `rel`, `to`) is later-wins with the loser quoted.

## Files

- `skills/merge/scripts/lanework-merge.py`: the `ask` branch in `merge_doc`, next to the `title` and `rel`/`to` branches.
- `skills/merge/references/rules.md`: a Content row for a comment's `ask`: later `modified` wins whole, the earlier key in the merge comment.
- `tests/merge-case.sh`: one more row in the every-row modes (merge, rebase, nodriver): the repro above.

## Verification

- `tests/merge-case.sh` row, run by `sec_merge` in `tests/smoke.sh` as a merge, a rebase and with no driver: git stops on the comment, the pass leaves one merge comment on the card that holds the earlier `ask` lines (option C, `for: anyone`), the comment keeps the later `ask`, and the board validates.
- The repro, run again on a throwaway repo from `mktemp -d`, quoted in the closing record.
- `tests/smoke.sh` passes.

## Done when

- The repro stops git, and the card's merge comment quotes the earlier side's `ask` key whole.
- `skills/merge/references/rules.md` has a row for `ask`.
- The new merge-case row passes in all three every-row modes.

## Risks

- An answer posted on the losing side whose label exists only in the lost key survives as its own reply comment, unmatched by the kept buttons. The merge comment quoting the lost options is what makes it readable, and the owner can re-ask. No automatic repair is proposed.
- A both-sides edit of an `ask` now stops a merge that used to finish silently. That is the rule working, not a regression.

## Recommendation

Build: a small branch beside two existing ones closes a silent loss the skill's own principle forbids.
