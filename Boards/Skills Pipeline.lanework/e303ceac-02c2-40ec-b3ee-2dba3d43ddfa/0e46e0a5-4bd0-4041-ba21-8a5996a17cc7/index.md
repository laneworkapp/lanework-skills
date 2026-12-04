---
schema: 1
kind: card
title: "post-ask refusal misplaces the fault and a repeated --for handle is not removed"
order: 179200
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:01:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-ask.sh` words its older-guide refusal so the older build is the one that misreads a waiting list, and writes a handle given twice once.

## What is wrong

Two small faults in `skills/work/scripts/post-ask.sh`, both reproduced on throwaway boards (a lane, a card, a one-line guide `<!-- lanework-agent-guide v100 -->` in `CLAUDE.md` and `AGENTS.md`).

- The refusal for several `--for` handles below `WAITING_LIST_GUIDE` reads "this board's guide line is 100, below 105, which reads a waiting list as no one". Grammatically the clause attaches to the number 105, so a reader takes it that the gate has the fault; it is the older build that reads a list as no one.
- A repeated handle is not removed. On a v100 board, `--for kim --for kim` (and `--for kim --for Kim`) is refused by the list gate, because the count is 2. On a v130 board the same flags write `waiting: {for: [kim, kim], ...}` and `for: [kim, kim]` in the ask key. Two different handles (`kim`, `lee`) are refused below the gate and written as a list at or above it, as intended. `ask-key.py emit` does not remove repeats either, so the script is the right place.

`--for anyone --for anyone` is refused today ("give it alone"), because the check counts the list; it would be accepted as one `anyone` once repeats are removed first, which is the right reading.

## Proposal

- Reword the refusal to name the older build, for example "an older build reads a waiting list as no one (guide line 100, lists from 105): ask one handle, or anyone". When the board's guide has no readable number (see [A guide with no readable number](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866)), say "guide has no readable version number" rather than printing an empty number; the helper that words the guide lives in `lib.sh` there.
- Remove repeated handles, compared ignoring case and keeping the first spelling, right after the per-handle shape check and before the `anyone`-alone check, so one handle counts as one for the gate, the `anyone` rule and the written list.

## Files

- `skills/work/scripts/post-ask.sh`: the refusal wording, and a dedupe of `FORS` after the shape loop (before the `ANY` test); the header's description of `--for` says a repeated handle counts once.
- `tests/smoke.sh`: the several-`--for` loop in `sec_post_comment` (the `gl` cases near the `WAITING_LIST_GUIDE` comment) gets a repeated-handle case and the new wording.

## Verification

Fail before, pass after, in `sec_post_comment`:

- `--for kim --for kim` and `--for kim --for Kim` on a v100 board and on a v130 board: not refused, one handle, `waiting: {for: kim, ...}` and `for: kim` (not a list), exit 0.
- `--for kim --for lee` on v100: still refused, nothing written, and the line names the older build (the case greps `older build`, which the current text does not contain).
- `--for kim --for lee` on v130: still `[kim, lee]`.
- `--for anyone --for anyone`: one `anyone`, written.

## Done when

- The refusal names the older build as the one that misreads the list.
- A repeated handle is written once, on every board, and counts as one for the gate.
- Two different handles behave as before.

## Risks

- A card that already carries `[kim, kim]` is not rewritten here.
- The refusal line is greppable by the existing smoke case (`one handle, or anyone`); keep that fragment.
- The same refusal line is edited by [A guide with no readable number](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866) (it must not print an empty number); one fixer should do both, which is why this folds.

## Recommendation

Fold into [A guide with no readable number, or unreadable guide files, reads as current](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866): both edit the same refusal line in `post-ask.sh` and the same smoke loop, so one fixer avoids a conflict; the dedupe is a few lines that go along.

## Source

A note from the review of [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397).
