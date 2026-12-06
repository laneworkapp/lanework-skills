---
schema: 1
kind: card
title: "Restamps miss spaced or quoted order and modified keys that the readers accept"
order: 16384
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-05T17:10:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:19:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:49:25Z
---
The seven programs that restamp a ticket or card find `order` and `modified` by the same key rule as the readers, so a spaced or quoted key is replaced instead of kept stale or written twice.

## What is wrong

Seven awk programs rewrite these keys, and each matches only `^order:` and `^modified:`: `resolve-ticket.sh` (`restamp`), `settle-question.sh`, `claim-ticket.sh`, `move-card.sh`, `post-ask.sh`, `label-card.sh` and `lease.sh` (`write_card`). The readers (`fm_value`, `fm_last`) and the validator accept `order : 30` and `"modified": …`. The defect has two shapes:

- **Stale key.** `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh` add nothing when no line matches. The card moves with its old `order` and no new stamp.
- **Second key.** `move-card.sh`, `post-ask.sh`, `label-card.sh` and `lease.sh` add a line when none matched. The old spelling stays and a second key is written beside it. With a plain `order: 2048` and a later `order : 77`, `move-card.sh` leaves the `77` last, and the validator passes the file.

`resolve-ticket.sh` also appends a `--resolution` file with CRLF line ends as written, which mixes line ends in the ticket.

Both shapes and the CRLF resolution are reproduced on throwaway boards.

## Proposal

One worker, one branch, started from main after the two branches under Depends on have merged. Tests land first in their own commit, red.

- **One key rule.** `lib.sh` holds `fm_key` on its own (`FM_KEY_FN`), and `FM_KEY_AWK` becomes the CR-dropping rule followed by it, so the three readers run the same program as today. The seven writers splice in the function only and test `fm_key($0) == "order"` / `== "modified"` inside the frontmatter. No second pattern is written in any script.
- **No line-end rule in a writer.** Spliced whole, `FM_KEY_AWK` would turn a CRLF card into an LF one: `lease.sh stake` then writes a card it refuses today.
- **The canonical line lands.** A matched line becomes `order: N` or `modified: {…}` as today. The old spelling is not kept.
- **Every matching line is replaced**, as today. Two `order` lines end as two equal ones.
- **`post-ask.sh` writes `waiting` once**, however many `modified` lines match (`if (!sm)` ahead of the `waiting` print). Without this, a plain plus a spaced `modified` would newly yield two `waiting` lines. For counsel, below.
- **A matched key takes its block lines with it** in `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh` (`drop = 1`, as the other four have). Departs from the counsel record, below.
- **`--resolution`**: every CR dropped, with `LC_ALL=C tr -d '\r'`. A plain `tr` under a UTF-8 locale fails on a byte that is not UTF-8, which `cat` passes today.

Not in this card:

- The `waiting` and `claimed` tests in the same awks. Their readers still match the plain spelling only, so reader and drop move together on a card of their own. Until then `post-ask.sh` on a card with `waiting :` writes a second `waiting` key and the old one stays.
- One shared restamp function.
- Adding a missing `order` or `modified` in the three scripts that add none.
- `LC_ALL=C` on the writer awks. Under a UTF-8 locale their anchored patterns already fail on a byte that is not UTF-8, so `fm_key` adds no new failure. See [post-ask fails unpredictably on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc).
- The Python restamps (For counsel, 1).

## For counsel

Three points the [counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195/62510026-6e9a-426d-9d20-2b9616639455) does not cover. The check rules them before any build.

