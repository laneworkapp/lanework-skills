---
schema: 1
kind: card
title: "A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board"
order: 201728
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-05T00:55:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:47Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The shell readers in `lib.sh` read a carriage return, a spaced or quoted key and a second `cite-as` as `read-board.sh` and the app do, and no script gains the ability to rewrite a CRLF file.

## What is wrong

Measured on a throwaway board whose validator passes every card below.

- **CRLF.** `fm_value` and `fm_last` read nothing from a file with CRLF line ends. `arm-pass.sh` sorts a CRLF card with `order: 100` after one with `order: 500`, while `read-board.sh` places it by 100. Its `cite-as: Q1` reads empty through `cite_of`, so `next_cite` mints `Q1` again. A CRLF lane is not found by `lane_by_title`: `move-card.sh` says "no lane", though `read-board.sh` lists it.
- **Two `cite-as` lines.** With `Q2` then `Q7`, `cite_of` and `card_ref` give `Q2`, `read-board.sh` gives `Q7`, and `next_cite` mints `Q3`.
- **Key spelling.** `title : B` after `title: A` reads `A` in the shell and `B` in `read-board.sh`. `order : 30`, `"title": X` and `"order": 40` read as nothing in the shell and as written in `read-board.sh`.
- **A brittle test.** The "lane written with two order lines" case in `sec_arm_pass` edits the template's line by its value (`s/^order: 4096$/…/`), so a template change breaks it for the wrong reason.

Repro: found a board in a `mktemp -d` folder, write cards with those lines by hand (`perl -pi -e 's/\n/\r\n/'` for the CRLF one), then compare `skills/lanework/scripts/read-board.sh <board>` with `skills/watch/scripts/arm-pass.sh <board> Ideas` and with the `lib.sh` functions run under bash.

## Proposal

- **Line ends.** `fm_value` and `fm_last` drop the CR before each LF, the `---` fences included, as `fm_title` does. A lone CR not before an LF stays: such a file fails the validator.
- **Key rule, one for all three readers** (`fm_value`, `fm_last`, `fm_title`): blanks before the colon are allowed, and a key in one pair of quotes is the same key. `key:value` with no blank after the colon reads as today. A quoted key holding an escape is an accepted limit, stated in the `lib.sh` comment.
- **Last `cite-as`.** `cite_of` reads the last one, so `card_ref` follows, and `next_cite` counts each card's last one.
- **The mirror.** The Python `fm_value` inside `read-board.sh` takes the same line-end and key rule and stays first-wins.
- **The test** writes its own lane `order` lines.
- **Two new refusals.** `settle-question.sh` and `resolve-ticket.sh` refuse a file with a CR anywhere in it, as `label-card.sh` does, through one guard in `lib.sh` beside `bom_free`, with one message. Three conditions:
  - The check covers every existing `index.md` the run would rewrite (the card, and in `resolve-ticket.sh` every Blocked ticket it would unblock) and runs before the first `mv`, so a run that would fail on a ticket has not already written the card.
  - Where the byte-order-mark check is, the CR check is. `settle-question.sh` checks the mark twice, the second time just before the write; the CR check sits at both.
  - `label-card.sh` keeps its own check on this card.

The two refusals are needed because of the writer inventory below: both scripts restamp with a pattern that never matches a CRLF fence, then append LF text. Today a CRLF lane stops them at "no lane titled". Once the lane is read, a wholly CRLF board would get a file with mixed line ends and no restamp.

### Writer inventory

Scripts whose write depends on an `fm_value` read. "After" was measured with the new reading applied to a scratch copy of the skills.

| script | gated read | CRLF lane, LF card: today, then after | CRLF card and lane, after |
|---|---|---|---|
| `move-card.sh` | lane kind and title, `order` | refused, then moves and writes the LF card only | refused (`no frontmatter`), bytes same |
| `start-card.sh` | working lane, title, `order` | refused, then starts | refused by `lease.sh`, bytes same |
| `claim-ticket.sh` | lane titles, `order`, `id` | refused, then claims | refused by `lease.sh`, bytes same |
| `file-card.sh` | lane title, `order` | refused, then writes a new LF card | new LF card only |
| `resolve-ticket.sh` | destination and ticket lane, `id`, relations | refused, then writes | **writes mixed line ends**: needs the refusal |
| `settle-question.sh` | destination lane, `order`, `id` | refused, then writes | **writes mixed line ends**: needs the refusal |
| `file-ticket.sh`, `file-question.sh`, `file-record.sh` | lane titles, `id`, `order`, citations | by reading: new cards only | by reading: new cards only |
| `lease.sh`, `label-card.sh` | their own checks, not `fm_value` | unchanged | refuse, bytes same |

