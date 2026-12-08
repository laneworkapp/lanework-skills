---
schema: 1
kind: card
title: "A comment's created key is read only in its plain spelling in ten places, and an agent's comment reads as the owner's"
order: 245760
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T14:55:43Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Ten places in eight scripts test a comment's `created` key in its plain spelling only, so a comment written with `"created":` or `created :` is read as having no time and no author, and an agent's comment is read as the owner's.

## What is wrong

The board validator passes `"created":` and `created :`, flow or block. The app, the heal (`emit_stamp`), `comment_file`, `found-board.sh`, `post-comment.sh` and the merge all write the plain key, so the spelling arrives only by hand or from another tool. It is worth fixing because the author is read from the same block as the time: with no block, the author falls to the owner.

Measured on throwaway boards against main `6966f0a5`, one agent comment per spelling (flow and block, `"created":` and `created :`; the plain key is the control). Every row is red on main:

| Place | Plain key | `"created":` or `created :` |
|---|---|---|
| `lib.sh` `comment_facts` | `agent` | `human` (4 of 4) |
| `settle-question.sh` `is_recap_click` | an agent's `Recap:` line is no click | taken as the owner's click (4 of 4) |
| `settle-question.sh` `newest_ask` | the ask's uuid | nothing |
| `arm-pass.sh` `row`, board of an agent ask, a START and a worked comment | `unmarked` and `unstaked` | `arm` alone: the ask is lost and the comment is no agent's |
| `lint-waiting-clears.sh` `comment_row` | `NO-QUOTE` for the ask | silent: the ask is no ask |
| `lint-leases.sh` stage 1 | one leased card, a `worked without a lease` finding | no leased card, no finding: the START is gone |
| `post-ask.sh` `newest` | the newest second | `0`: no wait past the second |
| `post-comment.sh` and `lease.sh` `post_record` same-second `grep` | a comment already at that second is seen | not seen in the flow spelling, so a second comment takes the same second (the block spelling is seen, by its `at:` line) |
| `lease.sh` `thread` | `<time><TAB><first line>` | an empty time column, which sorts first: with an older plain START and a newer quoted one, the `prior:` line of a takeover names the older |

Two things the counsel record names that the runs do not show. `lint-waiting-clears.sh` does not count the agent comment a human reply: the time is lost with the author, and a row with no time is dropped, so the effect is the ask vanishing. `arm-pass.sh` does not print `comment` for it for the same reason. The author misread that does act is `comment_facts` (so `is_context_click`), `is_recap_click`, and `arm-pass.sh`'s `unstaked` and `unmarked`.

**A second fault under the first, in `lib.sh`.** `by_read` takes the session and name from the block, and its key rule needs the colon straight after the key. So `created :` (blank before the colon) reads no session and no name even where `kind` is found (measured: session and name empty, kind `agent`). A fix that finds the key line in the readers and passes the line on unchanged would still leave `arm-pass.sh` and `lint-leases.sh` blind to a session. A key line passed to `by_read` is therefore rewritten as `created:` plus the text after its first colon. Prototyped in a throwaway awk on all four spellings, flow and block: session, name, kind and `in-reply-to` all read as the plain key reads them.

## Proposal

One worker, one branch, tests first in their own commit, red. Each reader tests the key with `fm_key` of `lib.sh`, spliced as the function alone (`FM_KEY_FN`, as `ed1f335f` and `e9de9c63` do), in place: no shared comment reader (`comment_row` and `comment_facts` hold the same lines, a refactor for its own card), no `FM_KEY_AWK` whole, no second key pattern.

**Built after [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) is on `main`, never beside it.** Its tree edits six of these scripts within lines of these readers, and it adds `FM_KEY_FN` and `wkey` to `lint-leases.sh` stage 1, which this card then uses for `created`. This body is written against main with that card not yet in: line shapes quoted below are main's, so rebase onto it before writing.

A key line, in every awk reader below, is a line that does not start with a blank, `#` or a list dash and has a key by `fm_key`: it sets the current key to `fm_key($0)`. Any spelling, any key, so a block closes when the next key line opens (the rule `e9de9c63` writes for `lint-stamps.sh`). The old `/^[A-Za-z-]+:/` cut `key` at the first colon; the two agree on every key the board writes.

