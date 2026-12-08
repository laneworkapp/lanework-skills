---
schema: 1
kind: card
title: "A comment's author is read only in its plain spelling by the shell readers: any spelling the validator passes must read the same"
order: 244736
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T15:30:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A comment's author (`by`, `kind`, `session`, `name` inside `created`) is read by the shell readers only when the inner keys are written plain, so a comment spelled `by :`, `kind :`, `session :`, `name :` or `"by":` reads as another author, and an agent's comment can read as the owner's.

## What is wrong

The board validator passes every spelling below and PyYAML reads the same `by` map from each; no writer of ours makes them, so they arrive by hand or from another tool. Run on throwaway files and a throwaway board against main `6966f0a5`, one agent comment per spelling:

| Inner key written | `by_read` / `by_kind` | `comment_facts`, `comment_row` | `arm-pass.sh` `row` |
|---|---|---|---|
| plain | session, name, `agent`, a session's work | `agent` | `agent`, session |
| `kind :` (flow or block, blank or tab) | kind empty, not a session's work | `other` | `agent`, no session, not an agent |
| `session :` | no session, not a session's work | `agent` | no session |
| `by :` | no session, no name | `human` | `owner` |
| `"by":` | reads fine | `human` | `owner` |
| `name :` | no name (`name : board` is no longer the app's) | `agent` | `agent`, not `board` |
| block `session :` under `kind: agent` | kind `agent     session : s1` | `other` | no session |
| block `name :` first under `by:` | garbled | `agent` | as garbled |

- `kind :` does not read as the owner in `lib.sh`: it reads as no kind, which `comment_facts` prints as `other` and `by_work` takes as not a session's work.
- The owner reading comes from `by :` and from quoted `"by":`, through the three `by:` regex tests that stand in front of `by_kind` (`comment_facts`, `comment_row`, `row`), and from `kind :` and `"kind":` in `settle-question.sh`, where `is_recap_click` takes an agent's `Recap:` comment as the owner's click.
- A quoted inner key does not read fine everywhere. `by_read` and `by_kind` take it, but the three `by:` tests in front of them and the two `kind:` matches in `settle-question.sh` (`is_recap_click`, `newest_ask`) do not. `"kind":` reads as no kind there, and under `"kind":` `is_recap_click` takes an agent's `Recap:` as the owner's click.

## Proposal

One worker, one branch, the red cases first in their own commit.

- **One inner-key rule, the one `lib.sh` has.** `KEY_TOK` and `KEY_END` stay the rule for a key inside a stamp (`fm_key` is a line rule and cannot find a key in a flow map). `KEY_END` takes blanks before the colon, so `by_kind`, `by_read` and its walk read `kind :`, `session :`, `name :`, `by :` as the plain keys, flow and block. The set of garbled values does not grow: a bare value holding a key end is garbled today with or without the blank.
- **No reader keeps its own test of an inner key of the author.** Whether `created` holds a `by` is answered by `lib.sh` with the same rule, and `comment_facts`, `comment_row` and `arm-pass.sh` `row` ask it in place of their `by:` regex. `is_recap_click` and `newest_ask` take the kind from `by_kind` in place of `kind:[ \t]*agent`. A kind that is neither `agent` nor `human` counts as it does today.
- **Docs and headers in the same change**: the `lib.sh` comments on `KEY_END`, `by_kind` and `by_read`, the `BY_KIND_AWK` and `BY_READ_AWK` lines of `docs/scripts/lanework.md`, and one sentence on each page of a script whose read changes.

**Not**

- Not the comment's time. An inner `at :` or `"at":` loses the time in `row` and `comment_row` (an empty time) and, by the code, in `lint-leases.sh`, `newest_ask`, `thread`, `post-ask.sh` `newest` and the two same-second greps: seven ad hoc matches in seven scripts, two of them gating a write. Left out. [The created key card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99) leaves it out and [lint-stamps' inner keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963) hands it on, so no card holds it yet.
- Not the claim. `lease.sh` `read_claim` reads no session and no `until` from `claimed: {by: {..., session : "s"}, until : ...}` or the quoted forms (run on the function alone), so a held card reads as voided. Only `lease.sh` writes `claimed`, and that reader is a lease's safety. Left out.
- **No card is filed yet for either left-out class.** [One frontmatter reader for every script](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) (Shaping) may absorb both; they are filed, or folded there, once it is ruled on.
- Not a second key pattern, not `fm_key` inside a stamp, not a YAML parser. The limits `by_read` states (an anchor, a tag, a block scalar) stay.
- Not `lint-stamps.sh`, `heal-board.py`, `lanework-merge.py`, or a writer: every writer of ours writes the plain keys.

## Files

