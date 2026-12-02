---
schema: 1
kind: card
title: "A card or lane file that starts with a byte-order mark reads with no title and no order"
order: 1024
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T10:49:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T10:49:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Found while building [The arm pass skips a comment file that starts with a byte-order mark](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2893395d-b7eb-4fba-8a8e-d6d519b5eeb3), and left out of that card as outside its scope.

## What is wrong

`fm_value` in `skills/lanework/scripts/lib.sh` reads a frontmatter key by matching the opening `---` on line 1. A file that starts with a byte-order mark does not match, so every key reads as empty.

## What it costs

A card or lane `index.md` saved with a mark reads with no title and the fallback order (999999999) in every script that uses `fm_value`: board reads, lane lookups, sorting. The file is not reported, it just sorts last with a blank title.

## Fix, if taken

Drop a leading mark in `fm_value` (and any sibling reader in `lib.sh` that opens a file the same way), the way `arm-pass.sh` now does. One smoke case: a marked card and a marked lane read the same as unmarked ones.

## Not checked

How often an editor writes a mark into a board file. The app does not; a Windows editor or a tool that re-encodes might.
