---
schema: 1
kind: card
title: "Watch has no rule for an edited lane body, board sheet or guide"
order: 13312
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T04:26:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T04:56:08Z
---
This card gives the watch a rule for a changed board sheet, lane body or guide, so it stops acting on what it read at arming once the owner or the app changes them.

## What is wrong

`watch-boards.sh` reports every changed `.md`, so an edit to the board `index.md`, a lane `index.md`, `CLAUDE.md`, `AGENTS.md` or `.schema/HEAL.md` prints a `CHANGED` line. `skills/watch/references/events.md` items 1 to 8 cover card and comment paths only, and `skills/watch/references/arming.md` reads the sheet and lane bodies once "so later wake-ups act without re-reading". When the owner takes a lane out of agent scope, or an app update rewrites the guide, the watch has no defined reaction and keeps acting on its arming read.

Repro on a throwaway board under a short-lived watcher: appending a line to `CLAUDE.md`, rewriting a lane `index.md`, appending to the board `index.md` and to `.schema/HEAL.md` printed one `CHANGED` line each, none matching a rule in `events.md`.

## Proposal

Add item 9 to `events.md` (appended, so no item number other files cite moves):

> 9. **Sheet, lane body or guide changed**: `<Board>.lanework/index.md` (sheet), `<Board>.lanework/<lane>/index.md` (a lane body: one folder deep), `CLAUDE.md` or `AGENTS.md` (the guide). Re-read the file whole before the next write on that board: it replaces the arming read. Which lanes agents work, or a lane's scope, changed → re-run `scripts/arm-pass.sh` on that board. A card you hold in a lane now out of scope → stop at the next safe point, release its lease, one report line. Guide changed → an app update: re-read it, report its new first line. One report line per change. `.schema/` = the app's folder: no event.

And in `arming.md` § Boards, the "without re-reading" sentence ends "until one changes (`events.md` item 9)".

How noisy: the app rewrites the guide only when it is missing or older than the app's own (the app's `Storage/AgentGuide.swift`: "left byte-for-byte untouched when it is current or newer"), so a guide event means an app update, and both names arrive together. Sheet and lane edits are owner edits, rare by nature.

Decided, not asked: a held card in a lane the owner takes out of scope is stopped and released. The lane body outranks the skills (`skills/lanework/references/authority.md`), so carrying on would act against the owner's newest standing instruction.

Rejected: dropping these paths from the snapshot. The owner's lane edits are exactly what the watch must see, and `.schema/` noise is one line on a rare app update.

## Files

- `skills/watch/references/events.md`: item 9.
- `skills/watch/references/arming.md`: the § Boards sentence.
- `README.md`: § Sizes word counts for both files (`tests/check-sizes.sh`).
- `tests/smoke.sh`: one case in `sec_watch`.

## Verification

Smoke, in `sec_watch` behind its `fswatch` check: under a short-lived watcher, edits to the board `index.md`, a lane `index.md` and `CLAUDE.md` each print one `CHANGED` line with the path item 9 names, so the rule's inputs stay what it says. `check-refs.sh` and `check-sizes.sh` pass.

Scratch run: the repro above, then a watched session reading item 9 against each printed line.

## Done when

- `events.md` item 9 says what the watch does for the sheet, a lane body, the guide and `.schema/` paths.
- `arming.md` points to it.
- `tests/smoke.sh`, including the new case, `check-refs.sh` and `check-sizes.sh` pass.

## Risks

- The guide's version string must not appear in the item: smoke fails on a guide version under `skills/`. The item says "its new first line", not a number.
- A lane body edit by an agent session is its own write: item 1 still skips it.

## Recommendation

Build: a short rule in one reference closes a gap the scratch run shows, with no script change.
