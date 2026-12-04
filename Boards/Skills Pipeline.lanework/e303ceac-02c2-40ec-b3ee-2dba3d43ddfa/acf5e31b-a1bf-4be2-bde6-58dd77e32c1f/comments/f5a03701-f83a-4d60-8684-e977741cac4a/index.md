---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:30:15Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:30:15Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Fixer plan and decisions (branch card/clear-waiting).**

- **Decided**: drop `--clear-waiting`, its `CLEAR` variable, awk branch, header and usage text from `move-card.sh`; drop the `waiting` removal and both header mentions from `resolve-ticket.sh`; `writing.md` names `settle-question.sh` as the one script that drops `waiting`.
- **Decided**: smoke asserts the opposite in three sections: plan (resolve case, plus a Blocked ticket wearing its own block-form `waiting` that keeps it when unblocked), board_writes (`--clear-waiting` exits 2 with nothing written, a plain move keeps `waiting` byte for byte), lease P5 (resolve keeps `waiting`, drops `claimed`). No new section.
- **Checked**: no caller of `--clear-waiting` anywhere under `skills/`, `tests/`, `README.md` or `scripts/` outside those cases; `settle-question.sh` untouched.
