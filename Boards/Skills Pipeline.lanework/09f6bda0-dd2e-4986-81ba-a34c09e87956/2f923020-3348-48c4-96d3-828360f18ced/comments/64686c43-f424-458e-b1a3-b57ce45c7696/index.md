---
schema: 1
kind: comment
created:  {at: 2026-12-06T17:33:35Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T17:33:35Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Stopped at a counsel Back-if: the gate refuses 29 files the app wrote, on the app repo's boards. Built up to that point: the module at `e5abadc5` on `gate-part1`.**

- **Back-if fired**: "the count finds a refused file that only the app or a shipped script wrote". The count ran the real module on copies of every board on this machine.
  - Each of the 29 has a `modified` stamp with no `by` (the app's mark).
  - 19 are single-quoted titles, 9 are titles folded onto a second line at about 80 columns, and 1 is a plain title holding ` #`.
  - 5 are on the app repo's live pipeline board (of 17,956 files). The other 24 are on its archived boards.
  - All are titles stamped between July and September 2026. Reasoned: an older app writer.
- **Rest of the count**: this repo's four boards, 3262 files, 0 refused. The site, blog, docs, hub, tut, marketing, home and aup boards, 0 refused. Twenty boards outside Lanework, 5299 files, 1 refused (agent-written).
- **Agent-written rate**: the highest is 0.3% on one board (2 of 632), under the one-in-a-hundred line.
- **Fail-before**: `tests/smoke.sh --only shape` at `d2691dd5` (tests only) stopped with `shape: no lanework/scripts/frontmatter.py`.
- **At e5abadc5**: `--only static,shape` passed 11 cases, then stopped on the unbuilt wrapper case (`fm_spans: command not found`).
  - Static: 8 of 8.
  - Shape case 9: all 40 shape.tsv rows get their verdict.
  - Shape case 10: 33 accepted, app-written, founded and filled-template files pass, read as the board validator reads them, and the control is named.
  - Shape case 11: the TRANSCRIBED block is byte-equal to `ask-key.py`'s.
- **Departed from the card**: the reader is copied, not moved (plan record). The rule ids beyond the card's list are `byte-order-mark`, `frontmatter-delimiters`, `mixed-line-ends`, `stray-text` and `unreadable`.
- **Not built, held at the stop**: the `lib.sh` wrappers, the `docs/scripts` page and index row, and the evidence of no behaviour change. The module has no caller.
- **Not verified**: the full run, which is the lead's (`lib.sh` and `frontmatter.py` map to `full`).
- **Attached**:
  - [the count](attachments/78b42466-19cf-44f0-8703-2ed91945e056/blob.txt): per repo and per app board, by rule and by last writer.
  - [fail-before](attachments/13ee415d-8803-4bfc-9142-ae3429bcbd61/blob.txt): the shape section with no module.
  - [at the head](attachments/9d3d1fba-16c3-49b8-8987-233759f4e9c4/blob.txt): static and shape.
