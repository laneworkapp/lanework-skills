---
schema: 1
kind: card
title: "A card or lane file that starts with a byte-order mark reads with no title and no order"
order: 4096
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T10:49:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:29:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T12:59:26Z
---
Found while building [The arm pass skips a comment file that starts with a byte-order mark](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2893395d-b7eb-4fba-8a8e-d6d519b5eeb3), and left out of that card as outside its scope.

## What is wrong

`fm_value` in `skills/lanework/scripts/lib.sh` reads a frontmatter key by matching the opening `---` on line 1. On a file that starts with a byte-order mark the match depends on the shell locale:

| locale | a marked card's title and order |
|---|---|
| UTF-8 (a normal terminal) | read correctly, since awk ignores the mark when it compares |
| C (a scheduled job, CI, any script run under `LC_ALL=C`) | both empty |

Measured on a scratch file: `title=["X"] order=[5]` under `en_US.UTF-8`, `title=[] order=[]` under `C`.

## Impact

Small. The app and the skill scripts never write a mark, and the board guide says files carry none; only a file saved by an outside editor can have one. Under the C locale such a card or lane reads with no title and the fallback order, so it sorts last with a blank title, and a lane is not found by its title. Nothing reports it. Scripts in 14 files call `fm_value`.

## Proposal

Drop a leading byte-order mark in `fm_value` before it matches line 1, the way `arm-pass.sh` now does and `settle-question.sh` already did. One function, so every caller is covered at once. The same for any other reader in `lib.sh` found to match line 1 on raw bytes.

Reporting marked files as broken would be a new lint and is left out.

## Files under `skills/`

- `lanework/scripts/lib.sh` (`fm_value`, and a sibling reader if one has the same match)

Plus one case in `tests/smoke.sh`: a marked card and a marked lane read the same as unmarked ones, under the C locale and under a UTF-8 one. No README or prose change.

## Risks

Low. The change only widens what is read. `fm_value` runs many times per board read, so the fix must not add a process per call where one can be avoided; the build measures a board read before and after.

## Verified by

`bash -n`, the new smoke case on a throwaway board, a timing of `read-board.sh` on a scratch board before and after, and the full smoke run.

## Done when

A card or lane `index.md` with a leading byte-order mark gives the same `fm_value` results as the file without it in both locales, with a smoke case, and a board read is no slower beyond noise.

## Recommendation

Approve. Patch release material; it can ride with whatever ships next.
