---
schema: 1
kind: card
title: "The waiting and claimed keys are matched only in their plain spelling"
order: 33792
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-05T22:27:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:45:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T16:15:52Z
---
Ten places that test the `waiting` or `claimed` key take the shared key rule, so a key spelled `waiting :`, `"waiting":`, `claimed :` or `"claimed":` is found, replaced and read as the app reads it.

## What is wrong

The validator passes all four spellings, and the app reads them as `waiting` and `claimed`. Six scripts and four more places match only `^waiting:` or `^claimed:`. Measured on throwaway boards against main `25adfefa`, each rerun for this proposal:

| Case | Plain key | Spaced or quoted key |
|---|---|---|
| `post-ask.sh` on a card holding `waiting : {...}` | one `waiting` | a second `waiting` above the old one, which stays; the validator exits 0 |
| `lease.sh stake` over another session's live `claimed :` or `"claimed":` (20 minutes ahead) | exit 1, held by the other | exit 0, prints `held`, writes its own `claimed` block beside the other's; `lease.sh list` then shows the new holder (2 of 2) |
| `settle-question.sh` on a card holding `waiting :` or `"waiting":` and an unanswered ask | exit 1, no owner answer, nothing written | exit 0, settled, and the `waiting` line is still on the settled card (2 of 2) |

The lease case is a takeover of a live lease with no refusal, record or notice. The settle case passes the owner-answer lint that the plain spelling is stopped by. Counsel's run adds that `lease.sh release` by the new holder leaves the other session's line.

The readers and the drops move to the shared key rule together, or neither does: a drop without its reader removes another session's claim unread, a reader without its drop leaves the doubled key.

## Proposal

One worker, one branch, tests first in their own commit, red. The key test is `fm_key` from `lib.sh`, spliced as the function alone (`FM_KEY_FN`, already in `lib.sh` since `dc3fbfa4`), never a second pattern. `FM_KEY_AWK` whole is not used: its CR rule would make `lease.sh` read and write a CRLF card it refuses today. Line ends stay as each program has them.

Drops (each awk already splices `FM_KEY_FN`; `/^key:/` becomes `fm_key($0) == "key"`):

1. `post-ask.sh` restamp: `waiting`. Every spelling and its block lines are dropped, one canonical `waiting` is written.
2. `settle-question.sh` restamp: `waiting`.
3. `resolve-ticket.sh` `restamp`: `claimed`, under the existing `cl == "claimed"`.
4. `lease.sh` `write_card`: `claimed`.

Readers:

5. `settle-question.sh` `waiting_comment`: splice `FM_KEY_FN` after `BOM_AWK`; the `waiting` rule tests `fm_key($0) == "waiting"`; the comment id is still cut from the whole line, so `"waiting": {..., comment: <uuid>}` reads.
6. `frontier.sh` `waiting_set`: the key by `fm_key`, the value from after the first colon (`substr($0, index($0, ":") + 1)`, leading blanks off). An empty `waiting :` still reads as unset. A wider key test over the old `sub(/^waiting:[ \t]*/)` would take the whole line as the value and mark it set.
7. `arm-pass.sh` `has_waiting`.
8. `lint-waiting-clears.sh` `has_waiting`.
9. `lease.sh` `read_claim`: `awk "$BOM_AWK$FM_KEY_FN"`, `fm_key($0) == "claimed"` opens the block. `list`, `check`, `release`, the timer and `arm-pass.sh` (which reads leases through `lease.sh list`) follow it.
10. `lint-leases.sh` stage 1: a separate `wkey = fm_key($0)` set on each key line, used for the `waiting` and `claimed` tests only. `key` keeps the first-colon cut that `created`, `kind` and `title` use, so their reading does not change (the `by_read` table stays). `FM_KEY_FN` is added to the `awk` call's program text.

What lands is the plain line: a drop removes every spelling, a writer writes the canonical key. The old spelling is not kept. Two keys on one card read as two plain keys read today: `waiting_comment` takes the last, `has_waiting` any, `read_claim` all the text with the first holder. No new rule for a doubled key.

