---
schema: 1
kind: comment
created:  {at: 2026-12-04T19:01:25Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T19:01:25Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence (fixer), branch `card/ask-loss-line`, head 35768e13.**
- FAIL-BEFORE: with the test commit on the unchanged script, `merge-case.sh` modes merge, rebase and nodriver each exit 1 with `ask: the earlier key is not in the merge comment` (old wording, no stamps). The equal-stamp row sits after that check, so it ran green only after the fix.
- PASS-AFTER: modes merge, rebase, nodriver exit 0; merge comment reads `Comment <id>: kept the later ask (<stamp>, <name>); the earlier (<stamp>, <name>) is below.`, equal-stamp case shows the same stamp twice with ours kept (alice in merge, bob in rebase and A in nodriver).
- `smoke.sh --only merge`: 20 passed. `--only static,versions`: 11 passed. check-sizes: 61 rows, 0 wrong (rules.md 2,268; merge total 2,647). check-refs: 290 references, 0 missing.
- Raw output: the scratchpad build dir `ask-loss-line`.
