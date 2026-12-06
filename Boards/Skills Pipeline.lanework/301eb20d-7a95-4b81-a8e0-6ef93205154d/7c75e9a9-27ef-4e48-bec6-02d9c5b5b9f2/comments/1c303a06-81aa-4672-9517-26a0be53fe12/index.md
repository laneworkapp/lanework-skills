---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:55:13Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:55:13Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `migrate-asks.py` names a key by a mirror of `fm_key` and reads the last `waiting`; its own small change, not merged into the shell card, and the body's stated effect is corrected**

- **Approach**:
  - **The effect is the reverse of what the body says.** Run on main `4cbe68b5`, the functions loaded from the script: `waiting_comment` returns the uuid for `waiting:` and `waiting :`, and `None` for `"waiting":` in flow and in block form (2 of 2). `convert` on an old question that opens with a named handle and has no options then returns nothing: the open ask is left alone, with no `convert` and no `skip` line. Nothing is converted that should not be. The body's "What is wrong" says this, with the run.
  - **Where it bites**: only the rules row "no options, opens with a named handle, the card's `waiting.comment` = this comment". Asks with options and `@anyone` asks never read `waiting`.
  - **One key rule, mirrored.** A small function in `migrate-asks.py` with `fm_key`'s rule from `lib.sh`, its comment naming it: the text before the first colon, blanks before the colon dropped, one pair of quotes dropped, a line that starts with a blank never a key. The same shape [the Python restamps card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) rules for its two scripts. No shared Python module.
  - **`waiting_comment` tests the key by it.** The block lines and the cut of the comment id stay as they are.
  - **A repeated `waiting` reads from its last entry**, as the validator and the shell readers' `fm_last` do. Today all entries are joined and the first id wins. With the wider rule a card can hold `"waiting": <old>` beside `waiting: <new>` as one key twice, so the choice has to be the app's.
  - **Docs in the same change**: the `waiting` row of `skills/migrate/references/rules.md` and the Reads row of `docs/scripts/migrate.md`, a few words each.
- **Not**:
  - Not merged into [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24). That card is shell on `FM_KEY_FN`, approved as shaped, and under adversarial review for the lease. This is one Python reader in another skill. They share no file but `tests/smoke.sh`, in different sections.
  - Not the `ask` test in `convert`. It already takes a quoted and a spaced key.
  - Not reading the awk text out of `lib.sh`. The script reads `lib.sh` for the guide floor only.
- **Split and order**: one worker, one branch, the red cases in their own commit first. No order against [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) or [the Python restamps card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711): either side lands first and the other is rebased over `tests/smoke.sh`.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: standard. A missed read leaves a comment as it was, and a dry run comes first.
- **Verify**, on a throwaway board, in `sec_migrate`:
  - Red today: an old no-options question to a named handle, on a card with `"waiting":` and one with `'waiting':`, flow and block, is planned as "ask with no options".
  - Red today: a card with two plain `waiting` keys, the old question named by the last one, converts; the one named only by the first does not.
  - Green before and after: `waiting:` and `waiting :` convert; a named-handle question nothing points at stays untouched; every existing migrate case.
  - The converted board passes the board validator. `tests/scope.sh main` names the sections (its map today: `guide_floor`, `label_kinds`, `migrate`, `usage_guard`, with static).
- **Open calls**: none
- **Back if**:
  - the last-entry read changes an existing migrate case
  - another reader of a card or comment key in `migrate-asks.py` turns out to take the plain spelling only
  - [the Python restamps card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) lands with a shared Python key function instead of one per script
