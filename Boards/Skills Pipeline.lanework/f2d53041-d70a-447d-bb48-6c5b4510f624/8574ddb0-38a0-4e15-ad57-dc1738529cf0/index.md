---
schema: 1
kind: card
title: "lease.sh crashes on a card with a byte that is not UTF-8"
order: 31744
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T22:34:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:23Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`lease.sh` reads a card's bytes the same way in every locale, and refuses to write a card that is not valid UTF-8.

## What is wrong

Run on throwaway boards with `main` at `88fea03f`, under `en_US.UTF-8`. The outcome turns on where the bad byte sits.

| Bad byte in | What happens today |
|---|---|
| Frontmatter outside `claimed` (a second key, a Latin-1 title) | `check`, `stake`, `renew`, `release` and `list` exit 2 with `awk: towc: multibyte conversion failure`. One such card breaks the listing for the board. |
| The `claimed` block (the holder's name, a comment line) | **No crash, and the lease is misread.** The holder's `check` says `lost` and posts a false **Lease lost** record. Another session's `stake` takes the live lease, exit 0. `list` shows `? (?)`, `voided`. |
| The body only | `check` and `list` are right. `stake`, `renew` and `release` exit 1 with a Python traceback. |
| A sibling comment, read by a takeover `stake` | Exit 2 (`awk`, or `sort: Illegal byte sequence`), or an `awk:` line and a comment left out of `prior:`. |
| A sibling comment's frontmatter, read by the timer | A takeover notice is never answered. |
| A sibling comment's frontmatter, read by `post-ask.sh` | An `awk:` line, and the ask can be stamped earlier than that comment. |

Under `LC_ALL=C` the card shapes in the first two rows are read right.

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0/f698e924-06bb-4781-973b-5857e7dee462).

One worker, one branch, from a `main` that holds [the post-ask UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc), [the restamp keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) and [the carry-on stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50), which edits `post-comment.sh`. The first two are written against their proposals. Tests first, in their own commit, red.

**1. Byte-wise reads in `lease.sh`.**

- `read_claim`: `LC_ALL=C awk`, and `local LC_ALL=C` for the three bash matches. **Both are needed.** With only `LANG` set, which is the usual shell, a `local LC_ALL=C` does not reach the child `awk`: a copy built that way still crashed.
- `thread`: `LC_ALL=C awk`.
- The takeover's `prior:` pipeline: its `awk`, `sort` and `cut`. `sort` and `cut` fail on a bad byte too.
- The timer's notice pipeline: its `awk` and `sort`.
- `post_record`'s same-second `grep`: the same prefix, for the one rule. It did not fail when run.
- `list` prints the row with its bytes as read.

**2. No write to a card that is not valid UTF-8**, with the guard the post-ask card adds to `lib.sh` (`has_non_utf8`, `utf8_note`, `utf8_free`).

- `utf8_free "$F"` after `bom_free` for `stake`, `renew` and `release`, `--force` included.
- In `write_card`, on the copy as read, after the byte-order mark test: `has_non_utf8 "$stage/read"`, then `utf8_note "$f"`. This covers a check's renewal and the timer.
- Exit 1, the guard's message, nothing written.

**3. `newest()` in `post-ask.sh`**: `LC_ALL=C awk`.

**4. `post-comment.sh --release` lands nothing on such a card**: `utf8_free` beside the `bom_free` line. Without it, under a live own lease the comment lands and the release is then refused, a new half landing on the frontmatter shapes.

Not changed: the locale of the script as a whole, the writer awk in `write_card`, the callers' own writes.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/lease.sh` | the reads in 1, the two guard calls, the header's exit 1 list |
| `skills/work/scripts/post-ask.sh` | `newest()` |
| `skills/lanework/references/writes.md` | § Lease, **Exit codes**: exit 1 covers a card with a byte-order mark or not valid UTF-8 (read, never written) |
| `docs/scripts/lanework.md` | the `lease.sh` exit 1 row says the same |
| `README.md` | § Sizes counts for `writes.md` |
| `tests/smoke.sh` | cases in `sec_lease` and `sec_post_comment` |
| `skills/work/scripts/post-comment.sh` | the guard call in 4; the header's byte-order mark sentence |
| `docs/scripts/work.md` | the `post-comment.sh` rows say the same |

`lib.sh` is not changed.

## Verification

Each case sets its locale. The read cases run three ways: `LC_ALL=en_US.UTF-8`, `LC_ALL=C`, and `LANG=en_US.UTF-8` with `LC_ALL` and `LC_CTYPE` unset.

Card shapes: `0xFF` in a second key, a Latin-1 byte in the title, a bad byte in the body only, and inside a block-form `claimed` (a session id of real length): the holder's name, and a comment line.

