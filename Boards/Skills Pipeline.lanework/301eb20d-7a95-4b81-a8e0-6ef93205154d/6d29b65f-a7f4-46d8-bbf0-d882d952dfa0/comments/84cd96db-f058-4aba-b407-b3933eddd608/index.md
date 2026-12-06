---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:35:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:35:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build it, wider than the title and narrower than the stamp: every shell reader takes a comment's author (`by`, `kind`, `session`, `name`) by the one inner-key rule in `lib.sh`, spaced or quoted; the time and the claim are other cards; built only after e38bfe6a is on `main`**

- **Approach**:
  - **Reproduced on throwaway files and a throwaway board, main `6966f0a5`.** One agent comment per spelling. The board validator passes every one, and PyYAML reads the same `by` map from each.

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

    `settle-question.sh` `is_recap_click`: an agent's `Recap:` comment is taken as the owner's click under `kind :` and under `"kind":`.
  - **Two things in the body to correct.** `kind :` does not read as the owner in `lib.sh`: it reads as no kind, which `comment_facts` prints as `other` and `by_work` as not a session's work. The owner reading comes from `by :`, and from `"by":`, through the three `by:` tests that stand in front of `by_kind` (`comment_facts`, `comment_row`, `row`), and from `kind :` and `"kind":` in `settle-question.sh`. And a quoted inner key does not read fine everywhere: `by_read` and `by_kind` take it, the tests in front of them and the two `kind:` matches in `settle-question.sh` do not. The title is retitled to say author and any spelling.
  - **One inner-key rule, the one `lib.sh` has.** `KEY_TOK` and `KEY_END` stay the rule for a key inside a stamp (`fm_key` is a line rule and cannot find a key in a flow map). `KEY_END` takes blanks before the colon, so `by_kind`, `by_read` and its walk read `kind :`, `session :`, `name :`, `by :` as the plain keys, flow and block. The set of garbled values does not grow: a bare value holding a key end is garbled today with or without the blank.
  - **No reader keeps its own test of an inner key of the author.** Whether `created` holds a `by` is answered by `lib.sh` with the same rule, and `comment_facts`, `comment_row` and `row` ask it in place of their `by:` regex. `is_recap_click` and `newest_ask` take the kind from `by_kind` in place of `kind:[ \t]*agent`.
  - **Docs and headers in the same change**: the `lib.sh` comments on `KEY_END`, `by_kind` and `by_read`, the `BY_KIND_AWK` and `BY_READ_AWK` lines of `docs/scripts/lanework.md`, and one sentence on each page of a script whose read changes.
- **Not**:
  - Not `by_read` and `by_kind` alone, as the title has it: `by :` would still read as the owner in three readers, which is the fault worth the card.
  - Not the time. An inner `at :` or `"at":` loses the comment's time in `row` and `comment_row` (run: an empty time), and by the code in `lint-leases.sh`, `newest_ask`, `thread`, `post-ask.sh` `newest` and the two same-second greps. [The created key card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99) leaves it out and [lint-stamps' inner keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963) hands it to that card, so no card holds it. It is seven ad hoc matches in seven scripts, two of them gating a write, and none goes through `lib.sh`'s rule: its own Issue, named in this body as left out.
  - Not the claim. `lease.sh` `read_claim` reads no session and no `until` from `claimed: {by: {..., session : "s"}, until : ...}` or the quoted forms (run on the function alone), so a held card reads as voided. Only `lease.sh` writes `claimed`, and that reader is a lease's safety: its own Issue, never folded in here.
  - Not a second key pattern, not `fm_key` inside a stamp, not a YAML parser. The limits `by_read` states (an anchor, a tag, a block scalar) stay.
  - Not `lint-stamps.sh`, `heal-board.py`, `lanework-merge.py`, or a writer: every writer of ours writes the plain keys.
  - Not closed as moot. No writer of ours makes the spelling, but the validator passes it and a wrong author clears a waiting mark, arms a pass or takes an agent's line for the owner's click.
- **Split and order**: one worker, one branch, the red cases first in their own commit.
  - After [the created key card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99), never beside it: it edits `comment_facts`, `comment_row`, `row`, `is_recap_click` and `newest_ask` on the same lines, and rewrites the key line handed to `by_read`. That card waits for [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24), so the order is ed1f335f, e38bfe6a, this. The proposal is shaped now, against `main` as that card's body says it will be; the line shapes are read again before the build.
  - [lint-stamps' inner keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963): no shared script and no `lib.sh` edit there. It shares `tests/smoke.sh` and `docs/scripts/work.md` in other sections. No order; the second rebases.
  - [The lossy-shapes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566) and [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925): this card edits `lib.sh` at `comment_facts` and from `KEY_TOK` to the end of `BY_READ_AWK`, all below `union_labels`, so their never-beside rule does not fire. No order between them and this; the second rebases and each owes its own `full` run, one at a time. `docs/scripts/lanework.md`: their row is `compact_fm`, this one's the two `BY_*_AWK` lines.
  - [lease.sh and a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0): no shared line once the time is left out.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: adversarial. `by_kind` and `by_read` are read by five scripts, and a wrong author or session verdict clears a waiting mark, arms a pass or hides a worked-without-a-lease finding with no failing case on a plain board.
- **Verify**, on throwaway boards; every fixture passes the board validator:
  - Red on `main` with e38bfe6a in, green after. Per inner key (`by`, `kind`, `session`, `name`), spaced and quoted, flow and block: `by_read` gives the session, name and verdict the plain spelling gives, and `by_kind` the kind (`sec_by_read`). `comment_facts` and `comment_row` print `agent`. `arm-pass.sh` names the author `agent` with its session, and `name : board` as `board`. `lint-leases.sh` sees the START of a `session :` comment. `is_recap_click` refuses an agent's `Recap:` comment and `newest_ask` finds an agent's ask under `kind :` and `"kind":`. `is_context_click` does not take an agent's comment for a click.
  - Green before and after: every existing pin of `sec_by_read`, unchanged (a pin that must turn goes back); a human comment spelled `kind : human` reads as human; a comment with no `by` reads as the owner's; `subkind :` is no kind; `session :` beside `by` or one map down is no session; a colon in a quoted value (`name: "a : b"`) and `a :b` in a bare one read as now; a plain board prints and writes the same bytes; CRLF as now.
  - `bash -n` on each changed script; `lib.sh` changes, so `tests/scope.sh main` names `full`.
- **Open calls**: none
- **Back if**:
  - e38bfe6a lands in another shape than its body, or does not land
  - an existing pin of `sec_by_read` or a plain-board line changes
  - the `by` question cannot be answered from the one rule without a second pattern, or `is_recap_click` cannot take `by_kind` without changing a verdict on a plain comment (a kind that is neither `agent` nor `human` counts as it does today)
  - a reader of the author outside `lib.sh`, `lint-waiting-clears.sh`, `arm-pass.sh`, `lint-leases.sh` and `settle-question.sh` turns up, or a writer that makes the spelling
  - the time cannot be left out of a line this card edits without leaving that line half fixed
