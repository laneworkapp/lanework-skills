---
schema: 1
kind: comment
created:  {at: 2026-11-29T04:10:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T04:10:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: merged and pushed. The watch no longer keeps printing an ask in a Rejected or Deferred lane, or one settled off the board, as unmarked.**

- **Merged**: `18b58ed5` and `ab127a27` on `main`, pushed.
- **Full smoke on merged main (measured)**: 32 sections in 6 concurrent groups, each exactly once, every group exit 0: 62 / 112 / 82 / 130 / 67 / 17 passed. The first run was cut off by a machine restart and rerun from the start. Group 2 is one case short of earlier runs because the side-by-side heal cases skip while this board healer is newer than the port.
- **Review**: REQUEST-CHANGES in round 1 (thread order changed for an offset stamp; a trial record with an unreadable stamp closed the ask), APPROVE in round 2.
- **Old against new on real boards (measured, read-only)**: `arm-pass.sh` output identical on the three boards in this repo. Not checked: the app pipeline board.
- **Different from the card**: an owner reply stamped with a UTC offset no longer answers an ask (it prints as unmarked, and lint agrees); `arm` lines appear where `unmarked` used to stand in.
- **Left open**: nothing.
- **Changelog**: The watch no longer keeps reporting asks in Rejected or Deferred lanes, or asks you already settled off the board.
