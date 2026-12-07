---
schema: 1
kind: card
title: "The skills look for the board scripts in .schema/bin; the app moved them to .bin (guide v137)"
order: 1024
labels:
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-07T05:41:02Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T05:41:02Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The app moved the board scripts from `.schema/bin/` to `.bin/`, so on an updated board the skills no longer find the validator or the board's healer.

## What changed

Landed in the app repo as `4a5a18acd` (reported by the app's watch session; commit seen there, contents not yet read here): guide v137, heal v14, validator v12; the guide's core is short, with reference files in `.agentguide/`.

## What breaks

- `file-card.sh`, `label-card.sh` and `move-card.sh` look only at `.schema/bin/`: on an updated board they print a note and write **without validating**.
- `heal-board.py` looks for the board's own healer at the old path.
- `founding.md`, `writes.md`, `healing.md` and `merge/references/rules.md` give the old path or may.

## Wanted

- Scripts and text find `.bin/` first, and still work on a board that has only `.schema/bin/`.
- Every skill read against the new guide and its `.agentguide/` files; the guide stamp in `CLAUDE.md` and the fixtures refreshed.
- Port heal v14 (the `\xNN` spelling came in v13).
