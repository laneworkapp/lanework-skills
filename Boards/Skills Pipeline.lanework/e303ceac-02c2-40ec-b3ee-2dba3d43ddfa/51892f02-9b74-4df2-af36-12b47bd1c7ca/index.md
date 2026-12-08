---
schema: 1
kind: card
title: "A merge drops a lane or board title when the body already holds a merged-from heading"
order: 249856
labels:
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:43:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A lane or board title changed by a merge is written under that merge's own heading, whatever headings the body already holds.

## What is wrong

`merge_doc` writes a lane's or board's earlier title inline. Its last guard skips that when the body contains the text `## Merged from the earlier edit`, even from an earlier merge. The title is then gone: no loss line, nothing inline.

Run on `merge_doc` with git's text merge stubbed, a lane and a board each, title changed on both sides, an earlier heading in the body:

| Bodies | Today |
|---|---|
| Equal | Earlier title gone, 0 losses |
| One side changed (either side) | Earlier title gone, 0 losses |
| Both changed | Kept: the body-merge branch writes the section itself |
| No earlier heading (any of these) | Kept |

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca/ca78e35e-2dc8-406c-930f-a21c93491f52).

- In `merge_doc`, replace the last guard's body-text test with what this call wrote: it appends the title only if this call has not yet written a section holding it.
- A body with an earlier heading gains a second section, with its own stamp and `Earlier title: "…"`.
- If [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) builds a shared section for board `config` lines, the title joins that one. One mechanism, not two.
- Not changed: when the driver stops, loss lines, the earlier sections.

## Files

- `skills/merge/scripts/lanework-merge.py`: `merge_doc`.
- `tests/smoke.sh`: the cases below, in `sec_merge`.
- `skills/merge/references/rules.md` and `docs/scripts/merge.md`: no change; their title rule already says this.

## Verification

A lane and a board each, title changed on both sides, body already holding a heading:

| Case | Before | After |
|---|---|---|
| Bodies equal | Title gone | Under a new heading |
| One side's body changed | Title gone | Under a new heading |
| Both bodies changed, clean merge | Kept | Unchanged (pin) |
| No earlier heading | One heading, title kept | Unchanged (pin) |
| Body conflict | One new heading | One, not two (pin) |

- In the two red cases the earlier heading and its text stay, the driver exits 0 and the validator passes.
- The sections `tests/scope.sh main` names.

## Done when

- Every case passes and no existing case changes.

## Risks

- Order: after [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), never beside it (same function). That card waits on [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) and [the Python restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711). One worker with [the added-on-both-sides card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cfec8b23-3bd2-4a37-932a-47f07824dd96): one landing branch, two commits, one run. The batch also goes after [the lane and board loop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54), never beside it.
- Branches: none of the five fixes is needed; branch from main after those that edit `tests/smoke.sh`. [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be)'s branch `build-merge-reader` does not touch this guard.
- Back to counsel if [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) lands a different inline path for a board, or a body is found where the new section reads as part of the earlier one, or the lane and board loop card lands otherwise than proposed.

## Open calls

None.

## Recommendation

Build: a title is lost with exit 0 and no trace (sonnet, standard review; adversarial if the diff changes when the driver stops).

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622/a4c9ef60-8bf8-4b18-bd60-4f980181d021) on [the merge loses text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622).
