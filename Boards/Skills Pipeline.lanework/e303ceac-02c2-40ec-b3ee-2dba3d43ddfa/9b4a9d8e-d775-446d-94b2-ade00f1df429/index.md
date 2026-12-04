---
schema: 1
kind: card
title: "Watch rules do not say whether item 2 or item 9 wins when an out-of-scope lane's own body is edited"
order: 165888
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T09:04:33Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Item 2 of the watch's event rules says that an edit to an out-of-scope lane's own `index.md` is item 9, and the same pass fixes three wording gaps in item 9.

## What is wrong

`skills/watch/references/events.md` item 2 reads "**Skip excluded lanes.** A change in a lane whose body marks it out of scope: read for context, never answer, move or farm." Item 9 says a changed sheet, lane body or guide is re-read whole, and that "Which lanes agents work, or a lane's scope, changed" means re-running `scripts/arm-pass.sh` on that board. Items are read in order.

Suppose the owner edits an excluded lane's own `index.md` to bring the lane back into scope. The path is inside that lane, so item 2 applies and skips it, and item 9 never gets to reopen the lane. A careful reader resolves it by reading both items, but nothing says which one wins. This is the only ambiguous case: a lane body that is in scope matches item 9 alone, and a card inside an excluded lane matches item 2 alone.

Item 9 has three more small gaps. Each is checked against the file as it stands.

- It says "stop at the next safe point, release its lease, one report line" without a link. The lease rule has one home, `lanework/references/writes.md` § Lease; `responding.md` only uses the release.
- It names the guide as "`CLAUDE.md` or `AGENTS.md`" bare, while the sheet and lane body carry the prefix the watcher prints. The watcher prints `CHANGED <Board>.lanework/CLAUDE.md` (the item 9 smoke case greps `CHANGED Item9.lanework/CLAUDE.md`).
- It ends "One report line per change" and does not say whether the guide's two files make one change. The guide is kept byte-identical at two names, one app update writes both, and the watcher prints two `CHANGED` lines for it. The rule settles it: item 9 itself calls a guide change "an app update", which is one change, and the report is the new first line, which both files share. So one report line.

## Proposal

- Item 2, appended: "A lane's own `index.md` is not such a change: item 9 reads it. A card inside the lane stays skipped." No other item is renumbered or reworded for this.
- Item 9, three edits in place: "release its lease (`lanework/references/writes.md` § Lease)"; the guide as `<Board>.lanework/CLAUDE.md` or `<Board>.lanework/AGENTS.md`; and "CLAUDE.md and AGENTS.md changing together is one change" before "One report line per change."

The card [Watch item 9 does not link the lease release, names the guide without the board prefix, and leaves the report count unclear](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5f4c27-2458-4a92-91be-22e734edcba3) is folded here: it edits the same file, the same README counts, and the first line of the same rule, so one fixer does all four edits and the README once.

## Files

- `skills/watch/references/events.md`: item 2 (one sentence) and item 9 (the three edits).
- `README.md`: the `references/events.md` row (657 words now), the watch total and the watch row of the summary table (2,461), to the values `wc -w` gives. [The README date list still dates the heal word counts to 2026-10-10](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7d6b8ce8-94a3-48fc-8877-5f8945239de2) proposes deleting the date sentence, so this card does not edit it.

## Verification

- Read item 2 and item 9 together for three edits and expect: an excluded lane's own `index.md` reaches item 9; a card edited inside an excluded lane stays skipped; the guide pair gives one report line.
- Fail-before and pass-after: `tests/check-sizes.sh` is red after the events.md edit until the README counts are updated, and green after. `tests/check-refs.sh` finds the new citation.
- The existing smoke cases that read events.md items 4 to 6 by number keep passing, because nothing is renumbered.
- No committed wording case is added: a grep over rule text breaks on every rewording and would only restate the file.

## Done when

- Item 2 says a lane's own `index.md` is item 9, and a card change inside an excluded lane is still skipped.
- Item 9 links the lease rule, names both guide files with the board prefix, and says the pair is one change with one report line.
- No item is renumbered; the README counts match `wc -w` and `tests/check-sizes.sh` passes.

## Risks

- Other files cite events items by number (`arming.md` cites item 9, `responding.md` item 5), so the edits add words and move no number.
- The added words grow the file; the README counts must follow in the same commit.

## Recommendation

Build, with the folded card in one pass: five small edits in one file and one set of README counts.

## Source

A note from the review of [Watch has no rule for an edited lane body, board sheet or guide](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463).
