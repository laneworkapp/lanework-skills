---
schema: 1
kind: card
title: "The merge pass tests kind: lane in the plain spelling and across the whole file"
order: -1365.3333333333335
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:29:12Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:51:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:15:34Z
---
A trashed lane is told from a card by the frontmatter's `kind`, read by the script's own readers and only at `.trash/<uuid>`, and it merges as a lane.

## What is wrong

`cmd_resolve` searches each side's whole `index.md` with its own pattern ([counsel's runs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd/febbef00-b279-4f79-a26e-492b4626eac1), the pattern alone):

- `kind: 'lane'`, `kind : lane` and `"kind": lane` are missed.
- A body line starting `kind: lane`, and `kind: lanes`, match. A card in a lane takes the lane path too.

**The lane path itself loses text** (the pass not run; `classify` and `merge_bytes` called directly, `cmd_resolve` read): `.trash/<uuid>/index.md` classifies as a card, so a trashed lane changed on both sides merges as one. `merge_bytes` returns the earlier body as a loss text, and the `others` loop keeps only its line, which says the text "is below". It is nowhere.

A trashed lane in another spelling takes the card path today, which keeps the earlier body in a merge comment. The spelling fix alone would move it to the path that drops it.

## Proposal

- **Frontmatter only**: `split_doc` and `fm_get` as [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) leaves them (its key rule, the last entry), value by the scalar reader, equal to `lane`.
- CRLF is turned to LF before `split_doc`, which otherwise reads no frontmatter there.
- No frontmatter, no `kind`, or a value that does not parse (caught): a card.
- **Only at `.trash/<uuid>`**: a side holding the item in a lane is a card on that side.
- Any side reading as a lane sends the item down the lane path.
- **One test, one function, two callers**: `cmd_resolve`, and `merge_bytes`, which gives `.trash/<uuid>/index.md` the document kind `lane` when any side reads as a lane. The earlier title and body then stay inline, as for a live lane, in the driver too.

## Files

| path | change |
|---|---|
| `skills/merge/scripts/lanework-merge.py` | the lane test; `cmd_resolve`; `merge_bytes` |
| `skills/merge/references/rules.md` | one line: how a trashed lane is told, and that it merges as a lane |
| `docs/scripts/merge.md` | the same, for the user |
| `README.md` | § Sizes: `rules.md` is counted, and `tests/check-sizes.sh` fails on a changed count |
| `tests/smoke.sh` | cases in `sec_merge` |

## Verification

Red first, through the pass on a throwaway repository:

- A trashed lane in the plain spelling, title and body changed on both sides, on `merge_bytes` and through the pass: the earlier title and body are under the merged-from heading, with no loss text.
- A trashed lane in the three other spellings: the same files as the plain spelling, the spelling aside.
- A card moved to different lanes on both sides, a body line starting `kind: lane`: the same files as without that line.
- A trashed card with `kind: lanes`, and one with `kind: lane` above `kind: card`: placed as a card.

Green before and after: a trashed card changed on both sides still gets its merge comment; a CRLF trashed lane stays on the lane path; every existing `sec_merge` case.

## Done when

- The cases above pass, and the red ones were seen red.
- No trashed lane loses text it keeps today, in a merge with a base and frontmatter that reads.
- `rules.md` and `docs/scripts/merge.md` say how a trashed lane is told and merged.
- The sections `tests/scope.sh main` names pass.

## Risks

- **Left to [the lane and board loop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54), landing after this one**: the `others` loop removes a path with no "ours" side, and drops the loss text of a lane or board with no base or frontmatter that does not read.
- Same file as [the restamp bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89) (one branch, one smoke run), [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be), 388cb34b (both land first) and [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) (never beside it).
- Needs none of the five fixes in build; the branch starts from `main` after they merge.

## Open calls

None.

## Recommendation

Build, after 388cb34b: the spelling fix and the lane document kind share one test.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711/19793441-e87c-4263-86df-86b83869e382) on [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711).
