---
schema: 1
kind: comment
created:  {at: 2026-12-02T04:50:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T04:50:45Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. The migrate skill is on `main` in commits `d62f42c6`, `45677f43` and `4a01c7e6`.

- **Built**: `skills/migrate/` with `SKILL.md`, `references/rules.md` and `scripts/migrate-asks.py`, fixtures under `tests/fixtures/migrate/`, a smoke section, the plugin manifest entry and the README rows.
- **Reviewed**: rejected in round 1, approved in round 2. Round 3 added three fixtures the reviewer named and was read by the lead, not re-reviewed.
- **Evidence**: full smoke on merged `main`, six parallel groups, all exit 0, 502 passed (migrate section included). The reviewer ran it on scratch copies of 47 boards: 1,259 comments converted, 3 skipped, every board validates, a second run converts 0.
- **Lead calls, open to the owner**: a comment that is a question only by its question mark is skipped for a hand check; a file with a byte-order mark or CRLF endings is read as the app reads it.
- **Not yet**: the script must not be run on a live board until an app build that reads the key is installed.

Changelog: A new migrate skill converts a board's old-style questions to the new question format in one step, with a dry run first and the board checked afterwards.
