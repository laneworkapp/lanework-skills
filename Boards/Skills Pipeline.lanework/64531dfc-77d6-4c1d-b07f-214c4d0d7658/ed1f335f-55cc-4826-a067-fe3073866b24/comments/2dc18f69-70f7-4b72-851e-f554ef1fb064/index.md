---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:22:56Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:22:56Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: every shell reader and drop of `waiting` and `claimed` takes the shared key rule in one change, after the restamp fix lands**

- **Approach**:
  - **One rule, the one the restamp fix adds.** The key test is `fm_key` from `lib.sh`, spliced as the function alone (`FM_KEY_FN`), never a second pattern per script. It beats refusing a card with a spaced or quoted key: the validator passes `waiting :`, `"waiting":`, `claimed :` and `"claimed":` (run on a scratch card), and `order` and `modified` already go this way.
  - **In scope, all together.** Drops: `post-ask.sh` (`waiting`), `settle-question.sh` (`waiting`), `resolve-ticket.sh` `restamp` (`claimed`), `lease.sh` `write_card` (`claimed`). Readers: `settle-question.sh` `waiting_comment`, `frontier.sh` `waiting_set`, `has_waiting` in `arm-pass.sh` and in `lint-waiting-clears.sh`, `lease.sh` `read_claim`, and the `waiting` and `claimed` tests of `lint-leases.sh`. One left out is the split again: `lease.sh` would hold a `claimed :` lease that `lint-leases.sh` reports as a working card with none.
  - **What lands is the plain line.** A drop removes every spelling with its block lines, and the writer writes one canonical key. The old spelling is not kept.
  - **Two keys on one card read as two plain keys read today.** `waiting_comment` takes the last, `has_waiting` any, `read_claim` all the text with the first holder. No new rule for a doubled key.
  - **Line ends stay as each program has them.** The programs that drop a CR today still do, the others still do not.
  - **The body states what is wrong per script**, each reproduced on a throwaway board: the second `waiting` from `post-ask.sh`; `settle-question.sh` settling a card with `waiting :` as if it had none and leaving the key; `lease.sh stake` writing a second claim beside another session's `claimed :`.
- **Not**:
  - Not a wider key test over a value read still anchored on `^waiting:`. In `frontier.sh` an empty `waiting :` would then read as set, because the whole line is taken as the value. The value is what follows the first colon.
  - Not `FM_KEY_AWK` whole in `read_claim` or `write_card`. Its CR rule would make `lease.sh` read and write a CRLF card it refuses today.
  - Not a drop without its reader, in either order. In `lease.sh` and `resolve-ticket.sh` that removes another session's claim unread.
  - Not `created`, `kind` or `title` in `lint-leases.sh`. Their reading stays as the `by_read` table holds it.
  - Not `lint-stamps.sh`. One pattern there covers `created`, `modified` and `waiting`; moving one of three splits the program. A card of its own, named in the body.
  - Not `migrate-asks.py`. It reads `waiting :` and misses `"waiting":`, in Python with its own reader. It goes to [the two Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) or a card beside it.
  - Not a rule for two `claimed` keys held by two sessions. It exists today with two plain keys.
- **Split and order**: one worker, one branch, tests first in their own commit, red. Starts only after [the restamp fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) has merged: it adds `FM_KEY_FN` and rewrites the same awks in four of these scripts. Also after [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc), which edits `post-ask.sh` and `lib.sh`. Not tied to 18debd69, 87be3b6d or a02ebda3. The proposal is written against main with the restamp fix in, not before.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: adversarial. Trigger: concurrency. The lease reader and its drop change, and a mismatch between them removes another session's claim with no failing case on a plain board.
- **Verify**:
  - Per script, red then green, on a throwaway board, with `waiting :` and `"waiting":` (flow and block): `post-ask.sh` ends with exactly one `waiting`, canonical, naming the new ask. `settle-question.sh` reads the ask's uuid from it, runs the lint, and the settled card has no `waiting`.
  - `frontier.sh` prints `(waiting)` for both spellings and not for an empty `waiting :`. `arm-pass.sh` and `lint-waiting-clears.sh` read both spellings as a mark.
  - `lease.sh` with another session's live `claimed :` and `"claimed":`: `stake` refused, the file byte-identical; `list` shows the holder; `check` and `release` by the holder work and leave no `claimed` in any spelling. `lint-leases.sh` gives the findings it gives for the plain key.
  - `resolve-ticket.sh` on a card whose own lease is spelled `claimed :`: resolved with no `claimed` left. Held by another session: refused.
  - CRLF card through `lease.sh stake` and `post-ask.sh`: refused, byte-identical, before and after.
  - Plain boards: every script in scope writes and prints the same bytes before and after, stamps and uuids aside.
  - Every output file passes the board validator. `tests/scope.sh main` names the smoke sections.
- **Open calls**: none
- **Back if**:
  - the restamp fix merges without `FM_KEY_FN`, or with a different shape for the function
  - a reader or drop of either key is found outside the list above
  - `lint-leases.sh` cannot take the two tests without changing how it reads `created`, `kind` or `title`
  - a plain board is written or printed differently
  - the doubled-key reading has to change to make a case pass
