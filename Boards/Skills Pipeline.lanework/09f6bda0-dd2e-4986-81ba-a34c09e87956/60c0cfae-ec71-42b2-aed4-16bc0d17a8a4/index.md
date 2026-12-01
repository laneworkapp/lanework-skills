---
schema: 1
kind: card
title: "Guide v127: background is retired, the icon colour draws the edge"
order: 2048
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-01T03:49:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T04:17:36Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-01T04:47:34Z
---
The board guide on this board moved from v125 to v127 on 2026-11-30. The skills are stamped v125 and need reading against the new guide.

## What moved (read from the guide source on the app repo `main`, commits `c3f3be08c` and `d6bdde749`)

- **v126**: the icon `color` is also the edge of the item: a stripe down the left side of a card, a band along the top of a lane. `background` on a card is retired.
- **v127**: `background` is retired at every level: read by nothing, never written or moved by the app, left as written. Write `icon.color`, never `background`.
- Nothing else moved. The schema stays at v1 and the healer at v9.

## What the read found

- `skills/lanework/references/founding.md` line 23 lists `background` among the keys a founder may write. That is the only mention under `skills/`.
- No script, template or fixture writes a `background` key (grep for `background:` under `skills/` and `tests/fixtures/`: 0 files).
- The guide does not yet state the handle-free ask rule, so [675df1a2](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/675df1a2-580f-4171-a744-262eca11d380) stays parked.

## The change

- `skills/lanework/references/founding.md`: drop `background` from the key list.
- `skills/lanework/references/writes.md` § Icons, colors: one clause saying the icon `color` also draws the edge of the card or lane, and `background` is never written.
- Repo `CLAUDE.md`: the stamp reads `lanework-agent-guide v127`.
- `tests/fixtures/app-writes/README.md`: the re-copy note for v127, after checking the board history for fresh app writes of each of the four kinds.
- `README.md` Sizes rows if a word count moves.

## Verified by

- A second read of every file under `skills/` against the two guide commits above, by the reviewer, listing the files read.
- `grep -rn background skills` shows only the new clause in `writes.md` and unrelated prose (background timer, background job).
- `tests/smoke.sh --only static,founding,merge`, `check-sizes.sh`, `check-refs.sh`, then the full smoke. The smoke note about a newer guide no longer prints.

## Done when

- No file under `skills/` tells an agent it may write `background`.
- The stamp in the repo `CLAUDE.md` matches the first line of this board guide.
- The fixture README states what the v127 re-copy found.

## Not included

- Removing `background` keys from existing boards: the guide says they are left as written.
- The three app-updated `.schema/` files on this board, uncommitted and waiting on the owner.