With a CRLF card on LF lanes, `resolve-ticket.sh` and `settle-question.sh` already write mixed line ends today; the refusals end that too.

## Files

- `skills/lanework/scripts/lib.sh`: `fm_value`, `fm_last`, `fm_title`, `cite_of`, `next_cite`, one CRLF guard with its one message beside `bom_free`; the comments saying "every other key stays first-wins" and "only `order` reads this way" are rewritten.
- `skills/lanework/scripts/read-board.sh`: the Python `fm_value` and the header sentences on first and last reads.
- `skills/plan/scripts/resolve-ticket.sh`, `skills/discovery/scripts/settle-question.sh`: the refusal through that guard (at both mark checks in `settle-question.sh`) and the header's exit-1 causes.
- `docs/scripts/lanework.md` (`fm_value`, `fm_last`, `cite_of`, `next_cite`, `read-board.sh`), `docs/scripts/plan.md` and `docs/scripts/discovery.md` (the exit-1 rows).
- `tests/smoke.sh`: the cases below.

`skills/lanework/references/reading.md` and the `arm-pass.sh` header change only if a sentence there stops being true.

## Verification

Tests first, in their own commit, red. Then the readers.

- `sec_arm_pass`: a CRLF card with two `order` lines, `title : B` after `title: A`, `order : N`, a quoted key. Each asserts that `read-board.sh` and the shell reader print the same. One case runs the Python mirror on a card its parser cannot read.
- `sec_cite_as`: a CRLF card's `cite-as` through `cite_of`, `card_ref` and `next_cite`; two `cite-as` lines, where `next_cite` returns one past the last.
- `sec_plan` and `sec_discovery`: `resolve-ticket.sh` and `settle-question.sh` on a CRLF card, with LF and with CRLF lanes, and a CRLF Blocked ticket that would unblock: exit 1, every file byte-identical. In the `resolve-ticket.sh` case with an LF ticket and a CRLF Blocked ticket it would unblock, the ticket itself is byte-identical and still in its lane.
- `sec_board_writes`: `move-card.sh` into a CRLF lane writes the card and leaves the lane file byte-identical.
- The closing record quotes the inventory rerun on the built scripts, every row against a CRLF lane and a CRLF card, each ending refused with the file byte-identical or writing no CRLF file. `file-ticket.sh`, `file-question.sh` and `file-record.sh`, marked "by reading" above, are run in that rerun.
- A board with no CRLF file, no duplicate and no spaced or quoted key prints byte-identically before and after through `read-board.sh`, `arm-pass.sh` and `frontier.sh`.
- `tests/smoke.sh` whole: every section sources these readers.

## Done when

- Each shape under "What is wrong" reads the same in the shell as in `read-board.sh`.
- No script writes a CRLF `index.md` or mixes line ends in one through any path the new reading opens.
- The `sec_arm_pass` case no longer names the template's `order` value.

## Risks

- CRLF lanes and cards that the writers could not see become visible: they enter lane lookup, `order` maxima, citation scans, relations and `lease.sh list`.
- `fm_value` stays first-wins for `order`, and `next_order` uses it. A hand-written `order : 30` that a later move supplements with a plain `order:` line would be read from the stale first line. By reading, not run.
- `post-ask.sh` on a CRLF card posts the comment and then fails to restamp, today and after. It takes its card by id, so the new reading opens no path to it. Out of scope: its own card in Issues, which can reuse this card's guard.
- Merge order only: [by_kind misses kind:human with no blank, a quoted next key and a second kind key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093) and [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9) share `lib.sh` and `sec_arm_pass`; never build in parallel with either.
- [Leftovers from the title-reading reviews](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31d0f1fd-65a3-4751-abd1-54daa5309840) also touches `card_ref` and `read-board.sh`, in other lines.

## Recommendation

Build: three readers get one line-end rule and one key rule, with two refusals that keep CRLF files unwritten (sonnet, adversarial review, one worker on one branch).

## Source

Notes from the review of [read-board reads a duplicated title or order first-wins where the app reads last](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ff97f06-8be4-4283-8009-db6fe939e588).