| Case | Expect | On `main` |
|---|---|---|
| `list` with a bad card and a clean one | exit 0, both rows; the bad card's holder and state equal a clean twin's | exit 2, or `? (?)` `voided` |
| `check`: holder; never staked | `held`; exit 4; no `awk:` line, no record, card byte-identical | exit 2, or `lost` with a record |
| Bad byte in `claimed`: another session's `stake` | refused, card byte-identical | takes the lease |
| `stake`, `renew`, `release`, `release --force`, a `check` on a lapsed own lease | exit 1, the guard's message, card byte-identical, no comment | none of these: `awk` exit 2, a traceback, a take, or `held by session` with no id |
| Takeover `stake` of a clean card with a bad sibling (Latin-1 in its frontmatter; Latin-1 in its `START` line; `0xFF` opening its first line) | takes it, the right `prior:` line | exit 2 |
| Takeover notice with a sibling holding a Latin-1 byte in its frontmatter | the timer renews | not answered |
| `start-card.sh` on a clean card of a board holding a bad one | starts | exit 2 |
| `post-comment.sh` on the bad card, live own lease | the comment lands | exit 1 on a frontmatter shape |
| `post-ask.sh` with a bad byte in a sibling's frontmatter, that comment a few seconds ahead | no `awk:` line, the ask stamped later than it | `awk:` line, stamped earlier |
| A valid accented and CJK title and holder name | every verdict unchanged | passes |
| `post-comment.sh --release` on a bad card, live own lease: a frontmatter shape and a body shape | exit 1, the guard's message, no comment, card byte-identical, the lease still held | frontmatter: exit 1 at the lease check; body: the comment lands, then a traceback |
| A live hand-written `claimed` whose bare `session: S-a` ends in U+00A0: session `S-a`'s `check`, then `stake` | `never-held` (exit 4); refused as `held by session` | `check` says `held` |

Not run on `main`: `release --force`, `renew` on a `claimed` byte, the accented and CJK row, and the `stake` in the U+00A0 row. The frontmatter result in the `--release` row is from the lease check's exit. A case already green at the branch point is kept as a guard.

Run `bash -n` on the changed scripts and the sections `tests/scope.sh main` names.

## Done when

- The cases above pass, and the red ones were seen red.
- No read of a board file in `lease.sh` depends on the caller's locale.
- No `lease.sh` path writes a card that is not valid UTF-8.
- The header, `writes.md` and `docs/scripts/lanework.md` say the same.
- The build's closing record gives the changelog sentence for the release.

## Risks

**The callers' own writes**, each run once on a bad card with a patched copy of the scripts:

| Caller | Result |
|---|---|
| `start-card.sh`, `claim-ticket.sh` | refused at the stake, card unchanged |
| `move-card.sh` | with the board validator: refused (`not-utf8`). Without it: a frontmatter byte exits 2 in `awk`, card unchanged; a body byte moves the card, as today |
| `label-card.sh` | a traceback, card unchanged |
| `resolve-ticket.sh`, live own lease | exit 2 in its `awk`, card unchanged |
| `post-comment.sh` | lands under a live lease; `--release` is refused by part 4 (not run with it) |
| `post-ask.sh` | refused by the post-ask card's guard |
| `arm-pass.sh` | prints the rows |

- **Accepted change on one valid UTF-8 shape.** A byte-wise read keeps a trailing U+00A0 or U+3000 on a `claimed` value, as YAML does, and no script writes one there. The misread refuses: `never-held` for the holder, `held by session` for a stake.
- `--release` on a bad card is refused with no lease held too, where today a frontmatter or body byte can still land the comment.
- `stamp_args_ok` passes a `--name` that is not valid UTF-8. A stake still cannot write it into `claimed`: `compact_fm` decodes strictly and fails the write (run on the `lib.sh` functions, not through `lease.sh`). The wrong error is [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0).
- **A lease on a bad card runs out.** It cannot be renewed, released or forced until the file is saved as UTF-8. Within 30 minutes it lapses, and the holder's `post-comment.sh`, `move-card.sh` and `label-card.sh` are then refused. The timer's refusals are silent.
- `stake`, `renew` and `release` on a card this session lost answer 1, not 3. `check` still answers 3 and posts the record.
- A `release` of a bad card nobody claims exits 1, where it can exit 0 today.
- Two Python starts more per lease write.
- The concurrency guard changes: review is adversarial.
- Same lines or files, so never built in parallel: [the waiting and claimed keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) (`read_claim`, `write_card`), [the refused start stamp](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) (`writes.md` § Lease), [cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14). No fold.
- Back to counsel if: the guard lands under other names or tests the frontmatter only; the post-ask or restamp card lands a change to `read_claim`, `thread` or `newest()`.

## Open calls

None for the owner.

## Recommendation

Build, once the three cards under Proposal have merged: sonnet, adversarial review.

## Source

Split from [the post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc).
