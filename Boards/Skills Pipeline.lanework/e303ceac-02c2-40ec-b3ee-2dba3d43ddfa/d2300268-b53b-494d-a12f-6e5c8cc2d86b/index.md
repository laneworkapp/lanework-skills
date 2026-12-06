---
schema: 1
kind: card
title: "post-ask on a CRLF card posts the question and then fails to mark the card"
order: 206848
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:53:00Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:17:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-ask.sh` refuses a card it cannot restamp before the question is posted, so a question never lands on a card that stays unmarked for a reason knowable up front.

## What is wrong

`post-ask.sh` posts the comment first and rewrites the card second. Measured on a throwaway board with main's scripts:

- **CRLF line ends.** Exit 1 with `ask <uuid> landed, but the card could not be restamped; set waiting by hand`. The comment is there, the card is byte-identical, with no `waiting` mark. Same at the key gate and below it (a guide line under 130). The validator passes the card.
- **First line is not exactly `---`.** The same exit and message for a blank first line, a card with no frontmatter, and a first line `--- ` with a trailing blank. The first two fail the validator. The third passes it.
- **A third cause, silent: the closing fence.** The restamp looks for a line that is exactly `---`, so `--- ` with a trailing blank is not seen as the end of the frontmatter. The validator accepts that card.
  - No `modified` key: exit 0, the question lands, the card is byte-identical and unmarked, no message.
  - With a `modified` key: exit 0 and the card is marked correctly.
  - Body lines starting `waiting:` or `modified:`, with or without that key: they are overwritten with the new keys, and indented lines under them are dropped, exit 0. Without the key in the frontmatter the card is also left unmarked.
  - No closing fence at all (the validator fails it): exit 0. With a `modified` key the keys are written into the unclosed block, without it the card is byte-identical and unmarked.
- **Other bytes after the closing `---`**, with a later `---` line in the body. Measured at `683e3df3`, this card's first build, which let only spaces and tabs follow: a form feed, a vertical tab, `0x1C`, a no-break space, an em space and a next-line each exit 0 and post the question. With no `modified` key, `waiting` and `modified` are written into the body and the card is unmarked. With one, the mark lands, and the restamp reads on to the body's `---`. The validator passes the form-feed card.

Repro, from the repo root:

```sh
T="$(mktemp -d)"; B="$T/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo q > "$T/body"; echo "Ship it?" > "$T/ask"
C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$T/body" --model m)
perl -pi -e 's/\n/\r\n/' "$C/index.md"
skills/work/scripts/post-ask.sh "$B" "$(basename "$C")" --body "$T/ask" --for anyone --model m
ls "$C/comments"; grep -c '^waiting:' "$C/index.md"   # one comment, 0
```

`post-comment.sh --release` does not share the defect. On a CRLF card with no lease the comment lands and the card is not written (exit 0, "nothing released"). On a card made CRLF under a held lease, the lease check reads the lease as lost: exit 3, only the Lease lost record lands. A CRLF card cannot be staked. A card with LF frontmatter and a CR in its body releases normally.

## Proposal

The three refusals sit where the byte-order-mark check on the card sits in `post-ask.sh`: ahead of the key, the lint, the clock wait and `post-comment.sh`. Exit 1, nothing written.

- **CR.** Call the whole-file CR guard in `lib.sh` that [the shell-reader fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2) adds, by the name and message it merges with. A CR anywhere in the file refuses, body included. This narrows one case: a card with LF frontmatter and a CR only in its body restamps today and is refused after.
- **No frontmatter.** First line not exactly `---`: refuse with `move-card.sh`'s check and wording (`<path> has no frontmatter; nothing written`). The CR guard runs first, so a CRLF card gets the CR message.
- **Closing fence.** The first line after line 1 that starts with `---` must exist and be exactly `---`. Otherwise refuse with a message that names the closing fence, not the no-frontmatter wording. A frontmatter line starting with `---` at the first column is refused with it: no writer produces one.
- Order of the checks: CR guard, first line, closing fence.
- This narrows one case: a card with a `--- ` closing fence and a `modified` key is marked correctly today, when its body has no such lines, and is refused after.
- **The late path stays.** "Ask landed, card could not be restamped" remains for a card that changes between the check and the write, with its exit code and message unchanged.
- **`post-comment.sh` is not changed**: the `--release` case did not reproduce.
- Not a line-end-keeping restamp (every sibling writer refuses CRLF), not a second CR check, no change to `lib.sh`.

Build after the shell-reader fix is merged to main, never in parallel with it. Test first in its own commit, red, then the script. One worker, one branch, sonnet, standard review.

## Files

- `skills/work/scripts/post-ask.sh`: the three refusals before the post; the header's "Exit 1, nothing written" list gains all three causes.
- `docs/scripts/work.md`: `post-ask.sh` section, the exit-1 "nothing written" row gains all three causes (a CR anywhere in the file, no frontmatter, a missing or inexact closing fence). The "ask landed" row stays.
- `tests/smoke.sh`: the cases below, in `sec_post_comment`.

## Verification

Each refusal case asserts three things: exit 1, no new comment folder, the card byte-identical. The message is on stderr.

- A CRLF card, at the key gate and below it (the old form). Fails before: a comment folder appears.
- A card with LF frontmatter and a CR in the body. Fails before: it posts and exits 0.
- A blank first line, a card with no frontmatter, a first line `--- `. Fails before: a comment folder appears.
- A closing fence `--- ` with no `modified` key. Before: exit 0, a comment, the card unmarked.
- A closing fence `--- ` with a `modified` key. Before: exit 0, a comment, the card marked.
- A closing fence `--- ` with body lines starting `waiting:` and `modified:`; the body stays byte-identical. Before: exit 0, a comment, those lines overwritten.
- No closing fence. Before: exit 0 and a comment; with a `modified` key the card is written, without it left unmarked.
- An LF card: the question posts and `waiting` is set, as today. Passes before and after.
- `tests/smoke.sh --only post_comment,lint_ask`, then all of `tests/smoke.sh` before merge.

## Done when

- The repro exits 1 with the guard's message, and the card has no comment folder.
- The three first-line cases do the same with the no-frontmatter message.
- The closing-fence cases do the same with the closing-fence message.
- No measured shape under "What is wrong" ends with a question posted and the card unmarked, and none exits 0 with the card unmarked.
- An LF card behaves as before and every existing `post-ask.sh` case passes unchanged.
- The header and `docs/scripts/work.md` name all three causes.

## Risks

- A `--- ` fence, opening or closing: the validator accepts the card and `post-ask.sh` will refuse it. An opening one fails today after the post, and `move-card.sh` already refuses it. A closing one with a `modified` key works today.
- Accepted change: under a held lease, a CRLF card gets exit 1 with the CR message where today the lease check gives exit 3 and a Lease lost record. A CRLF card cannot be staked, nothing is written, and the exit-3 path itself is untouched.
- The guard is not on main yet. If it merges as something other than a whole-file check callable on one file before the first write, or does not merge at all, this goes back to counsel.
- [The shell-reader fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2), [the stderr notes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8) and [the label-write fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f) also edit `docs/scripts/work.md` and `tests/smoke.sh`, in other places.

## Recommendation

Build: three early refusals in one script, once the shell-reader fix has merged its guard.

## Source

Found while shaping [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2); its counsel ruled it out of that card.