Not changed: `lib.sh` (`stamp_lines_ok` anchors on the plain key and checks only lines the script just wrote, which are canonical; no edit is expected, and one beyond a comment sends this back), `heal-board.py`, `lanework-merge.py`, `merge-board.sh`, `read-board.sh`, `sign-board.py`, `start-card.sh`, `watch-boards.sh` (no test of either key; the other shell and Python files that name the words were read and hold none), `settle-question.sh` `newest_ask` (the `ask` and `created` patterns: other keys), `LC_ALL=C` on `read_claim` (the lease byte card's change), `lint-stamps.sh` and `migrate-asks.py` (their own cards, below).

## Files

| Path | Change |
|---|---|
| `skills/work/scripts/post-ask.sh` | the drop (1); the header's "replacing any earlier `waiting`" says any spelling |
| `skills/discovery/scripts/settle-question.sh` | the drop (2) and `waiting_comment` (5); header |
| `skills/plan/scripts/resolve-ticket.sh` | the drop (3); header |
| `skills/lanework/scripts/lease.sh` | `read_claim` (9) and `write_card` (4); header |
| `skills/plan/scripts/frontier.sh` | `waiting_set` (6) |
| `skills/watch/scripts/arm-pass.sh` | `has_waiting` (7); the header's `waiting:` key |
| `skills/work/scripts/lint-waiting-clears.sh` | `has_waiting` (8); header |
| `skills/work/scripts/lint-leases.sh` | stage 1 (10) |
| `docs/scripts/work.md`, `discovery.md`, `plan.md`, `watch.md`, `lanework.md` | one sentence per script's page where it names the key: any spelling the validator passes, found as the app reads it. Updated in the same change, as the repo's docs gate requires |
| `tests/smoke.sh` | the cases below, in `sec_post_comment`, `sec_discovery`, `sec_plan`, `sec_lease`, `sec_lint_leases`, `sec_lint_waiting`, `sec_arm_pass` |

## Verification

Each case red on main, then green, on a throwaway board, with `waiting :` and `"waiting":` (flow and block) and `claimed :` and `"claimed":`:

- `post-ask.sh` ends with exactly one `waiting`, canonical, naming the new ask.
- `settle-question.sh` reads the ask's uuid from `waiting`, runs the lint (a no-owner-answer card refused, exit 1, byte-identical), and a settled card has no `waiting` in any spelling.
- `frontier.sh` prints `(waiting)` for the set spellings and not for an empty `waiting :`. `arm-pass.sh` and `lint-waiting-clears.sh` read every spelling as a mark.
- `lease.sh` over another session's live claim in each spelling: red today is `stake` exit 0 and two `claimed` keys; green is `stake` exit 1 and the file byte-identical, `list` shows the holder, and `check`, `renew` and `release` by the holder work and leave no `claimed` in any spelling. `lint-leases.sh` gives the findings it gives for the plain key.
- `resolve-ticket.sh` on a card whose own lease is spelled `claimed :`: resolved, no `claimed` left. Held by another session: refused.
- CRLF card through `lease.sh stake` and `post-ask.sh`: refused, byte-identical, before and after.
- Plain boards: every script in scope writes and prints the same bytes before and after, stamps and uuids aside.
- Every output file passes the board validator.
- `tests/smoke.sh --only <the line tests/scope.sh main prints>`, `bash -n` on each changed script; the full run is owed on `main` (the repo's rule). Review: adversarial, because the lease reader and its drop change together and a mismatch removes another session's claim with no failing case on a plain board.

## Done when

- A card with `waiting :`, `"waiting":`, `claimed :` or `"claimed":` is read as a card with that key by all ten places, and written once, canonical, by the four drops.
- `lease.sh stake` refuses over another session's live lease in every spelling the validator passes; the file is byte-identical after a refusal.
- `settle-question.sh` refuses a no-owner-answer card in every spelling of `waiting`, as it does for the plain one.
- Plain-key boards write and print the same bytes as before.
- The five docs pages and the script headers say it, and the smoke sections `tests/scope.sh main` names pass.

## Risks

- A card that already holds two `claimed` keys from this defect is not repaired. It reads as two plain keys read today: the first holder's.
- Lease reader and drop must land together. A split leaves `lease.sh` holding a `claimed :` lease that `lint-leases.sh` reports as a working card with none, or removes another session's claim unread.
- `FM_KEY_FN` reads a quoted key holding an escape or a colon as no key (accepted limit, stated in `lib.sh`).
- Never built in parallel: [lease.sh crashes on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) rewrites `read_claim` and adds a guard in `write_card`, the same lines. Whichever is built first lands first; the second is rebased on it. [Scripts disagree on which lane a title names](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4) edits `lint-leases.sh`, `arm-pass.sh` and `resolve-ticket.sh`; [A refused start-card leaves the card with a rewritten modified stamp](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) names `write_card` in its text but does not edit `lease.sh`, so it only needs a read after this lands. Same docs pages, so a rebase and not a parallel build: [Check docs/ against the scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc) (`post-ask.sh` and `frontier.sh` headers), [post-ask writes the reserved handle as typed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38) (`post-ask.sh`, its header and the work page), [Refuse a body file that is not UTF-8 in six comment and ruling scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) (`post-ask.sh`, `settle-question.sh`, `resolve-ticket.sh`) and [A name, model or session that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) (`lease.sh`, `settle-question.sh`, `resolve-ticket.sh` docs).
- The five fixes this was waiting on (the restamp keys, post-ask UTF-8, label-card, stderr lines and heal v11) are all on `main`; nothing depends on an unmerged branch.
- Two follow-up Issues, not in this change: [migrate-asks reads the waiting key only as waiting or waiting :](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7c75e9a9-27ef-4e48-bec6-02d9c5b5b9f2) (Python, its own reader) and [lint-stamps matches the created, modified and waiting keys only in their plain spelling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90) (one pattern covers three keys, so they move together).

## Open calls

None. Each was settled by the counsel record and the repo's rules: the shared key rule over a refusal of the spelling, one canonical key on a write, no new rule for a doubled key, and the two follow-ups left out.

## Recommendation

Build: ten places on one rule in one change, adversarial review, sonnet to build, because the lease takeover is measured and a split between reader and drop is the one way to make it worse.

## Source

Split from [the restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195).
