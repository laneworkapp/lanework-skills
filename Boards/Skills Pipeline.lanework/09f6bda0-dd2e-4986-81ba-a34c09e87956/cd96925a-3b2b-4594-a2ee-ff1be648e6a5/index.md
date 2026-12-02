---
schema: 1
kind: card
title: "A migrate skill that converts old questions to the ask key"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-02T01:30:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T02:32:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T03:02:21Z
---
Owner direction, 2026-12-02: old questions are converted to the `ask` key by a Python script that migrates one board, shipped in a new `migrate` skill. Nothing for this goes into the app. The format and the conversion table are in [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5), § The format, item 6.

## What it is

- **`migrate/scripts/migrate-asks.py <board> [--dry-run]`**: converts one board. Python 3 standard library only. Prints one line per comment it changes or skips, and a count. Exit 0 when nothing is left to do.
- **Two ways to run it**, both documented in the skill:
  - by hand over many boards, with a `find` one-liner the skill prints
  - through the skill: it finds the boards under the project that need migrating, shows the dry run, applies the script, and validates each board after
- **When the harness blocks the write**, the skill stops and gives the owner the exact command line to run themselves.
- **Never commits.** It reports what changed and leaves the commit to the caller.

## Rules the script holds to

- The conversion table on the linked card, exactly.
- Edits only comment files. No file is restamped. Everything it does not convert is byte for byte.
- A second run changes nothing.
- A comment it cannot convert (two labels the same) is left untouched and printed as a skip.
- Refuses a folder that is not a board, and a board with uncommitted changes to the files it would touch unless `--force` is given, so the change is always one clean diff.

## Files under `skills/`

- `migrate/SKILL.md` (new)
- `migrate/scripts/migrate-asks.py` (new)
- `lanework/scripts/lib.sh` only if a shared helper is needed

Also `.claude-plugin/plugin.json` (the skills list), `README.md` (skills table, install commands, sizes), `tests/smoke.sh`, `CHANGELOG.md`, and the board `Skill` label gets a `migrate` value.

## Verified by

`tests/smoke.sh`, on scratch boards built from the before-and-after cases listed on the linked card: each case converts to its expected file; the board validates after; a second run prints no change; `--dry-run` writes nothing; a non-board folder and a dirty board are refused.

## Done when

- The script converts every case in the list and the smoke cases pass.
- The skill finds unmigrated boards under a project and prints the manual command when it cannot write.
- `plugin.json`, the README table and the label value name the new skill.

## Waits on

The format signed off on the linked card. The script can be built before the app reads the key, but must not be run on a live board until an app build that reads it is installed: a migrated question shows no buttons in a build that still reads the body.

## Risks

- **Run too early.** See above. The skill says so before it applies, and names the guide version it expects on the board.
- **A board with several clones** migrated in two places gives conflicting diffs. The skill says to migrate once and commit.
- **The old body reading** now has its one remaining home here, and must match what the app did up to the change. The cases pin it.

## Recommendation

Build after the format is signed off. A new skill is a minor version by the repo rule.
