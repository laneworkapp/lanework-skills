---
schema: 1
kind: card
title: "A lone carriage return in a Trello description breaks the CSV under Python 3.9"
order: 17408
labels: [{text: "import", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:55Z
---
## What is wrong

Both converters write with `csv.writer(buf, lineterminator="\n")`. On the macOS system Python (3.9.6) that does not quote a field holding a lone `\r`; newer Pythons do. The app's CSV reader ends a record on a bare `\r`, so the row would split and the import fail with a line like `second is not a kind`. The app-side effect is from reading its Swift reader, not from a run.

## Repro

Trello export with a card description `first\rsecond`, converted with `/usr/bin/python3 trello-to-lanework-csv.py`. `od -c` on `board.csv` shows the `\r` unquoted.

## Files

- `skills/import/scripts/trello-to-lanework-csv.py:279`
- `skills/import/scripts/obsidian-kanban-to-lanework-csv.py:274`
- App side: `Lanework/Interchange/CSVDocument.swift:94-105`

## Done when

A cell with a lone `\r` is quoted or the `\r` is normalised to `\n`, under Python 3.9 as well. `tests/import-case.py` covers it and runs under `/usr/bin/python3`.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
