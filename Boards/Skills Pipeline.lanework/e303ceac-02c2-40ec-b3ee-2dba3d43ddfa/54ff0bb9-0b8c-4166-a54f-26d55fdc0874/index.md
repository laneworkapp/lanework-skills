---
schema: 1
kind: card
title: "A smoke check calls has_bom, which does not exist, so it can never fail"
order: 236544
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-07T06:06:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T12:50:11Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card repeats [a card already shaped and in Approved](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e77bd2f7-4fe5-43cc-8264-cb30c9e2676f), so it should be dropped and nothing built from it.

## What is wrong

- `sec_board_writes` in `tests/smoke.sh` calls `has_bom "$(ls "$BHW"/*/"$BHI"/index.md)" && { ... }`. The section never sources `lib.sh`, so the call exits 127 and the check cannot fail. Same line on `main` and on the unmerged part 3 branch.
- The helper does exist: `has_bom` is defined in `lanework/scripts/lib.sh`. It is only out of reach there.
- **Why the run goes on**: `set -e` ignores a failure on the left of `&&`, "command not found" included. A two-line script under `set -euo pipefail` prints the error and runs its next line.

## Proposal

Build nothing here. [The Approved card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e77bd2f7-4fe5-43cc-8264-cb30c9e2676f) already asks for both things wanted: a helper that runs, and a case seen failing on a card that keeps its mark. It also answers why the section does not stop.

## Files

None from this card.

## Verification

Owned by the Approved card.

## Done when

This card is closed as a duplicate, with its link to the Approved card.

## Risks

[The frontmatter reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) has unmerged work in `tests/smoke.sh` that moves the line, so find the call by its text.

## Open calls

None.

## Recommendation

Drop: duplicate of [the Approved card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e77bd2f7-4fe5-43cc-8264-cb30c9e2676f).
