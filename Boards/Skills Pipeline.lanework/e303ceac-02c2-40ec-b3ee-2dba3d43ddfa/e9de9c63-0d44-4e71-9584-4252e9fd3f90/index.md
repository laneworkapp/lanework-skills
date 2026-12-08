---
schema: 1
kind: card
title: "lint-stamps matches the created, modified and waiting keys only in their plain spelling"
order: 243712
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T09:24:08Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`lint-stamps.sh` finds a future `created`, `modified` or `waiting` stamp under any spelling of its key that the validator passes (`modified :`, `"waiting":`, `'created':`), and names the field in its plain form.

## What is wrong

`skills/work/scripts/lint-stamps.sh` opens a key with `/^[A-Za-z-]+:/`, so a key line spelled with a blank before the colon or in quotes is no key. Reproduced on throwaway single-file cards, main `4cbe68b5`; the validator passes every card below, and a stamp in 2099 is the future one:

| Card holds | Prints today | Wanted |
|---|---|---|
| `modified :` or `waiting :` flow | nothing | `modified.at`, `waiting.since` |
| `"modified":`, `"created":` flow | nothing | `modified.at`, `created.at` |
| `'modified':` flow | nothing | `modified.at` |
| block `"waiting":` after `"labels": []` | nothing | `waiting.since` |
| plain `created:` (past), then block `"modified":` (2099) | `created.at` | `modified.at`, and no `created.at` |
| plain `modified:` (past), then `my_key:` with an indented `at:` (2099) | `modified.at` | nothing: the block under `my_key` is not a stamp |

The last two are a wrong field name and a false finding: a key line the pattern does not know leaves the block open under the key before it. An underscore, a digit or a dot in a key does the same as a quote. Plain-key cards print the same lines as before.

The same pattern also tests the value (`^key:[ \t]*\{`), so the key and the value test are fixed together.

## Proposal

Splice `FM_KEY_FN` from `lanework/scripts/lib.sh` (the function alone, as `post-ask.sh` and `lease.sh` do), never `FM_KEY_AWK` (its CR rule is not wanted: this program drops the CR itself) and never a second pattern. In the awk program, `"$SHOW_NAME_AWK$FM_KEY_FN"`, then:

1. **Every top-level key line sets the current key.** A line that does not start with a blank, `#` or a list dash, and has a key by `fm_key`, sets `key = fm_key($0)`. Any spelling, any key (`my_key`, `"labels"`), so a block closes when the next key line opens.
2. **The flow test reads what follows the first colon.** `fm_key($0) == key` and the text after the first colon starts (after blanks) with `{`, then `top($0, name)` as now. A block line (`^[ \t]+at:`), `top`, the quote strip and the `Z` compare are not changed.
3. **Output is unchanged**: the field is `created.at`, `modified.at` or `waiting.since`, whatever the file's spelling.
4. An empty `waiting :` has no flow and no block line, so it is silent as today.

Prototyped on the cards above in a throwaway copy: every wanted line prints, the wrong-field and `my_key` cases print as wanted, and plain, past, empty-`waiting :` and inner-key cards print what main prints.

Left out, one Issue each: [the inner keys of a stamp in a quoted or spaced spelling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963), `{"at": ...}`, `"at":` and `at :` (the validator passes them and `top` and the block line miss them; counsel keeps the block-line read as it is), and [four readers of a comment's created key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99) (`post-ask.sh`, `lint-waiting-clears.sh`, `arm-pass.sh`, `lib.sh`).

## Files

| Path | Change |
|---|---|
| `skills/work/scripts/lint-stamps.sh` | the three edits above; header: a key is found in any spelling the validator passes |
| `docs/scripts/work.md` | `lint-stamps.sh` section only: the Reads row and the bullets say any spelling of the three keys is read, and the field is named plain |
| `tests/smoke.sh` | `sec_lint_stamps`: the cases below, added after the byte-order-mark case |

No edit to `lib.sh`.

## Verification

Tests first, red, in their own commit. Cards are single files on a throwaway board (the script takes one), each with a stamp in the future and the clock-relative past for the silent ones:

- Red today, one finding each, exit 1: `modified :`, `"modified":`, `'modified':`, `"created":`, `waiting :`, `"waiting":`, in flow and in block form, named `modified.at`, `created.at` or `waiting.since`.
- Red today: a block `"modified":` (future) under a plain `created:` (past) prints `modified.at` and no `created.at`.
- Red today: a `my_key:` block holding a future `at:` after a past `modified:` prints nothing.
- Green before and after: the same spellings with a past stamp are silent; an empty `waiting :` is silent; a CRLF card and a marked card spelled `"modified":` read as the plain ones do; every existing case in the section; a plain card prints the same bytes.
- `bash -n` on the script; `tests/smoke.sh --only <the line tests/scope.sh main prints for it>` (`lint_stamps` and the sections named with it). The full run is owed on `main`.
- The validator passes every fixture card.

## Done when

- A future `created`, `modified` or `waiting` stamp is one finding under each spelling above, flow or block, named in the plain form.
- A key line of any spelling closes the block before it: no wrong field name and no finding under an unrelated key.
- A plain board prints the same bytes and exits the same.
- The script header and the `docs/scripts/work.md` section say it; the sections `tests/scope.sh main` names pass.

## Risks

- A quoted key holding an escape or a colon is no key (accepted limit, stated in `lib.sh`).
- Closing the block on any key line stops a finding that the old pattern wrongly attributed to `modified` or `waiting` (the `my_key` case). That is the fix.
- Order with [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24): no shared script. It shares `docs/scripts/work.md` (different sections) and `tests/smoke.sh` (different sections), so the two may land in one batch; one branch each, the second rebased on the first. Neither waits for the other: `FM_KEY_FN` is in `lib.sh` on main.

## Open calls

None. Settled by the counsel record and the repo's rules: one shared key rule for the three keys, output names stay plain, the follow-ups left out.

## Recommendation

Build: one worker, one branch, sonnet, standard review (the lint writes nothing).

## Source

Split from [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24), on counsel's call. Reproduced and prototyped on throwaway cards.