1. **Back if fired: there are restamps beyond the seven.** `heal-descriptors.py` (`render`, `line.startswith("modified:")`) writes a second `modified` beside `modified :`. `lanework-merge.py` (`restamp` through `split_doc`) takes `modified :` but writes a second key beside `"modified":`. Proposed: leave both out, on one card of their own. They are Python with their own line readers, and `fm_key` cannot be spliced into them.
2. **A block under a spaced or quoted key.** In `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh`, `modified :` with indented lines is stale but valid today. Replacing the key line alone leaves the indented lines behind, and the file no longer parses. A plain block `modified:` already breaks that way. The record puts block handling out of scope. Proposed: set `drop` on the matched line, which fixes both. A plain one-line card is written as before.
3. **`waiting` once in `post-ask.sh`.** A card with two plain `modified` lines gets two `waiting` lines today and would get one.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/lib.sh` | `FM_KEY_FN` split out of `FM_KEY_AWK`; the comment says writers splice the function only, and why |
| `skills/plan/scripts/resolve-ticket.sh` | key test in `restamp`; `drop` on a match; CR dropped from `--resolution`; header |
| `skills/plan/scripts/claim-ticket.sh` | key test; `drop` on a match |
| `skills/discovery/scripts/settle-question.sh` | key test; `drop` on a match |
| `skills/work/scripts/move-card.sh` | key test |
| `skills/work/scripts/label-card.sh` | key test |
| `skills/work/scripts/post-ask.sh` | key test; `waiting` printed once |
| `skills/lanework/scripts/lease.sh` | key test for `modified` in `write_card`; the `claimed` test unchanged |
| `docs/scripts/plan.md` | the `--resolution` row says it is written with LF line ends |
| `docs/scripts/lanework.md` | the awk-fragment list names `FM_KEY_FN` |
| `tests/smoke.sh` | cases in `sec_plan`, `sec_discovery`, `sec_board_writes`, `sec_lease` |

Headers and `docs/scripts/` rows are otherwise changed only where a sentence about the restamp stops being true. No skill is added or renamed.

## Depends on

Both branches are unmerged as of this proposal.

- `fix-session-name` ([lint-leases and arm-pass read session and name differently](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9)) edits `lib.sh`, `tests/smoke.sh` and `tests/scope.sh`. It leaves `FM_KEY_AWK` alone. Its `KEY_TOK` is a separate rule for keys inside a `created` map, not to be merged here.
- `fix-postask-crlf` ([post-ask on a CRLF card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b)) makes `post-ask.sh` refuse a card with a CR or an unusable fence before it posts. After it merges, `post-ask.sh` joins the CRLF refusal cases. Its restamp awk is unchanged.

Same files, so never built in parallel:

- [Small leftovers from the fix reviews](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477): the awk-fragment list in `docs/scripts/lanework.md` and `tests/smoke.sh`.
- [Four scripts still write note lines that a broken error stream can disturb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50): `resolve-ticket.sh`.
- [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14): its rows on `lib.sh` and on script headers.

## Verification

Each case runs on a throwaway board, red before and green after.

- **Per script**: a card with `order : N`, with `"modified": …` and with `modified : …`. Afterwards the frontmatter holds exactly one `order` and one `modified`, both canonical with the new value. `label-card.sh`, `post-ask.sh` and `lease.sh` assert `modified` alone.
- **Two lines**: a plain and a spaced `order` both carry the new value after `move-card.sh`.
- **`post-ask.sh`**: a plain plus a spaced `modified` ends with one `waiting` line.
- **Block**: `modified :` over indented lines through `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh` leaves a file the validator passes.
- **CRLF card** through `move-card.sh`, `claim-ticket.sh`, `label-card.sh`, `lease.sh stake` and, after the branch above, `post-ask.sh`: refused, byte-identical. These pass before and after. `lease.sh stake` (and `claim-ticket.sh` through it) is the one that turns red if the line-end rule leaks; `move-card.sh` and `label-card.sh` refuse CRLF by their own checks.
- **Plain boards**: each of the seven scripts writes the same bytes before and after, timestamps and uuids aside. `read-board.sh`, `arm-pass.sh` and `frontier.sh` print the same.
- **Resolution**: a CRLF `--resolution` leaves no CR in the ticket. One holding a byte that is not UTF-8 still resolves, the byte kept, under `en_US.UTF-8`.
- **Smoke**: the cases sit in `plan`, `discovery`, `board_writes` and `lease`. `lib.sh` changes, so `tests/scope.sh main` names `full`. `bash -n` on every changed script.

## Done when

- All seven programs test `order` and `modified` through the one `fm_key`, and no `^order:` or `^modified:` pattern is left in them.
- The cases above pass, and the red ones were seen red.
- A resolved ticket has no CR from its `--resolution` file.
- The sections `tests/scope.sh main` names pass.
- The three points under For counsel are ruled, and any card they call for is filed.

## Risks

- Seven writers change, `lease.sh` among them. Review is adversarial.
- `resolve-ticket.sh` uses `n` as its fence counter and `fm_key` has a local `n`. awk keeps them apart; the plain-board byte comparison covers it.

## Open calls

None for the owner. The three points under For counsel go to counsel.

## Recommendation

Build, after the two branches merge and counsel has ruled the three points.

## Source

Notes from the build and review of [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2).
