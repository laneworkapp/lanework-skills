---
schema: 1
kind: comment
created:  {at: 2026-12-01T05:44:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-01T05:44:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the skills are stamped and read against guide v127, merged to `main` at `c1ecc2df` and pushed.**

- **Result (measured)**: `founding.md` no longer lists `background`; `writes.md` says the icon `color` also draws the edge and `background` is never written; the repo stamp reads v127. `grep -rn background skills` shows that clause and two unrelated lines.
- **Review**: one round, approved. Guide source diff v125 to v127 moves only the `background` and icon-edge text. Healer v9 and schema v1 unchanged on both sides.
- **Short of the card**: the card asked for a read of every file under `skills/`. Fixer and reviewer each searched all 99 files by keyword (background, stripe, edge, tint, colour, palette, icon) and read every hit in context; neither read every file line by line.
- **Fixtures**: nothing re-copied; the only app writes since the v125 note are three owner comments of the same shape as the fixture.
- **Gate (measured)**: full smoke on merged `main` together with [26889d6c](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/26889d6c-d5d4-4781-a3f3-5bd5c569a7f5), 32 sections in 6 groups, every group exit 0: 62, 115, 84, 131, 67 and 17 passed.
- **Not released**: a guide-version move, so a minor release, the owner call.
- **Changelog**: Skills now follow guide v127: they never write a `background` key, and an icon colour also draws the edge of a card or lane.
