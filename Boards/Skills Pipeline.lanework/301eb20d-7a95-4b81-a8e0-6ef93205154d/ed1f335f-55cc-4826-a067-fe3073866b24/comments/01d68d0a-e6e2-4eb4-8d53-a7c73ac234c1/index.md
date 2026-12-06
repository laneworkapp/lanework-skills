---
schema: 1
kind: comment
created:  {at: 2026-12-06T09:22:02Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "board watch"}}
modified: {at: 2026-12-06T09:22:02Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "board watch"}}
---
**COUNSEL: the first record stands against main with the restamp fix in; shaping starts now, on the ten places still matched plain, with two follow-up cards and no open call**

- **Approach**:
  - **[The first record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24/2dc18f69-70f7-4b72-851e-f554ef1fb064) binds as written.** Its first Back-if did not fire: `FM_KEY_FN` is in `lib.sh` as the function alone, and the seven restamps splice it that way. Both cards it waited on are in Done.
  - **Still plain on main `25adfefa`, read in the code.** Drops: `post-ask.sh` (`/^waiting:/`), `settle-question.sh` (`n==1 && /^waiting:/`), `resolve-ticket.sh` `restamp` (`/^claimed:/`), `lease.sh` `write_card` (`/^claimed:/`). Readers: `waiting_comment`, `waiting_set`, both `has_waiting`, `read_claim`, and `lint-leases.sh`, whose `key` is cut at the first colon with blanks and quotes kept. The list equals the first record's.
  - **Nothing else tests either key.** `heal-board.py`, `lanework-merge.py`, `merge-board.sh`, `read-board.sh`, `sign-board.py`, `start-card.sh` and `watch-boards.sh` hold no test of `waiting` or `claimed` (7 files searched, 0 hits). `arm-pass.sh` reads leases through `lease.sh list`, so it follows `read_claim`.
  - **`stamp_lines_ok` stays.** It anchors on the plain key, and it guards only lines the script has just written, which are canonical. No `lib.sh` change is expected from this card; the proposal says so or names the one it needs.
  - **The body's "What is wrong" takes three measured cases**, each rerun by the shaper on a throwaway board. The `post-ask.sh` one holds on main. The lease one is worse than the first record put it: with another session's live `claimed :` or `"claimed":`, `lease.sh stake` exits 0, prints `held` and writes its own block beside the other claim. `lease.sh list` then shows the new holder, and `release` leaves the other session's line. The third is `settle-question.sh` on `waiting :`, read and not yet run.
  - **Sections**: the board sheet names none, so the default order of `work/references/shaper.md` § Proposal applies. The sheet's bar is the files under `skills/`, the verification and a checkable done-when. `## Source` stays last. Each changed script's page under `docs/scripts/` is in Files where a sentence stops being true.
  - **Overlap goes in the body**, as never built in parallel: [lease.sh crashes on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) rewrites `read_claim` and adds a guard in `write_card`, the same lines. Also [Scripts disagree on which lane a title names](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4) (`lint-leases.sh`, `arm-pass.sh`, `resolve-ticket.sh`) and [A refused start-card leaves the card with a rewritten modified stamp](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) (`write_card`). The shaper checks the rest of Approved and Active.
  - **Two follow-up cards, in Issues, linked from the body.** `migrate-asks.py` `waiting_comment` reads `waiting :` and misses `"waiting":`; [the Python restamps card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) was shaped without it and is approved, so it is not reopened. `lint-stamps.sh` never sees a spaced or quoted `waiting`, `created` or `modified`.
- **Not**:
  - Not a repair for a card that already holds two `claimed` keys from this defect. It reads as two plain keys read today, the first holder's. The proposal names it under Risks.
  - Not the `ask` and `created` patterns in `settle-question.sh` `newest_ask`. Other keys, their own reader.
  - Not `LC_ALL=C` on `read_claim`. That is the lease byte card's change.
- **Split and order**: one worker, one branch, tests first in their own commit, red. The lease byte card and this one land one after the other, whichever is built first; the second is rebased on it.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: adversarial. Trigger: concurrency, now measured: a live lease is taken over with exit 0.
- **Verify**: as the first record lists it. The lease case states today's result as its red: `stake` exits 0 and two `claimed` keys are in the file.
- **Evidence**: throwaway board, main `25adfefa`. The board validator exits 0 on cards with `waiting :`, `"waiting":`, `claimed :` and `"claimed":` (4 of 4). `post-ask.sh` on `waiting :`: two `waiting` keys. `lease.sh stake` over a live claim 20 minutes ahead, in both spellings: exit 0, two keys (2 of 2).
- **Open calls**: none
- **Back if**:
  - a Back-if of the first record fires
  - the change needs an edit to `lib.sh` beyond a comment
  - the lease byte card and this one are built at the same time
  - the shaper's rerun of the lease case does not show the takeover
