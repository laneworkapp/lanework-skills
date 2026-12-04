---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**The fault reproduces: under the system Python 3.9.6, a Trello description `first\rsecond` is written to the CSV unquoted, and Python 3.14 quotes it.**

**Decided**: `to_csv` in both converters turns `\r\n` and lone `\r` into `\n` in every cell. Obsidian gets the same line only to keep the two copies identical, because its input is read with universal newlines.
**Rejected**: `QUOTE_ALL` or a custom writer, because it changes every expected CSV and still leaves a bare `\r` inside a card body.
**Evidence**: The same export was converted with `/usr/bin/python3` and with Python 3.14, and `od -c` was run on each output. Under 3.9 the cell is unquoted. Under 3.14 it is quoted. The app's reader ending a record on a bare `\r` is read from `CSVDocument.swift`, not run.
