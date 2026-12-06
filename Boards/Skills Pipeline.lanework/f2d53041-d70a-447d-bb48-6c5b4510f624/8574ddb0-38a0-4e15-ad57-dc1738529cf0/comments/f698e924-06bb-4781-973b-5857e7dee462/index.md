---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:23:09Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:23:09Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `lease.sh` reads a card's bytes in every locale, and refuses to write a card that is not valid UTF-8**

Read from `main` at `88fea03f`. Probed with awk and bash alone under `en_US.UTF-8`; no `lease.sh` run, no smoke section.

- **Found**:
  - The board readers in `lib.sh` (`fm_value`, `fm_title`, `frontmatter_of`) already read bytes under `LC_ALL=C`. `read_claim` and `thread` in `lease.sh` do not: they are the crash.
  - A second fault sits behind the crash. `read_claim` takes session, name and until with bash matches. With a bad byte inside the `claimed` block, all three fail to match under a UTF-8 locale and nothing is printed. Once the awk reads bytes, a held lease would read as nobody's: `check` posts a false Lease lost record, and another session's `stake` takes the card as voided. Under `LC_ALL=C` the same matches read all three.
  - `start-card.sh` and `claim-ticket.sh` pipe `lease.sh list` under `pipefail`, so one bad card stops a start on every card of the board. `arm-pass.sh` loses every lease line.
  - The callers' own parse of a `list` row (`awk -F'\t'`, `==`) passes a bad byte through, exit 0.
- **Approach**:
  - **Reads**: every read of a board file in `lease.sh` is byte-wise, scoped to the reader as `lib.sh` does it: the awk and the three matches in `read_claim`, `thread`, and the two filters over `thread` output (the stake's prior line, the timer's notice). `check`, `list` and the read side of `release` then give the verdict the same card gives under `LC_ALL=C`. `list` prints the row with its bytes as read.
  - **Writes**: refused on a card that is not valid UTF-8, with the guard [the post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) adds to `lib.sh`, called at the two places `lease.sh` checks the byte-order mark: before `stake`, `renew` and `release`, and inside `write_card` on the copy as read (a check's renewal, the timer). Exit 1, the guard's message, nothing written. Reason: that card's ruling (no write to a card the app refuses), and `compact_fm` decodes strictly, so such a write cannot land anyway.
  - **Folded in**: `newest()` in `post-ask.sh` reads bytes too. Same fault as `thread`, one reader, named in this card's body. The card gains the `work` label.
- **Not**:
  - `LC_ALL=C` for the whole script. It reaches the writers and every child (the timer, perl, git) with no case behind it.
  - Fixing the awk alone. It uncovers the silent misread above, which is worse than the crash.
  - Writing through byte-wise, or a release that skips the guard. A lease on such a card stays until the file is fixed, as with a marked card.
  - Refusing the reads. One bad card would still break `list` for the board.
  - Cleaning the bytes out of `list` rows. Measured: the callers do not need it.
  - The callers' own writes to such a card (`move-card.sh`, `label-card.sh`, `start-card.sh`, `resolve-ticket.sh`, `claim-ticket.sh`). The proposal runs each once and lists what it does under Risks; a new fault is a new card.
- **Split and order**: one worker, one branch. After [the post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (it uses that guard, and edits `post-ask.sh`) and after [the restamp keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (it edits `write_card`). No dependence on the heal, label-card or stderr fixes.
- **Tier**: sonnet
- **Review**: adversarial. The lease is the concurrency guard, and a wrong holder read posts a loss record or takes a held card.
- **Verify**: new cases in the lease section of `tests/smoke.sh`, under `en_US.UTF-8` and again under `LC_ALL=C`, tests first and red. Shapes: `0xFF` in a second key, a Latin-1 byte in the title, a bad byte in the name inside `claimed`, a bad byte in a sibling comment.
  - `list`: exit 0, a row for every leased card, the bad card's holder and state equal to a clean twin's.
  - `check`: `held` for the holder, exit 4 for a card never staked; no `awk:` line, no Lease lost record, the card byte-identical.
  - **The case that fails if only the awk is fixed**: the bad byte in `claimed`. The holder's `check` says `held`, and another session's `stake` is refused as held.
  - `stake`, `renew`, `release`, and a `check` on a lapsed own lease: exit 1 with the guard's message, the card byte-identical, no comment added.
  - `start-card.sh` on a clean card of a board that holds a bad one: starts.
  - `post-comment.sh` on the bad card under a live own lease: the comment lands.
  - `post-ask.sh` with a bad byte in a sibling comment's frontmatter: no `awk:` line, and the ask is stamped later than that comment.
  - A valid accented and CJK title and holder name: every verdict unchanged.
  - The header exit lines of `lease.sh`, `lanework/references/writes.md` § Lease and `docs/scripts/lanework.md` say the same in the same change.
- **Open calls**: none
- **Back if**: the guard lands under other names or tests the frontmatter only; a byte-wise read changes any verdict on a valid UTF-8 card; a write path reaches such a card past the guard; a caller's parse of a `list` row fails on a bad byte; a caller lands a partial write on such a card.
