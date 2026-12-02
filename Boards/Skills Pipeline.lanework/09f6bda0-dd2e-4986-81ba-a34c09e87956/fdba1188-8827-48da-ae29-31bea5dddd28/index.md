---
schema: 1
kind: card
title: "Move the skills to guide v128"
order: 2048
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T00:25:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T10:48:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T11:18:29Z
---
The skills are stamped for guide v127. This board now carries guide v128, written by the current app build, so smoke prints its "guide is newer" note and the release script warns.

## What changes

- Read every skill against the v128 guide and fix any drift. The known difference is the ask rule: v128 lets a question with options omit its handle. The skills stay stricter on purpose, per [Every ask leads with a handle again: revert the handle-free default](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9809ff82-d5fb-4582-b517-3d0454b653a5).
- Re-copy the app-written files in `tests/fixtures/app-writes/` from this board, as its `README.md` describes.
- Bump the stamp in the repo `CLAUDE.md` to v128. Healer and schema stamps stay: both are unchanged at v9 and v1.

## Files under `skills/`

Whatever the read finds. Expected: none beyond wording, since the handle-free reading already keys on 128 in `lanework/scripts/lib.sh`.

Outside `skills/`: `CLAUDE.md` (the stamp), `tests/fixtures/app-writes/`, `tests/smoke.sh` where it names the stamp.

## Verified by

`tests/smoke.sh` passes and no longer prints the "guide is newer" note on this board. `scripts/release.sh --dry-run` prints no guide warning.

## Done when

- The repo stamp reads v128 and matches this board.
- The build record lists each guide difference between v127 and v128 and what, if anything, changed in the skills for it.
- Fixtures are re-copied and smoke is green.

## Waits on

The linked revert card, so the read is done against the final ask rule.

## Risks

- **A guide newer than v128 lands meanwhile.** Then the card moves the stamp to that version instead.

## Recommendation

Build after the revert card. A minor version bump by the repo rule; it can ride in 0.13.0 if it lands first, else the next release.
