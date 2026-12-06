---
schema: 1
kind: card
title: "post-ask fails unpredictably on a card with a byte that is not UTF-8"
order: 18432
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T21:31:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:19:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:49:34Z
---
`post-ask.sh` refuses a card whose `index.md` is not valid UTF-8 before anything is written, and a restamp that fails after the post exits 1 with the set-by-hand message.

## What is wrong

A card holding a byte that is not UTF-8 gets one of three outcomes under `en_US.UTF-8`. Measured on throwaway boards, with `main` and with `fix-postask-crlf` at `eb35d9ca` (same results):

| Where the byte is | `CLAUDE_CODE_SESSION_ID` | Outcome |
|---|---|---|
| Frontmatter | set | Exit 1, nothing written. `lease.sh check` dies in awk. |
| Frontmatter | unset | **The question posts, exit 2, card unmarked.** The restamp awk in `post-ask.sh` dies. |
| Body only | either | Exit 0, posted and marked, on a card the validator fails (`not-utf8`). |

- The frontmatter rows were measured with: a Latin-1 byte in a quoted title, `0xFF` in a second key and in a comment line, a cut-off two-byte sequence, an encoded surrogate, an overlong pair, and a code point above U+10FFFF.
- Both failing rows print `awk: towc: multibyte conversion failure`; neither names the fault or the fix.
- Under `LC_ALL=C` such a card posts and is marked.
- A second fault needs no bad byte: the restamp awk has no failure branch, so any failure there exits with awk's code. Forced with an `awk` that fails only for the restamp: exit 2, one comment, card unchanged. The header says exit 2 writes nothing.

Repro, from the repo root:

```sh
T="$(mktemp -d)"; B="$T/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo q > "$T/body"; echo "Ship it?" > "$T/ask"
C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$T/body" --model m)
perl -pi -e 's/^kind: card$/kind: card\nx: \xff/' "$C/index.md"
env -u CLAUDE_CODE_SESSION_ID LC_ALL=en_US.UTF-8 skills/work/scripts/post-ask.sh "$B" "$(basename "$C")" --body "$T/ask" --for anyone --model m
echo $?; ls "$C/comments"   # 2, one comment
```

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc/5b8eb490-60b3-4eb0-8e46-138de4935364).

**1. A guard in `lib.sh`, beside `bom_free` and `cr_free`, in the same three shapes.**

- `has_non_utf8 <file>`: true only when the file reads and does not decode.
- `utf8_note <file>`: `<script>: <file> is not valid UTF-8, which the app and the validator refuse: save it as UTF-8, then run again; nothing written`.
- `utf8_free <file>...`: the note and return 1 for the first bad file.
- The test is Python's strict decode (`python3 -I`), the same call the validator makes. `iconv` passes a code point above U+10FFFF, and Perl's `utf8::decode` passes a surrogate: both measured, so neither is used.
- Whole file, body included.

**2. `post-ask.sh` calls it right after `cr_free`**, ahead of the key, the lint, the clock wait and `post-comment.sh`. Exit 1, nothing written. The BOM and CR messages keep precedence.

**3. The restamp awk's failure joins the existing branch**: `ask <uuid> landed, but the card could not be restamped; set waiting by hand`, exit 1.

Not changed: the locale of any reader, `lease.sh`, `post-comment.sh` (a comment is a new file beside the card).

Build after `fix-postask-crlf` is on `main`: same lines of `post-ask.sh`, same header sentence, same docs rows. Branch from a `main` that also holds `fix-session-name`, which adds to `lib.sh` and `docs/scripts/lanework.md`; nothing here uses its code, and a trial merge of the two branches is clean.

One worker, one branch, sonnet, standard review (adversarial if the diff changes a reader's locale or touches `lease.sh`). Tests first, in their own commit, red.

## Files

- `skills/lanework/scripts/lib.sh`: the three functions and their comment.
- `skills/work/scripts/post-ask.sh`: the guard call; the restamp's failure branch; the header's "Exit 1, nothing written" list gains the cause.
- `docs/scripts/work.md`: the `post-ask.sh` exit-1 "nothing written" row gains "a card that is not valid UTF-8 (anywhere in it, the body included)". The "ask landed" row stays.
- `docs/scripts/lanework.md`: three rows in the helper table.
- `tests/smoke.sh`: the cases below, in `sec_post_comment`.

## Verification

Locale set in each case, since a `C` locale does not reproduce the crash.

**Refusals**, each with `CLAUDE_CODE_SESSION_ID` set and unset (a throwaway id and its own `TMPDIR`), under `en_US.UTF-8`: exit 1, no comment, the card byte-identical, the guard's message on stderr, no `awk:` line.

| Shape | Before: session unset | Before: session set |
|---|---|---|
| Latin-1 byte in a quoted title; `0xFF` in a second key; cut-off two-byte sequence; encoded surrogate; overlong pair; code point above U+10FFFF | exit 2, comment posted | exit 1 with the awk line |
| Bad byte in the body only | exit 0, posted | exit 0, posted |

- One frontmatter shape also under `LC_ALL=C`. Before: posted and marked.
- On every shape the validator reports `not-utf8` on the card the guard refuses.
- A valid accented and CJK title posts and is marked, validator clean. Passes before and after.
- **Late failure**: an `awk` first on `PATH` that fails only when `LW_W` is set. Exit 1, the set-by-hand message, one comment, card unchanged. Before: exit 2, no such message.

**Runs**: `tests/smoke.sh --only post_comment` for red and green. `lib.sh` maps to `full` in `tests/scope.sh`, so the whole of `tests/smoke.sh` is owed before merge.

## Done when

- The repro exits 1 with the guard's message, and the card has no comment folder.
- No shape above ends with a question posted on a refused card, or prints an `awk:` line.
- A forced restamp failure exits 1 with the set-by-hand message.
- Every existing `post-ask.sh` case passes unchanged.
- The header and both docs pages say the same.
- The build's closing record gives the changelog sentence for the release, naming the narrowing: a card with a bad byte only in its body was posted to before and is refused now.

## Risks

- **Narrowing**: the body-only case works today and is refused after.
- **Lost lease, body-only byte**: today the lease check can answer exit 3 with a Lease lost record; the guard now answers first, exit 1, nothing written. The same accepted change [the CRLF refusal](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b) made for a CR.
- **Left as is, a bad byte in a sibling comment's frontmatter**: the ask posts and marks, exit 0, but an `awk:` line reaches stderr and that comment is left out of the newest-stamp read.
- **Left as is, `lease.sh`** still crashes on such a card for its other callers. A follow-up card, not this one: [lease.sh crashes on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0).
- The late-failure case is tied to the variable name `LW_W`.
- Near, not folded: [spaced and quoted keys in the restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) may edit the same restamp program, and [the reserved handle's spelling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38) edits the same script elsewhere.
- Back to counsel if: the guard and the validator disagree on any shape; another file crashes the path before the post or between post and restamp; the forced failure cannot be built without a bad byte; the fix needs `lease.sh` or a reader's locale.

## Open calls

None.

## Recommendation

Build: one guard and one failure branch, once `fix-postask-crlf` has merged.
