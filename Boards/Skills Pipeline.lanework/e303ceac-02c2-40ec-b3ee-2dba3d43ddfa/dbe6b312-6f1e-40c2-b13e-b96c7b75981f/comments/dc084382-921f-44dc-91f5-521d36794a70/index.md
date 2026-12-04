---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:06:03Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:06:03Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Plan: rewrite `read-board.sh` as one `python3 -B` pass, carrying the tie and title fixes of 4c53814c and cc107d32**

- **Consumers of the output** (grep of the repo, `Boards/` aside): no script parses it. `tests/smoke.sh` reads it in `sec_founding` (counts `^== ` lines), `sec_arm_pass` pick-order block (card lines with priority suffixes, exact regexes), `sec_cite_as` (`Q1: Pricing  [id]`), `sec_usage_guard` (exit codes 2, 2, 1), and the `bash -n`/header sweep in `sec_signature`. Agents read it per `lanework/references/reading.md`, `lanework/SKILL.md`, `work/references/sweep.md`, `plan/references/sessions.md`, `discovery/SKILL.md`.
- **Kept byte for byte**: usage line, argument checks, exit codes, the board line, `== <lane> (order <o>)` lines, `   %-8s <title>  [<id8>]<suffix>` card lines, `order` and board `id` printed raw as `fm_value` reads them, missing `order` as `999999999`, the priority suffix from one `priorities_of` run, passed as a `<(...)` file and joined by card folder name.
- **Changed, as the bodies call for**: sort key (missing or non-numeric `order` last, numeric `order`, folder name) for lanes and cards; titles and `cite-as` from `heal-board.py`'s `Doc`, whitespace runs collapsed to one space, escapes decoded; a file `Doc` cannot read falls back to the `fm_value` line read.
- **Not touched**: `lib.sh` helpers (`strip_quotes`, `fm_value`), `arm-pass.sh`, `reading.md`.
- **Tests first**: one contiguous block of cases in the pick-order part of `sec_arm_pass`: card ties vs `arm-pass.sh`, lane ties, a folded title, a tabbed title, a byte-order mark and broken frontmatter, 1200 cards under 5 s. Run against the unchanged script for FAIL-BEFORE, then the fix, then `--only arm_pass,founding,cite_as,usage_guard,signature`.
- **Scratch run**: a generated 1229-card board under `mktemp -d`, old and new output compared as sorted line sets and by time.
