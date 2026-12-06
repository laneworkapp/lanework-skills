---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:26:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:26:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a fault, fixed by order: `start-card.sh` makes every refusal it can know from the card and the START file before the stake; the stamp is never restored, and what a later failure leaves is documented**

Read from `main` at `88fea03f`. `lint-ask.sh` run on two bare bodies; no lease script, no start, no smoke section run.

- **Found**:
  - **It is a fault, in `start-card.sh`, not in the lease.** A stake and a release each restamp `modified` by design (`lanework/references/writes.md` § Lease). The fault is that the stake comes before two refusals the script could already see.
  - **Refusal 1, the card**: `move-card.sh` refuses a card the board's validator fails as read. Reached after the stake: two restamps.
  - **Refusal 2, the record**: `post-comment.sh` refuses a body `lint-ask.sh` fails or calls a look-alike. A START body with an `Options:` line over a list passes the first-line check and draws `warning: look-alike` (measured). The path from there is read, not run: stake, move, refusal, move back, release, so four restamps and a new `order` stamp by this call.
  - A card with no frontmatter is already refused by the stake, nothing written.
- **Approach**:
  - **The pre-check is the fix, not an option.** Before the stake: the validator on the card as read, only when a move is due (a re-start moves nothing and starts as today), and the same lint verdict `post-comment.sh` would give the START file. Exit 1, nothing written, each message in the wording of the script that refuses today. Retired keys alone (`DEPRECATED`, validator exit 0) still start. No validator on the board: no card check, as `move-card.sh`.
  - **No restore.** After a failure the script could not foresee (a race, a failed `mv`, a lost lease, a signal), `modified` stays restamped: a lease write did land, and every stamp comes from the clock. One sentence says so, in the `start-card.sh` header, linked from the Writes line of § Lease.
  - **Body**: the pre-check moves out of "optional"; Files gains `docs/scripts/work.md` (the exit 1 rows of `start-card.sh`) and the README sizes; Done when names both refusals.
- **Not**:
  - Writing the old stamp back. It is a typed stamp, a third write with no lock shared with the app, and it would overwrite a stamp another writer landed between stake and release.
  - Lease writes that skip `modified`. A merge keeps the later `modified`, so `claimed` would lose to an older side. A change of the lease design, not this card.
  - The validator inside `lease.sh stake`. It would change the lease for every caller.
  - A dry-run flag on `move-card.sh`, or a helper in `lib.sh`. New surface, and `lib.sh` makes the run `full`. The smoke cases below hold the two scripts together.
  - `plan/scripts/claim-ticket.sh`. Its own move runs no validator, and its aborts after the stake are races.
- **Split and order**: one worker, one branch, tests first and red. No dependence in behaviour on [the restamp keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) or on [the lease card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0): a card the lease refuses is refused at the stake, before or after this change. Order by shared files only: branch from `main` after the restamp keys card has merged (`move-card.sh`, `lease.sh`, `tests/smoke.sh`); never in parallel with the lease card (§ Lease in `writes.md`, `tests/smoke.sh`), either one first. None of the heal, label-card, stderr or post-ask fixes is needed.
- **Tier**: sonnet
- **Review**: adversarial. Trigger: the change moves when a board writer refuses, ahead of a lease write.
- **Verify**: in the `start_card` smoke section, on throwaway boards.
  - A card invalid as read, in Approved: exit 1, the board byte for byte, no lease memory, no comment. Red before: `modified` differs.
  - A START file with an options block: the same. Red before.
  - The same two inputs given to `move-card.sh` and `post-comment.sh` alone are refused too: the case that fails when the checks drift apart.
  - A retired-key card starts. A board with no validator starts. A re-start of an invalid card in the working lane behaves as before.
  - The existing case of a move failing at its `mv` still passes, and the card differs from its start in `modified` alone.
- **Open calls**: none
- **Back if**:
  - the START file's lint verdict cannot be had before the stake without posting
  - a third refusal knowable before the stake is found in `move-card.sh` or `post-comment.sh`
  - the pre-check refuses a card or a record that starts today and would have landed
  - the fix needs a change to `lease.sh`, `move-card.sh` or `lib.sh`
