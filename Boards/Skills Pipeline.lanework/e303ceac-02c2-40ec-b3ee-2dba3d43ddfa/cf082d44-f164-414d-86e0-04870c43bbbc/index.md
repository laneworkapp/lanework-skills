---
schema: 1
kind: card
title: "A lane whose title is written with escapes or single quotes cannot be named"
order: 178176
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T22:36:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card makes the scripts read a title the way YAML does, so a lane or card titled with escapes, single quotes or a quote at its end is found and printed by its real title.

## What is wrong

`strip_quotes` in `skills/lanework/scripts/lib.sh` trims one `"` from each end and nothing else, so every title reader compares and prints the raw YAML text. `lane_by_title` cannot find a lane written as `'It''s single'`, `"Caf\u00e9"` or `"Odd \"lane\" \\ x"` by its real title, and a plain `Plain "end"` loses its closing quote. `read-board.sh` prints the same raw forms.

Repro, on a board with those four lanes (the board validates): `file-card.sh <board> "It's single" ...`, `"Café"`, `'Odd "lane" \ x'` and `'Plain "end"'` each exit 1 with `no lane "<title>"`, and so does `move-card.sh` into the escaped lane. Only the escaped spelling `Odd \"lane\" \\ x` is found. `read-board.sh` prints `'It''s single'`, `Caf\u00e9`, `Odd \"lane\" \\ x` and `Plain "end`.

## Proposal

- `strip_quotes` becomes a decoder of one-line YAML scalars, named for what it does: `scalar_text`. A double-quoted value has its escapes decoded (`\\`, `\"`, `\/`, `\xNN`, `\uNNNN`, `\UNNNNNNNN` and the one-letter ones), a single-quoted value has `''` read as `'`, a plain value loses a trailing ` # comment` and trailing blanks, and nothing else is touched. A decoded line break or tab prints as one space, so a title stays one line in every listing.
- Fast path in bash for the common case (a double-quoted value with no backslash, or a plain value with no quote or ` #`), so most titles start no process. The rest go through one `perl` call; `perl` is already used by `lib.sh`.
- Every caller of `strip_quotes` is renamed to `scalar_text`. Two callers decode a second time today and drop that step: `card_ref` in `lib.sh` (keeps only its link-text escaping) and `title_of` in `skills/plan/scripts/frontier.sh`.
- Out of scope: the separate `sed` quote-strippers for `cite-as`, `rel` and `to`, which read values the scripts write themselves.

## Files

- `skills/lanework/scripts/lib.sh`: `scalar_text` replaces `strip_quotes`, `lane_by_title`, `card_ref` and `next_cite` call it.
- `skills/lanework/scripts/read-board.sh`: `title_of` calls it.
- The other callers, a rename only: `skills/lanework/scripts/lease.sh`, `skills/work/scripts/start-card.sh`, `skills/watch/scripts/arm-pass.sh`, `skills/discovery/scripts/file-question.sh`, `skills/plan/scripts/{deps.sh,claim-ticket.sh,file-ticket.sh,resolve-ticket.sh,frontier.sh}` (`frontier.sh` also drops its second decode).
- `tests/smoke.sh`: cases in `sec_founding`.

## Verification

- `sec_founding`: a board with the four lanes above, a card in each, and cards titled the same ways. `file-card.sh` and `move-card.sh` find each lane by its real title. `read-board.sh` prints each lane and card title decoded. `lane_by_title` still finds a plain double-quoted lane under `LC_ALL=C` and a UTF-8 locale (beside the existing byte-order-mark case).
- `frontier.sh` and a link from `card_ref` still print a title holding a backslash once, not stripped.
- The repro rerun on a throwaway board from `mktemp -d`; `tests/smoke.sh` passes.

## Done when

- Each of the four lanes is reachable by its real title through `file-card.sh` and `move-card.sh`.
- `read-board.sh` prints `It's single`, `Café`, `Odd "lane" \ x` and `Plain "end"`.
- No `strip_quotes` is left under `skills/`.

## Risks

- A caller that wrote back a title it read raw would now write a decoded one. None does: every title the scripts write goes through `title_str`.
- `\N`, `\_`, `\L`, `\P` and surrogate pairs are rare. They decode by the YAML table, and an unknown escape is left as written rather than refused.

## Recommendation

Build: one decoder in the shared file fixes every title reader at once, and the app's own titles can be written in any of these forms.
