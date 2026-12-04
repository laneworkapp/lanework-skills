---
schema: 1
kind: card
title: "Watch item 9 does not link the lease release, names the guide without the board prefix, and leaves the report count unclear"
order: 166912
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T09:04:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:59:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Item 9 of the watch's event rules links the lease release, names the guide with the board prefix the watcher prints, and says the guide pair is one report line.

## What is wrong

`skills/watch/references/events.md` item 9 ("Sheet, lane body or guide changed") has three gaps, each checked against the file as it stands.

- It says "stop at the next safe point, release its lease, one report line" without a link. The lease rule has one home, `lanework/references/writes.md` § Lease; `responding.md` only uses the release.
- It names the guide bare, "`CLAUDE.md` or `AGENTS.md`", while the sheet and the lane body carry the `<Board>.lanework/` prefix. The watcher prints `CHANGED <Board>.lanework/CLAUDE.md` (the item 9 smoke case greps `CHANGED Item9.lanework/CLAUDE.md`).
- It ends "One report line per change" and does not say whether the guide's two files make one change. The guide is kept byte-identical at two names and one app update writes both, so the watcher prints two `CHANGED` lines. Item 9 calls a guide change "an app update" and reports its new first line, which both files share: one change, one report line.

## Proposal

- "release its lease (`lanework/references/writes.md` § Lease)".
- The guide written as `<Board>.lanework/CLAUDE.md` or `<Board>.lanework/AGENTS.md`.
- "CLAUDE.md and AGENTS.md changing together is one change", before "One report line per change."

The card [Watch rules do not say whether item 2 or item 9 wins when an out-of-scope lane's own body is edited](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9b4a9d8e-d775-446d-94b2-ade00f1df429) edits item 2 of the same file and the same README counts; one fixer should do both in one pass, so this card is folded there.

## Files

- `skills/watch/references/events.md`: item 9.
- `README.md`: the `references/events.md` row (657 words now), the watch total and the watch row of the summary table (2,461), to the values `wc -w` gives.

## Verification

`tests/check-sizes.sh` is red after the events.md edit until the README counts follow, then green. `tests/check-refs.sh` finds the citation. Item 9 read once more: both guide files carry the prefix, the pair is one line. `tests/smoke.sh` is unchanged by this card.

## Done when

- The lease release in item 9 links its one home.
- The guide is named with the board prefix the watcher prints.
- The item says the pair of guide files is one change and one report line.
- The README counts match `wc -w`.

## Risks

- The extra words grow the file, and the README count must follow in the same commit.
- Item numbers stay as they are, since other files cite them.

## Recommendation

Fold into [Watch rules do not say whether item 2 or item 9 wins when an out-of-scope lane's own body is edited](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9b4a9d8e-d775-446d-94b2-ade00f1df429): same file, same README counts, one fixer.

## Source

A note from the review of [Watch has no rule for an edited lane body, board sheet or guide](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463).
