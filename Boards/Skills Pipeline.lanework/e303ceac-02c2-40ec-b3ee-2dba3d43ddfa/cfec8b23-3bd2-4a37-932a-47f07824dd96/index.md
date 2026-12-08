---
schema: 1
kind: card
title: "A file added on both sides keeps only the other side's body: its title, labels and other keys are gone"
order: 250880
labels:
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:43:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A file added on both sides keeps ours, and the merge comment holds the other side's whole file.

## What is wrong

With no merge base, `merge_doc` passes only the other side's body as the loss text. Its title, labels, `ask`, `rel`, `to` and every other key are in neither the file nor the merge comment. The merge stops.

Run on `merge_doc` directly:

| Added on both sides | Loss text today |
|---|---|
| Card | The body |
| Comment with `ask` | The body; the ask is gone |
| Attachment, relation with no body | Empty |
| Only the title differs | The body, equal to ours |

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cfec8b23-3bd2-4a37-932a-47f07824dd96/6c0b925f-dbe5-4fdc-801e-4131814b7c10).

- The no-base branch of `merge_doc` passes `theirs` whole, as the unreadable-file branch below it does. One rule for card, comment, attachment and relation.
- Not changed: ours kept byte for byte, the stop, the loss line, no key-by-key merge, the attachment `blob`.

## Files

- `skills/merge/scripts/lanework-merge.py`: `merge_doc`.
- `skills/merge/references/rules.md`: the row "same uuid added on both sides".
- `docs/scripts/merge.md`: the merge comment bullet says an add on both sides holds the whole file.
- `README.md`: § Sizes counts for `rules.md`.
- `tests/smoke.sh`: the cases below, in `sec_merge`.

## Verification

Through the driver, red first: a card, a comment with `ask`, an attachment and a relation, each added on both sides with different frontmatter.

- Every line of the other side's file is inside the merge comment's fence; ours is byte for byte; exit 1.
- The merge comment passes the validator and draws no buttons.
- A body holding a code fence stays inside the outer fence (pin).
- The existing added-on-both-sides cases in `tests/merge-case.sh` stay green.
- `tests/check-sizes.sh` and the sections `tests/scope.sh main` names.

A prototype met the first two for all four kinds: the board validator exit 0, `lint-ask.sh` exit 0 with no output, the outer fence longer than the body's. It ran on built merge comments, not through the driver.

## Done when

- Every case passes; the rule row and the docs bullet say "whole file".

## Risks

- Order: after [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), never beside it (same function). That card waits on [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) and [the Python restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711). One worker with [the title card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca): one landing branch, two commits, one run. The batch also goes after [the lane and board loop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54), never beside it.
- Branches: none of the five fixes is needed; branch from main after those that edit `tests/smoke.sh`. `build-merge-reader` ([the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be)) edits `rules.md` and `docs/scripts/merge.md` in other rows.
- **Not covered**: a lane file or the board's `index.md` added on both sides in the placement pass: [the lane and board loop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54). `cmd_resolve` reports the loss line and drops its text. This change does not reach that.
- Back to counsel if [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) changes the no-base branch or the loss shape, or the fenced file breaks the validator or `lint-ask.sh`, or the lane and board loop card lands otherwise than proposed.

## Open calls

None.

## Recommendation

Build: one argument ends a loss of keys that nothing else records (sonnet, standard review).

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622/a4c9ef60-8bf8-4b18-bd60-4f980181d021) on [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622).