1. `lib.sh` `comment_facts`: `FM_KEY_FN` spliced in; the key line sets `key` by `fm_key`; `created` lines collected as before. `is_context_click`, `arm-pass.sh`, `lint-waiting-clears.sh` and `settle-question.sh` call it and follow.
2. `lint-waiting-clears.sh` `comment_row`: the same; the `ask` regex already takes any spelling and stays.
3. `arm-pass.sh` `row`: the same; the key line handed to `by_read` is rewritten `created:` plus the rest after its first colon (see above).
4. `lint-leases.sh` stage 1: the `created` tests (`key == "created"`, the reset on a second `created`, the collecting lines) use the key `fm_key` gives, the variable `ed1f335f` adds or `fm_key($0)` directly; `kind` and `title` keep the first-colon cut they have. The key line of `created` is rewritten as in 3.
5. `post-ask.sh` `newest`: `FM_KEY_FN` spliced in front of `BOM_AWK`; the key by `fm_key`.
6. `settle-question.sh` `is_recap_click` and `newest_ask`: `inc` is set by `fm_key($0) == "created"` on each top-level line; `FM_KEY_FN` added to each awk. The inner `kind:` and `at:` matches stay as they are (below).
7. `lease.sh` `thread`: `inc` set by `fm_key($0) == "created"` on each top-level line, in place of the two `/^created:/` tests.
8. `post-comment.sh` and `lease.sh` `post_record`: the same-second `grep -E` takes one regex text defined once in `lib.sh` beside `FM_KEY_FN` (name `FM_KEY_CREATED_RE`), with a comment naming it `fm_key`'s rule for the fixed key `created`, held as `KEY_TOK` is: `("created"|'created'|created)[ \t]*:`, blank before the colon as `fm_key` has it. Both scripts splice it where they now have `^created:`; the block alternative is untouched. Neither script writes the pattern out.

**The `in-reply-to` key goes with the key line.** Items 1 to 3 set `key` for every key line, so a `"in-reply-to":` line is now found too. Its value must then be cut after the first colon, not by `sub(/^in-reply-to: */...)`, or a quoted key would be read as garbage where it is read as empty today. Items 1 to 3 cut it after the first colon, blanks and a pair of quotes dropped as now.

**A `created` written twice** reads as each reader reads it today: `comment_facts` and `comment_row` join the lines, `arm-pass.sh` and `lint-leases.sh` take the last. No new rule.

**Not**

