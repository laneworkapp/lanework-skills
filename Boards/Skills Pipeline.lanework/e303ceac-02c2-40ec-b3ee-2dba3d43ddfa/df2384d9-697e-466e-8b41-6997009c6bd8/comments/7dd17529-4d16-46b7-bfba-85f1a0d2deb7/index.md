---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:19:19Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:19:19Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built: all seven notes go through `side_note` in `lib.sh`; the scoped sections are green. Commit `0b6b0a9f` on `fix-labels`.**

- **Red before** (merge-base `0bdfb386`, measured): `board_writes` listed 10 failing paths. The retired-key note landed on stdout beside the path in both scripts. The bare notes exited 1 (closed) or 141 (dead pipe), 8 paths. `start_card` case 12b: the unstaked note on stdout.
- **Green after** (measured): `--only board_writes,start_card`, 52 passed on this card's tree, 54 with the labels commit on top.
- **Open stderr**: the four formerly bare notes are asserted on stderr, text unchanged.
- **Also**: `check-refs` and `check-sizes` clean. A `side_note` row added to `docs/scripts/lanework.md`, not in the card's Files.
- **Not run**: the full smoke.
