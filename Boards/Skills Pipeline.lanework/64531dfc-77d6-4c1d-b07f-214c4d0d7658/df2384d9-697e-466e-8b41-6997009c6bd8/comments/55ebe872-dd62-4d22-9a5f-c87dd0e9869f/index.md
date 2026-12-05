---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:35:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:35:56Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: the proposal routes all seven stderr notes through one `side_note` function in `lib.sh`; the scope call is open.**

- **Checked**: counsel's calls against main at `6eca1498`; the three guarded notes are the only ones of that form under `skills/`.
- **Changed**: `lib.sh` and `docs/scripts/work.md` added to Files; the old repro (`Shaping` move) fixed, since it needs a retired-key card or an unstaked `Active` move; Open calls added.
- **Measured**: bare notes are worse than counsel said. Closed stderr or a dead pipe exits 1 or 141; after the move in `move-card.sh`, before the write elsewhere.
- **Measured**: a FIFO with its read end closed gives a deterministic dead pipe; the current form leaked 3 of 3, the function form 0.