| Path | Change |
|---|---|
| `skills/lanework/scripts/lib.sh` | `KEY_END`; `comment_facts`; one function answering "does `created` hold a `by`" with the one rule; headers of `KEY_END`, `BY_KIND_AWK`, `BY_READ_AWK` |
| `skills/work/scripts/lint-waiting-clears.sh` | `comment_row` asks it |
| `skills/watch/scripts/arm-pass.sh` | `row` asks it |
| `skills/discovery/scripts/settle-question.sh` | `is_recap_click`, `newest_ask` take the kind from `by_kind` |
| `skills/work/scripts/lint-leases.sh` | no edit expected; its session read goes through `by_read` and follows. Confirm at build |
| `docs/scripts/lanework.md` | the `BY_KIND_AWK` and `BY_READ_AWK` lines |
| `docs/scripts/work.md`, `watch.md`, `discovery.md` | one sentence per changed script's page |
| `tests/smoke.sh` | the cases below, in `sec_by_read` and the sections of the scripts above |

No flag, exit code or output format changes. No skill is added or renamed.

## Order and overlap

- **After [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) and [the created key card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99), never beside either**: the order is ed1f335f, e38bfe6a, this. e38bfe6a edits `comment_facts`, `comment_row`, `row`, `is_recap_click` and `newest_ask` on the same lines and rewrites the key line handed to `by_read`. Neither is on `main` yet, so this body is written against `main` as it is; the line shapes are read again before the build.
- [lint-stamps' inner keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963): no shared script and no `lib.sh` edit. It shares `tests/smoke.sh` and `docs/scripts/work.md` in other sections. No order; the second rebases.
- [The lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566) and [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925): this card edits `lib.sh` at `comment_facts` and from `KEY_TOK` to the end of `BY_READ_AWK`, below `union_labels`, so their never-beside rule does not fire. No order; the second rebases, and each owes its own `full` run, one at a time.
- [lease.sh and a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0): no shared line.
- [One frontmatter reader for every script](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) may absorb this card, as it lists it. If it does, this one is its first slice; until it is ruled on, this one stands.

## Verification

On throwaway boards; every fixture passes the board validator. Red on `main` with e38bfe6a in, green after.

- Per inner key (`by`, `kind`, `session`, `name`), spaced and quoted, flow and block: `by_read` gives the session, name and verdict the plain spelling gives, and `by_kind` the kind (`sec_by_read`). `comment_facts` and `comment_row` print `agent`. `arm-pass.sh` names the author `agent` with its session, and `name : board` as `board`. `lint-leases.sh` sees the START of a `session :` comment. `is_recap_click` refuses an agent's `Recap:` comment and `newest_ask` finds an agent's ask under `kind :` and `"kind":`. `is_context_click` does not take an agent's comment for a click.
- Green before and after: every existing pin of `sec_by_read`, unchanged (a pin that must turn goes back); a human comment spelled `kind : human` reads as human; a comment with no `by` reads as the owner's; `subkind :` is no kind; `session :` beside `by` or one map down is no session; a colon in a quoted value (`name: "a : b"`) and `a :b` in a bare one read as now; a plain board prints and writes the same bytes; CRLF as now.
- Green before and after: a bare `name: a : b`, flow and block, is garbled today and stays garbled with the same session, name and verdict (`name: a :` the same; `name: a :b` and `name: "a : b"` clean in both). PyYAML refuses `{name: a : b}`, so there is nothing for the app to match.
- Pins that move: `by_kind`'s cut of a bare kind inside an already-garbled block. `kind: agent x : y` reads `agent x : y` today and `agent` after; `kind: agent : y` reads `agent : y` today and empty after; `kind: human x : y` reads `human x : y` today and `human` after (inferred; with a session, a session's work turns to not one). Accepted as the rule's own reading; the smoke pins the three and the `by_kind` header says it.
- `bash -n` on each changed script; `lib.sh` changes, so `tests/scope.sh main` names `full`, owed on `main`.

## Done when

- Each of the four inner keys of the author, spaced or quoted, flow or block, reads as the plain spelling in `by_read`, `by_kind`, `comment_facts`, `comment_row`, `arm-pass.sh` `row`, `is_recap_click` and `newest_ask`.
- No reader outside `lib.sh` keeps its own test of an inner key of the author.
- A plain board, a CRLF comment and every existing `sec_by_read` pin read and print as on `main`.
- The cases above pass and were seen red; `full` passes; the headers and the docs pages say it.

## Risks

- `by_kind` and `by_read` are read by five scripts: a wrong author or session verdict clears a waiting mark, arms a pass or hides a worked-without-a-lease finding, with no failing case on a plain board. Review is adversarial.
- The `KEY_END` change reaches every place `KEY_END` is spliced. What moves is `by_kind`'s cut of a bare kind inside an already-garbled block (the three pins above), accepted as the rule's own reading.

## Open calls

None. Settled by the counsel record and the repo's rules: the author only, one rule in `lib.sh`, the time and the claim left out, built after ed1f335f and e38bfe6a.

## Recommendation

Build, after ed1f335f and e38bfe6a are on `main`: one worker, one branch, sonnet, adversarial review. Back to counsel if e38bfe6a lands in another shape, an existing `sec_by_read` pin changes, the `by` question needs a second pattern, `is_recap_click` cannot take `by_kind` without changing a verdict on a plain comment, or a reader or writer of the author turns up outside the scripts above.

## Source

Found by the shaper of e38bfe6a on throwaway files, widened by the counsel record on this card (the table above is its run). Nothing was built.
