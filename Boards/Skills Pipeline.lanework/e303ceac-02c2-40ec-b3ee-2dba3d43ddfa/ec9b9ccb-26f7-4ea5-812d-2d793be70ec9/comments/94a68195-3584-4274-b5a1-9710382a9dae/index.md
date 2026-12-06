---
schema: 1
kind: comment
created:  {at: 2026-12-05T20:00:56Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T20:00:56Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: one walker in `lib.sh` for the `created.by` map; both scripts call it; a new smoke section holds the one shape table.**

- **Reader**: `BY_READ_AWK` in `lib.sh`, spliced like `BY_KIND_AWK`. `by_read(blk)` walks `created` then `by`, entry by entry (flow and block, line ends kept): sets the session, the name, a garbled flag (the counsel record's closed list) and the block for `by_kind` (by's `session` and `name` entries cut, line ends to blanks). `by_app()`: the `merge` and app-name exceptions, clean values only.
- **Key rule**: one ERE piece in `lib.sh`, spliced into `by_kind` and the walker as regex text; every kind row to stay as it is.
- **`arm-pass.sh`**: `by_val`, the `name: board` and `kind: agent` patterns go; the session field escaped so it holds no `|` or line end and two values stay two.
- **`lint-leases.sh`**: the session, name and kind patterns go; the session through `show_name`; stage 1 under `LC_ALL=C`; the `at` read on the cut block.
- **Cases**: one table in a new section `by_read` (outside both script sections, per the counsel record), three checks a row: the reader called directly, the `unstaked` line, the `worked without a lease` line, under `LC_ALL=C` and `en_US.UTF-8`. Writer shapes captured at the baseline and compared byte for byte. A static case for the patterns. Scope map rows for both scripts name the new section.
- **Order**: cases, then FAIL-BEFORE at the branch base, then reader, scripts, headers, docs.
