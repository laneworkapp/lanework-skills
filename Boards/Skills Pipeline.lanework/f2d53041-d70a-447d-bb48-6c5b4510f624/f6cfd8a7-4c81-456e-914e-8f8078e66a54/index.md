---
schema: 1
kind: card
title: "The merge pass's lane and board loop removes the other side's change and drops a loss text"
order: 17408
labels:
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:50:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A merge no longer deletes one side's change to a lane or board file, and every copy it reports is on disk.

Scope as [counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54/c31f02a7-ecb9-4050-8c7b-dc0cc4b68a0a) rules it, with the move rule of [the check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54/2cc4522e-c76f-47c2-838a-e11b18daeedc).

## What is wrong

Run on `main`: `merge_bytes` called directly, and `cmd_resolve` with every git call stubbed.

- Deleted on our side, changed on theirs: the file is gone, the report says `Kept ours for …` and `Nothing was lost`.
- Changed on ours, deleted on theirs: ours is kept, under the same line.
- Added on both sides, or frontmatter that does not read: ours is kept, the report says the other copy "is below", and it is nowhere. Lane and board alike.
- A path with only a theirs stage is removed too.

**A trashed lane is a delete to this loop** when git does not pair the move. `git diff -M` on a short lane file, trashed with an agent's restamp, gives a delete and an add, not a rename.

- Trashed on ours, changed on theirs: the change is lost (read from the loop).
- Changed on ours, trashed on theirs: the loop keeps the live file beside the trashed one. The board's validator fails that as `duplicate-identity` (run on the two folders; the pass itself not run).

## Proposal

**In the loop**, for a path without both sides:

- Theirs only: write theirs and stage it. Its own report line: `Deleted on our side, changed on theirs, so theirs is kept: <paths>.`
- Ours only: as today.
- Neither: removed, as today.

**In the merge of a lane or board file** (the driver gets both):

- Frontmatter that does not read, changed on both sides: ours, theirs' bytes beside it as `index.theirs.md`, returned as an extra from `merge_bytes`. Checked before the no-base rule. The driver still stops; the pass writes the file.
- Added on both sides: the file with the later `modified` is kept, equal stamps → ours, as for a lane or board body. Under it `## Merged from the earlier edit (<the earlier stamp>)`, in `merge_doc`, holding `Earlier title: "…"` and the earlier body, each only where it differs. Appended even under an older such heading. Nothing is lost, so the driver no longer stops for it. A trashed lane whose theirs is later still takes the driver's trash-against-a-later-edit stop.
- Neither returns a loss text.

**A move is not a delete**, in both directions (trashed, or restored from the trash):

- Before either one-sided branch, for a lane's `index.md`: look for the lane's other place (`<lane>/` or `.trash/<lane>/`) in the tree of the side that lacks the path, not on disk. An `index.md` there means that side moved the file.
- The old path is removed. The two sides are merged at the new place as a lane document, with the old path's base, as git does when it pairs the rename, and staged.
- The lane stays where the move put it, whatever the stamps say. No card moves because of this rule.

## Files

| path | change |
|---|---|
| `skills/merge/scripts/lanework-merge.py` | `cmd_resolve` loop, move test and report; `merge_doc` (no base); `merge_bytes` (unreadable) |
| `skills/merge/references/rules.md` | the delete rule for a lane or board file, and the move; add/add and unreadable for these two; the "any other unmerged board path" row; the "lane gone" row (a lane file kept against a delete is not gone) |
| `docs/scripts/merge.md` | the same, for the user |
| `README.md` | § Sizes: the `merge` counts |
| `tests/merge-case.sh`, `tests/smoke.sh` | a new case, called from `sec_merge` |

## Verification

Through the pass on a throwaway repository, each for a live lane, a trashed lane and a board `index.md`.

Red first:

- Deleted here, changed there: their file on disk, staged and named in the report.
- Added on both sides, bodies differing, once with ours later and once with theirs later: the later file is kept, the earlier body is under the heading with its own stamp, no "is below" line.
- Unreadable frontmatter changed on both sides: `index.theirs.md` holds their bytes. For the trashed lane, leave one side readable, or all three read as a card.
- `merge_bytes` returns no loss with a `text` for a lane or board in either case, on a body-and-title and a body-only difference.

Green before and after:

- Changed here, deleted there (a true delete) keeps ours.
- Deleted on both stays removed. Git settles that without the loop, so this holds the end state only.
- The board's validator passes after each.

Red first, the move rule, on a short lane file, the test asserting that git left it unpaired:

- Trashed here, changed there: the change is in `.trash/<lane>/index.md`, no live copy.
- Changed here, trashed there: the same.
- Restored from the trash here, changed in the trash there: the change is in the live file, no trashed copy.
- Trashed here, a card added there: the card is in the trashed lane.

## Done when

- The cases above pass, and the red ones were seen red.
- No one-sided lane or board file is removed while a side changed it, and no lane or board merge returns a loss text.
- `rules.md` and `docs/scripts/merge.md` say what a delete, a move, a double add and an unreadable file get.
- The sections `tests/scope.sh main` names pass.

## Risks

- Order: after the batch of [the lane spelling card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd) and [the restamp bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89), so also after [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) and [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711). Never beside [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), which also edits `merge_doc`.
- None of the five fixes in build touches the script. They hold `tests/smoke.sh`, so the branch starts from `main` after they merge.
- The one-sided rule is by stage, so it reaches every file in this loop (`.schema/`, `.log/` too), as the ours-only branch already does.
- A board deleted whole while its `index.md` changed on the other side comes back as a partial folder, as the ours-only direction does today.
- A second unreadable merge overwrites an older `index.theirs.md`, as for any board file kept beside.
- `index.theirs.md` is harmless beside these files: the validator passes it in a lane, a trashed lane and the board (run), and the app looks for loose files in card folders only (read, not run).
- Not here: a title lost under an old heading ([51892f02](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca)); a card, comment, attachment or relation added twice ([cfec8b23](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cfec8b23-3bd2-4a37-932a-47f07824dd96)).

## Open calls

None.

## Recommendation

Build: the faults are reproduced and the move rule is ruled. Sonnet, adversarial review.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd/363cff70-9558-4b7f-a8cf-65e1fc972aba).
