---
schema: 1
kind: card
title: "file-record writes supersedes relations without the relations check file-ticket makes"
order: 27648
labels: [{text: "discovery", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:33:06Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:51:18Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:15:42Z
---
`file-record.sh --supersedes` refuses a board whose guide predates relations, as `file-ticket.sh --depends` does.

## What is wrong

`file-record.sh` writes `supersedes` relations without calling `relations_enabled`. Run on throwaway boards: with no guide file and with guide 110 it exits 0 and writes the relation. `file-ticket.sh --depends` refuses both (read).

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07540d2e-359d-4fe7-8e09-2c7c87068749/f970ea41-f58d-49aa-8752-d0aa4508798c).

- With at least one `--supersedes`, call `relations_enabled` after the target and question-card checks and before the stage. A bad target is still named first.
- Refused: exit 1, nothing written, one line: `file-record.sh: --supersedes writes supersedes relations, which this board's guide predates (or it has no readable guide stamp): open the board in the Lanework app so it upgrades, then file again; nothing written`.
- Without `--supersedes`, nothing changes.
- Not: `guide_gate`, a fallback write on an older board, a guide stamp on the shared smoke board `D`, any change to `relations_enabled` or `relation_file`.

## Files

- `skills/discovery/scripts/file-record.sh`: the gate; the header's `--supersedes` and exit-1 lines.
- `skills/discovery/references/records.md`: the refusal, where `--supersedes` is described.
- `README.md`: the Sizes counts for that file (`tests/check-sizes.sh`).
- `docs/scripts/discovery.md`: the `--supersedes` row and the exit-1 row of `file-record.sh`.
- `tests/smoke.sh`, `sec_discovery`: the cases below.

## Verification

| Case | Before | After |
|---|---|---|
| Guide 110, and no guide file, with `--supersedes` | Exit 0, relation written | Exit 1, the line, board byte-identical, no `relations/` |
| The same two boards without `--supersedes` | Files | Unchanged |
| Guide 111 with one `--supersedes` | One relation | Unchanged |
| A bad target on a guide-110 board | Names the target | Unchanged |

- The existing `--supersedes` cases move to a board of their own stamped v111 or later (`mkguide`) and keep their assertions. The cite case at v117 stays green.
- `tests/smoke.sh --only` the line `tests/scope.sh main` names for these files; `bash -n`.

## Done when

- Both relation writers read one gate, every case above passes, and the header, `records.md` and the docs page say the refusal.

## Risks

- **Narrowing**: a board no app has opened, a freshly founded one included, no longer takes `--supersedes`. Ruled: `file-ticket.sh` already does this.
- **Order**: one worker, sonnet, standard review. Waits on none of the fixes in flight. Not built beside [filing input that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723), [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) or [comments over several lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) (same script). [The stamp arguments card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) and [the docs check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc) edit the same docs page.
- **Back to counsel if**: another caller or smoke case files `--supersedes` on an unstamped board and cannot move (none found beyond the cases above), or the refusal needs a change to `relations_enabled` or `relation_file`.

## Open calls

None.

## Recommendation

Build: one gate, already used by the other relation writer.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc/ae400728-cc65-4993-81a3-e18b5200cf36) on [the docs card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc).
