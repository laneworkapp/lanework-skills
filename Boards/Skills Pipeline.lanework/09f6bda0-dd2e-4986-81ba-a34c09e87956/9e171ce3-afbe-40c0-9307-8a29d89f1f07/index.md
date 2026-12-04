---
schema: 1
kind: card
title: "A lone carriage return in a Trello description breaks the CSV under Python 3.9"
order: 3072
labels: [{text: "import", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:35Z
---
This card makes both import converters write a cell holding a lone carriage return so that the app reads it as one cell, under the macOS system Python too.

## What is wrong

Both converters write with `csv.writer(buf, lineterminator="\n")`. Python 3.9.6, the macOS system Python, does not quote a field that holds a lone `\r` and no `\n`. Newer Pythons do. The app's CSV reader (`Lanework/Interchange/CSVDocument.swift`) ends a record on a bare `\r` outside quotes, so the row splits and the import fails. The app side is read from the Swift source, not run.

## Repro

A Trello export under `mktemp -d` with a card `desc` of `first\rsecond`, converted with `/usr/bin/python3 trello-to-lanework-csv.py`. `od -c board.csv` shows `C , f i r s t \r s e c o n d ,` unquoted. Under Python 3.14 the same cell is written `"first\rsecond"`.

## Proposal

`to_csv` writes every cell with each `\r\n` and each lone `\r` turned into `\n`, before the writer sees it. Every Python then quotes the cell, and the card body gets plain Markdown line breaks, the line ending a board file uses. That is one line in each script's `to_csv`.

Normalising was chosen over quoting the `\r` with `QUOTE_ALL` or a custom writer. Quoting would change every expected CSV byte for byte, and it would still put a bare `\r` inside a card body.

The Obsidian converter reads its board and notes with universal newlines, so a `\r` cannot reach its cells today. It gets the same line so the two copies of `to_csv` stay identical.

## Files

- `skills/import/scripts/trello-to-lanework-csv.py` `to_csv`: normalise line endings per cell.
- `skills/import/scripts/obsidian-kanban-to-lanework-csv.py` `to_csv`: the same.
- `skills/import/references/mapping.md`: one line in the shared paragraph at the top, `line endings in cells written as \n`.
- `tests/import-case.py`: a new case, below.

## Verification

- `tests/import-case.py`: convert an inline Trello export with a card `desc` of `first\rsecond` and a comment text of `a\r\nb`. Assert that `board.csv` holds no `\r` byte, and that `csv.reader` reads back the card body as `first\nsecond` in the expected number of rows. Run `must_be_valid` on it. smoke already runs `import-case.py` under `/usr/bin/python3` and the PATH's `python3`, so the 3.9 case is covered.
- The expected CSVs in `tests/fixtures/import/expected/` are unchanged, because the fixtures hold no `\r`.
- `tests/smoke.sh` passes.

## Done when

- Under `/usr/bin/python3`, a Trello cell holding a lone `\r` comes out with that `\r` as `\n`, inside quotes.
- The new `import-case.py` case passes under both Pythons in smoke.

## Risks

A `\r` meant as content inside a card body is lost. Markdown gives it no meaning, and the app writes `\n` itself.

## Recommendation

Build, together with [eebb98e6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/eebb98e6-7b61-4e06-8765-1ab0cc7227b1): both change `trello-to-lanework-csv.py`, `mapping.md` and `import-case.py`, and one build can run the import checks once.
