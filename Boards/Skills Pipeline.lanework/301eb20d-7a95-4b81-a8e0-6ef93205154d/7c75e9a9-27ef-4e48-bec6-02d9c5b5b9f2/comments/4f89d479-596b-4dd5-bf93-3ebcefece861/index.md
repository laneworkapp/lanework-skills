---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:57:12Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:57:12Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written, recommend Build**

- **Body corrected.** The first body said the migration may convert an ask it should not. Reproduced on main with the function loaded from the script: `waiting_comment` returns the uuid for `waiting:` and `waiting :`, None for `"waiting":` and `'waiting':` in flow and block form. The effect is the reverse: an old no-options question to a named handle is left alone with no `convert` and no `skip` line. Nothing is wrongly converted.
- **Repeated key reproduced.** With `waiting` twice, plain or mixed with a quoted one, the first entry's id wins where the app reads the last.
- **Plan as counsel ruled.** A mirror of `fm_key` inside `migrate-asks.py`, last entry wins, docs in `rules.md` and `docs/scripts/migrate.md`, cases in `sec_migrate`; no shared module, not merged into the shell card.
- **Overlap.** None to fold. The Approved leftovers card edits a comment in the same script and `tests/smoke.sh` is shared with the shell card: either order, a rebase.
- **Open calls**: none. Nothing posted, moved or staked; no test run.
