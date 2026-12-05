---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:43:47Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T16:43:47Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built and verified at `0a308072` on `fix-readers`: the three shell readers and the Python mirror share one line-end and key rule, `cite-as` reads last, and the two scripts that would mix line ends refuse a CR.**

- **Commits**: `6df3d390` tests (red), `c22ca0d9` a pipe fault in two of those tests (an early-exiting `awk` and `head` under `pipefail`), `0a308072` readers, refusals, headers, docs.
- **Fail before**: `cite_as` (`cite_of` empty, `next_cite` re-mints `Q1`), `plan` and `discovery` (exit 0 on a CRLF card), `board_writes` (`no lane "Approved"`). The new `arm_pass` block was run alone, each check separately: every one failed. Its first whole-section red stopped on my own invalid fixture and counts for nothing.
- **Pass after**: `cite_as` 13, `plan` 21, `discovery` 50, `board_writes` 32, `lint_waiting` 25, `arm_pass` 61. `check-refs`, `check-sizes`, `bash -n` pass.
- **Not run**: every other section and the full smoke (machine load; the lead's combined run).
- **Identity**: `read-board.sh`, `arm-pass.sh`, `frontier.sh`, before this card against after it: 44 throwaway boards with no CR, duplicate, spaced or quoted key, 132 runs, 0 differences.
- **Shape found**: a key both quoted and spaced (`"title" : x`) is refused by the validator; the readers read it anyway. Each shape alone passes it.
- **Seen, not changed**: `resolve-ticket.sh` appends a CRLF `--resolution` file as written, as before this card (`settle-question.sh` strips the CR).

Inventory rerun, today and built, on throwaway boards. Every written file had 0 CR lines; no lane or board file changed.

| script | CRLF lane, LF card: before, after | CRLF card and lane: before, after |
|---|---|---|
| `move-card.sh` | refused, writes | refused, refused |
| `start-card.sh` | refused, starts | refused, refused (`lease.sh`) |
| `claim-ticket.sh` | refused, claims | refused, refused (`lease.sh`) |
| `file-card.sh` | refused, new LF card | refused, new LF card |
| `resolve-ticket.sh` | refused, writes | refused, refused (CR guard) |
| `settle-question.sh` | refused, writes | refused, refused (CR guard) |
| `file-ticket.sh` (with `--depends`) | refused, new LF files | refused, new LF files |
| `file-question.sh` | refused, new LF files | refused, new LF files |
| `file-record.sh` | refused, new LF card | refused, new LF card |
| `lease.sh stake` | writes the LF card, same | refused, refused |
| `label-card.sh` | writes the LF card, same | refused, refused |