- Not a card's own `created` or `modified` (`e9de9c63`), not `lanework-merge.py` (`388cb34b`; it reads `created` through `split_doc`), not `heal-board.py` (its own parser reads a quoted key), not `post-ask.sh` `SINCE` (it reads the comment it has just written, always plain).
- Not the inner keys of the stamp, `"at":`, `"by":`, `kind :`, `session :`, and the plain `kind:` and `at:` matches in `is_recap_click`, `newest_ask` and `thread`: [lint-stamps' inner keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963) for `lint-stamps.sh`, and [the inner-key Issue for `lib.sh`](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d29b65f-a7f4-46d8-bbf0-d882d952dfa0). Measured on `by_read` and `by_kind`: `by :` or `session :` reads no session, and `kind :` reads no kind, which is the owner. A quoted inner key reads fine.
- Not `ask` and `in-reply-to` as keys of other readers: the `ask` regexes already take any spelling.

## Files

| Path | Change |
|---|---|
| `skills/lanework/scripts/lib.sh` | `comment_facts` (1); the one grep key regex text (8) beside `FM_KEY_FN`; its header |
| `skills/work/scripts/lint-waiting-clears.sh` | `comment_row` (2); header |
| `skills/watch/scripts/arm-pass.sh` | `row` (3); header |
| `skills/work/scripts/lint-leases.sh` | stage 1 (4); header |
| `skills/work/scripts/post-ask.sh` | `newest` (5) |
| `skills/discovery/scripts/settle-question.sh` | `is_recap_click`, `newest_ask` (6) |
| `skills/lanework/scripts/lease.sh` | `thread` (7), `post_record` splices the lib.sh regex (8) |
| `skills/work/scripts/post-comment.sh` | the same-second `grep` splices the lib.sh regex (8) |
| `docs/scripts/work.md`, `watch.md`, `discovery.md`, `lanework.md` | one sentence on each script's page that reads a comment's stamp: the `created` key is found in any spelling the validator passes. Same change, as the repo's docs gate requires |
| `tests/smoke.sh` | the cases below, in `sec_lint_waiting`, `sec_arm_pass`, `sec_lint_leases`, `sec_post_comment`, `sec_discovery`, `sec_lease` and the `by_read` section |

No flag, exit code or output format changes. No skill is added or renamed.

## Verification

Tests first, red on main, in their own commit. Per reader, on a throwaway board: an agent comment spelled `"created":` and `created :`, flow and block, gives the author, time and session the plain spelling gives.

- `comment_facts` prints `agent`; `is_context_click` does not take an agent comment for a click.
- `arm-pass.sh` prints the plain board's `unmarked` and `unstaked`, and names no agent comment `owner`; `lint-waiting-clears.sh` lists the ask; `lint-leases.sh` sees the START and the `worked without a lease` finding.
- `is_recap_click` refuses an agent's `Recap:` comment; `newest_ask` finds the ask.
- `post-ask.sh` waits past the newest second; a second comment in the same second is refused by `post-comment.sh`, and `post_record` takes another second.
- `thread` prints the time; `prior:` names the newest START.
- `by_read` through `arm-pass.sh` and `lint-leases.sh` gets the session of a `created :` comment.
- A quoted or spaced `in-reply-to` is read as the plain one.
- One smoke case: a spelling `fm_key` reads as `created` (quoted, single-quoted, blank before the colon) is seen by the same-second grep in `post-comment.sh` and in `post_record`, from the one regex text.

Green before and after: plain boards print and write the same bytes, stamps and uuids aside; a CRLF comment reads as before; a `created` written twice reads as each reader reads it on main; every existing case in the sections. Every fixture passes the board validator.

`bash -n` on each changed script; `tests/smoke.sh --only <the line tests/scope.sh main prints>`. `lib.sh` changes, so that is `full`, owed on `main`. Review: adversarial, because `comment_facts` is read by three scripts and a wrong author verdict clears a waiting mark or arms a pass with no failing case on a plain board.

## Done when

- Each of the ten places reads a comment's `created` key, and its time, author and session, as it reads the plain key, for `"created":` and `created :`, flow and block.
- A plain board, and a CRLF or twice-written `created`, read and print as on main.
- The cases above pass and were seen red; the sections `tests/scope.sh main` names, and `full`, pass.
- The headers and the four docs pages say it.

## Risks

- `comment_facts` feeds `arm-pass.sh`, `lint-waiting-clears.sh` and `settle-question.sh`: one wrong author verdict clears a mark or arms a pass. Review is adversarial.
- A key line the old pattern did not know (`my_key:`, `"labels":`, an underscore or digit) now closes the `created` block. That is the intended read.
- Same lines as other cards: `ed1f335f` (above, must land first); [lease.sh crashes on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) (Approved) edits `thread`, `post_record`'s `grep` and `newest()` by prefix (`LC_ALL=C`), adjacent to items 5, 7 and 8, and says it goes back to counsel if one of them changes; [Scripts disagree on which lane a title names](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4) edits `arm-pass.sh` and `lint-leases.sh` lane titles, not these lines. Land in any order; the second rebases. `e9de9c63` shares `docs/scripts/work.md` and `tests/smoke.sh` in other sections.
- The by_read rewrite (item 3, 4) is local: a key line is rewritten in the awk's own copy of the block, never in the file.

## Open calls

None. Settled by the counsel record and the repo's rules: one change over every reader, the author as the fault that matters, `fm_key` in place, build after `ed1f335f`.

The second card is filed as [6d29b65f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d29b65f-a7f4-46d8-bbf0-d882d952dfa0): `lib.sh`'s `by_read` and `by_kind` do not read a blank before the colon in the stamp's own keys (`by :`, `session :`, `kind :`), and `kind :` reads as the owner.

## Recommendation

Build, after `ed1f335f` is on `main`: one worker, one branch, sonnet, adversarial review.

## Source

Found by counsel on [lint-stamps matches the created, modified and waiting keys only in their plain spelling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90), which fixes `lint-stamps.sh` only. Widened by the counsel record on this card. Every row above was run on throwaway boards; nothing was built.
