---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:59:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:59:57Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: migrate skips a comment whose key would be malformed or whose option label the old app may have counted differently, merged to main as `1e5656cc`.**

- **What changed**: `skills/migrate/scripts/migrate-asks.py` and `skills/migrate/references/rules.md`, the README sizes, and five fixtures under `tests/fixtures/migrate/` with their cases in `tests/smoke.sh`.
- **Fail-before**: on the unchanged script the new cases stopped at `migrate case blank_text: not its after.md`. After: `--only migrate` 12 passed, and the 22 converted comments pass `ask-key.py check` ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c/6f1c1798-6764-4350-9f0a-4e70ea892e25), APPROVE; [build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/14d99921-2332-4592-8b6b-17758dfa012c/5dde8031-552a-478b-a6d0-4e0e9278b8e6)).
- **Gate**: full smoke on `dbd24cc2`, six groups in parallel, all exit 0: 544 passed, 0 `not ok`. Main then moved by board commits only; the rebased head `1e5656cc` has an empty non-board diff against `dbd24cc2`.
- **Left open**: three review notes are filed as cards: grapheme extenders the joiner test misses, the doubtful-label skip being broader than needed with its rules row, and the fixture diff that smoke hides on macOS.
