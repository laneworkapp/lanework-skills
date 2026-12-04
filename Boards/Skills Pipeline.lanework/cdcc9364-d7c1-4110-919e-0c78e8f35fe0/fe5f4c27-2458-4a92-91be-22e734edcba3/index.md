---
schema: 1
kind: card
title: "Watch item 9 does not link the lease release, names the guide without the board prefix, and leaves the report count unclear"
order: 3072
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T09:04:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T09:04:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Three wording gaps in the watch's rule for an edited sheet, lane body or guide leave a reader to guess.

## What is wrong

Item 9 of `skills/watch/references/events.md` ("Sheet, lane body or guide changed") has three small gaps.

- It says "stop at the next safe point, release its lease" without saying where the lease rule lives. The repo's one-topic-one-file rule says to link: the rule is in `lanework/references/writes.md` § Lease, and the release step is also written in `skills/watch/references/responding.md` ("Release when the card is handed to a gate or done").
- It names the guide bare, as "`CLAUDE.md` or `AGENTS.md`", while the sheet and the lane body carry the `<Board>.lanework/` prefix that the watcher prints (`CHANGED Item9.lanework/index.md` in the smoke log). A guide event reads `<Board>.lanework/CLAUDE.md`, and a reader matching on the item's text sees a different shape.
- It ends "One report line per change." The guide is written at two names, kept identical, so one app update changes both files together. The item does not say whether that pair is one report line or two.

## Proposal

- Link the lease release: "release its lease (`lanework/references/writes.md` § Lease)".
- Write the guide paths with the prefix: `<Board>.lanework/CLAUDE.md` or `<Board>.lanework/AGENTS.md`.
- Say that CLAUDE.md and AGENTS.md changing together is one change and one report line.

## Files

- `skills/watch/references/events.md`: item 9.
- `README.md`: the watch word counts.

## Verification

`tests/check-refs.sh` finds the new citation, `tests/check-sizes.sh` passes, and `tests/smoke.sh` is unchanged.

## Done when

- The lease release in item 9 links its one home.
- The guide is named with the board prefix the watcher prints.
- The item states whether the pair of guide files makes one report line or two.

## Risks

- The extra words grow the file, and the README count must follow.

## Source

A note from the review of [Watch has no rule for an edited lane body, board sheet or guide](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463).
