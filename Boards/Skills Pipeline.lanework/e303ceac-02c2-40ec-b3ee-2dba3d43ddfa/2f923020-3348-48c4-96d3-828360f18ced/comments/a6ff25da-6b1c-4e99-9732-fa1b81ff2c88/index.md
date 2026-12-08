---
schema: 1
kind: comment
created:  {at: 2026-12-06T17:22:59Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T17:22:59Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: part 1 only, the gate module, its fixtures and one smoke section, with no script's behaviour changed.**

- **Module**: `skills/lanework/scripts/frontmatter.py`. A line recognizer (accepted, or refused as rule id and file line, plus each top-level key's line span) and the validator's reader, copied byte for byte from between the TRANSCRIBED markers of `work/scripts/ask-key.py`.
- **Choice: copied, not moved.** Today `ask-key.py` runs alone in a tree without `lanework/scripts/` (the migrate lone-install cases in smoke), so loading the module from it would change its behaviour. A smoke case pins the two copies byte-equal. The move belongs with the part that re-seats the readers.
- **Choice: backstop.** After the line rules pass, the module runs the copied reader over each key's span. A file that reader refuses is refused as `unreadable` at that key's first line. So an accepted file always reads as the validator reads it.
- **Choice: rule ids beyond the card's list.** These cover the accepted form's edges, which have no rule of their own: `byte-order-mark` and `frontmatter-delimiters` (the validator's own keywords), `mixed-line-ends`, `stray-text` (a line or a tail the shape has no place for) and `unreadable` (the backstop).
- **Splice**: not in this part. The START scope names the gate and the values.
- **CLI**: `check <file>...`, `spans <file>`, `values <file>`. The `lib.sh` wrappers sit in one block at its end, and no script calls them.
- **Fixtures**: `tests/fixtures/shape/accepted/`, `refused/` and a shape table (fixture, rule, line).
- **Smoke**: a new `shape` section. It runs every refused fixture under its rule and line. Accepted, app-written, founded and rendered-template files must pass, with values equal to the board validator's reading.
- **Order**: test commit first, then a FAIL-BEFORE run, then the module and a PASS-AFTER run.
- **Owed beyond this part**: the full run. `lib.sh` maps to `full`.
