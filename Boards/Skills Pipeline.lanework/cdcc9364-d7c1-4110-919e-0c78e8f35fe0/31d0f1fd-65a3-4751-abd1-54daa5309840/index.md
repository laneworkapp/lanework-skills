---
schema: 1
kind: card
title: "Leftovers from the title-reading reviews: three one-line readers, a double escape, two loose bounds"
order: 6144
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T22:35:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T22:35:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Leftovers from two reviews of how scripts read titles: three readers still take one line, one value is escaped twice, and two test bounds are loose.

## Proposal

- `skills/plan/scripts/frontier.sh` `title_of`, and the lane and source titles in `skills/work/scripts/start-card.sh`: read through `fm_title`, so a folded or tabbed title prints as one line there too.
- `skills/lanework/scripts/read-board.sh`: folded titles are still read one line at a time, in the reader that [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f) rewrote. Its `title_of` fallback also raises when `bash` is not on PATH.
- `skills/lanework/scripts/lib.sh` `card_ref`: a `cite-as` holding a backslash is escaped twice. No board has one today.
- `lib.sh` `fm_title`: the one-space trims at its end are superlinear only past about 81,000 characters; do the trim in awk if it matters.
- `tests/smoke.sh`: the 10-second bound on the long-title case bites only under a UTF-8 locale.

## Source

Notes from the reviews of [A lane whose title is written with escapes or single quotes cannot be named](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc) and [arm-pass and fm_value readers mishandle folded and tabbed titles](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979).
