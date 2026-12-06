---
schema: 1
kind: card
title: "label-card prints a traceback for a card it cannot read or write"
order: 15360
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:19:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:49:19Z
---
`label-card.sh` run on a card it cannot read or write says so in one line that names the card, instead of printing a Python traceback.

## What is wrong

`union_labels` (`skills/lanework/scripts/lib.sh`) reads the staged copy of the card twice with no guard: the document read (`doc = hb.Doc(staged)`) and the parse of the `labels` span (`hb.block`). A failure at either prints a raw traceback and `label-card.sh: nothing written`, exit 1. The card is left as it was, and the board validator fails every one of these cards, so only the message is wrong.

Measured on a throwaway board:

| card | the traceback ends in |
|---|---|
| unquoted ` #` in a flow entry, flow or block list: `{text: a #b, …}` | `ParseError` |
| unclosed flow entry; text after a quoted value or after the list; a bad block line; an unknown `\q` escape | `ParseError` |
| no frontmatter, an empty file, frontmatter never closed | `ParseError` |
| a byte that is not UTF-8, in the frontmatter or the body | `UnicodeDecodeError` |
| a `\u` escape without four hex digits | `ValueError` |

**The write.** A lone surrogate escape (`text: "\ud800"`) passes both reads and the board validator, then ends in `UnicodeEncodeError` where the staged file is written (`fh.write(doc.text())`). The card is left as it was.

A related fault in the same function: `labels: nope` prints one line, but it names the staged copy under a temp folder, which is gone by the time it is read.

Repro, from the repo root:

```sh
B="$(mktemp -d)/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo x > "$B.body"; C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$B.body" --model m)
# edit $C/index.md: add before `created:`
#   labels: [{text: a #b, kind: {type: text}}]
skills/work/scripts/label-card.sh "$B" "$C" newone --model m
```

## Proposal

- `union_labels` takes a `--card <path>` flag: the name its messages give the card.
- With the flag, both reads catch `OSError`, `hb.ParseError` and `ValueError` (which includes `UnicodeDecodeError`) and die in one line: the card's path, "unreadable card", the parser's reason. The `labels is not a list` message names the same path.
- With the flag, the write of the staged file is guarded the same way (`OSError`, `ValueError`) and dies in one line: the card's path, that it cannot be written, the reason. The card stays refused and unchanged; only the message changes.
- `label-card.sh` passes `--card "$F"`. Its closing `nothing written` line stays.
- Without the flag, `union_labels` does what it does today. The filing scripts do not pass it, so what they print and exit with does not change.

Decided, following the counsel record:

- A ` #` is cut as before and the card stays refused. Nothing is repaired or requoted.
- No bare `except Exception` and no discarded stderr. `ValueError` joins the two types the board and lane reads catch, because the `\u` case raises it and not `ParseError`.
- `heal-board.py` is not touched.

## Files

- `skills/lanework/scripts/lib.sh`: `union_labels` takes `--card`, guards the two reads and the write, uses the path in `labels is not a list`; its comment block says so.
- `skills/work/scripts/label-card.sh`: pass `--card`; the header's exit-1 causes gain a card that cannot be read or written.
- `docs/scripts/work.md`: the same cause in the `label-card.sh` exit-1 row.
- `docs/scripts/lanework.md`: the `union_labels` row gains `--card`.
- `tests/smoke.sh`: the cases below, in `sec_board_writes`.

Branch from `main` after `fix-session-name` and `fix-postask-crlf` have merged. Neither changes `union_labels` or `label-card.sh`; they do edit `lib.sh`, both docs pages and `tests/smoke.sh` in other places, so what is measured above does not depend on them.

[Restamps miss spaced or quoted order and modified keys that the readers accept](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) also edits `label-card.sh` (its restamp) and `lib.sh`. If both are open for building, they go on one branch, one after the other, with one run for the batch. Not a fold: the two faults and their cases are separate.

## Verification

New cases, each failing before the change unless marked:

- `label-card.sh` on the ` #` card: exit 1; no `Traceback` on stderr; one line holds the card's path and the parser's reason; no staged temp path; the card byte for byte as before.
- The same for a card with no frontmatter, one with a non-UTF-8 byte, and one with the short `\u` escape.
- `labels: nope`: the line names the card.
- The `\ud800` card: exit 1, no `Traceback`, one line holds the card's path and the reason, the card byte for byte as before.
- A readable card still gets its label (passes before and after).
- The existing filing and label cases pass unchanged (passes before and after).

Run these with `CLAUDE_CODE_SESSION_ID` unset, as `tests/smoke.sh` does. With it set, a non-UTF-8 byte in the frontmatter stops earlier (see Risks).

Then `bash -n` on both scripts and the sections `tests/scope.sh main` names. `lib.sh` is a full-run row there.

## Done when

- The repro prints no traceback, and a line naming the card and the reason, followed by `label-card.sh: nothing written`.
- Every shape in the table does the same.
- The `\ud800` card does too, with a line saying it cannot be written.
- The filing scripts' output and exit codes are unchanged.
- The header and both docs pages say it.

## Risks

- **Non-UTF-8 under a session id.** With `CLAUDE_CODE_SESSION_ID` set and a UTF-8 locale, a bad byte in the frontmatter stops at `lease.sh check` first: an `awk` multibyte error, then `lease.sh check failed (exit 2); nothing written`. No traceback, and the card is unchanged. `lease.sh` is outside this card; see [post-ask fails unpredictably on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc).
- **Filing scripts keep their own traceback.** `file-card.sh` given a title with a non-UTF-8 byte, plus a `--label` or a lane default, still prints one. Outside this card: [file-card prints a traceback for a title that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8).

## Open calls

None.

## Recommendation

Build: one flag and a guard on the reads and the write turn each of these tracebacks in `label-card.sh` into a line that names the card (one worker, sonnet, standard review).

## Source

A note from the review of [label-card drops a comment inside a block labels list, and a case-only match adds nothing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f).
