---
schema: 1
kind: card
title: "lint-leases and arm-pass read session and name differently in a few hand-written shapes"
order: 22528
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T23:52:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
waiting: {for: anyone, since: 2026-12-05T12:47:43Z, comment: 27af1210-b734-4db2-8864-68cd61199135}
modified: {at: 2026-12-05T12:47:44Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`lint-leases.sh` and `arm-pass.sh` read a comment's `created.by.session` and `name` through one reader in `lib.sh`, as YAML reads them, so both reach the same verdict on every comment.

## What is wrong

Each script has its own patterns. `row()` in `skills/watch/scripts/arm-pass.sh` reads a quoted value first and cuts a bare one at the next `key:` (`by_val`). `skills/work/scripts/lint-leases.sh` also tries a quoted form, but awk takes the longest alternative, so the bare one wins whenever anything follows the closing quote. They also join the block differently (spaces in one, line ends in the other).

Measured by running both readers as they stand on main over hand-written comment files. "Counts" means the comment is taken as a session's work (`unstaked`, `worked without a lease`).

| `created.by` as written | `arm-pass.sh` today | `lint-leases.sh` today | after |
|---|---|---|---|
| flow `session: "merge" }` | not | counts (`merge"`) | not |
| bare `session: merge"` | counts | not | counts |
| block `session: "merge"` then blanks, or `# c` | not | counts | not |
| block `session: merge # c` | counts | counts | not |
| `session: merge x:y` | not (reads `merge`) | counts | counts, `merge x:y` |
| `session: fix: a` (YAML refuses it) | not (reads empty) | counts | counts |
| `session: merge\|x` | not (reads `merge`) | counts | counts |
| `session: "me\"rge"` | counts as `me\` | counts as `me\"rge` | counts, `me"rge` |
| `session: 'it''s'` | `it` | `it''s` | `it's` |
| `session: "a\|b"` | `a/b` | `a\|b` | `a\|b`, never equal to `a/b` |
| block quoted session over two lines | `ab`, blanks, `cd` | splits its record in two | `ab cd` |
| block bare session over two lines | `ab`, blanks, `cd` | `ab` | `ab` |
| `name: "a session: merge"`, `session: s1` | counts, reads `merge"` | not | counts, `s1` |
| `"session": "s1"` (quoted key) | not | not | counts |
| flow `session:abc` (no blank: no such key) | counts | counts | not |
| `name: "healer" ,` | not | counts | not |
| flow `name: "board" ,` | board, not | counts | board, not |
| `name: healer"` | counts | not | counts |
| block `name: board` as the last key | prints `agent`, not `board` | not | board comment: no reply, not work |
| block `name: healer # c` | counts | counts | not |
| block `name: board # c` | counts | counts | board comment, not |
| `"name": healer` | counts | counts | not |

Two older descriptions of this card were wrong or loose: `lint-leases.sh` does have a quoted alternative (it loses to the longer match), and `session: fix: a` is not valid YAML.

## Proposal

The reference is the YAML reading of the map, because the app parses the file with a YAML parser. Where the scripts differ, the YAML value wins; neither script's present read is the reference.

- One awk function in `lib.sh`, spliced into both programs like `BY_KIND_AWK`. Both call it for `session` and `name`. No second pattern for either key stays in either script, the `name: board` test in `row()` included.
- Both scripts hand it the same block, lines joined the same way, so a line end closes a bare block value and the blanks-before-a-next-key guess goes. `by_kind` must read the joined block as it did before.
- It finds a key as an entry of the map, never as text inside another entry's value, by the key rule of [by_kind misses kind:human with no blank, a quoted next key and a second kind key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093): colon then blank or end, quoted keys included. One definition serves both functions.
- Quoted: to the closing quote, with that style's escapes (`\\` and `\"` in double quotes, `''` in single; any other escape stays as written, which can only make a value count as work). Bare: trimmed, cut at a blank-then-`#` comment, and in flow form at `,` or `}`. A bare `null` or `~` is no value.
- It returns the value itself. Each caller escapes for its own record (`\|` in `row()`, tab and newline in the lint) so that two different sessions stay different.
- Frontmatter YAML cannot parse (a bare `: `, an unclosed quote, a key written twice): both scripts agree, and the comment is never read as the `merge` or app exception. A garbled value counts as work.
- `lint-leases.sh` runs its stage-1 awk under `LC_ALL=C`, as `row()` does.

Every shape an existing writer produces (`by_of`, the merge skill's comment, the app's flow form) gives the same output lines as before.

Not chosen: porting `row()`'s read into the lint (two copies is how they parted, and `row()` is itself wrong against YAML); a Python reader (`row()` runs once per comment). `lease.sh`'s read of `claimed.by` is another key, written by one script, and stays.

The `kind: agent` test depends on the open call below. Under A, both scripts take the value from `by_kind`, handing it the block with the `session` and `name` entries cut out. Today block `kind: agent # c` counts in `arm-pass.sh` and not in the lint; YAML says it counts.

## Files

- `skills/lanework/scripts/lib.sh`: the shared reader and its comment; the key rule shared with `BY_KIND_AWK`.
- `skills/watch/scripts/arm-pass.sh`: `row()` calls the reader; `by_val` and the `name: board` pattern go; the header paragraph on `session` and `name`.
- `skills/work/scripts/lint-leases.sh`: the stage-1 awk calls the reader; the header paragraph on `worked without a lease`.
- `docs/scripts/lanework.md` (`lib.sh`), `docs/scripts/watch.md` (`arm-pass.sh`), `docs/scripts/work.md` (`lint-leases.sh`).
- `tests/smoke.sh`: one shape table, run by `sec_arm_pass` and `sec_lint_leases`.

## Verification

- One table of shapes defined once in `tests/smoke.sh`, each with its expected value written from the YAML reading, run through both scripts on a throwaway board. Every row of the table above is in it, with a quoted name containing `session:` and a duplicated `session` key in both orders.
- Red before on every row whose "today" differs from "after"; green after.
- Every writer's shape gives byte-identical output lines before and after, from both scripts.
- Putting either script's old pattern back turns a case red.
- Every kind row added by the `by_kind` card passes unchanged.
- `tests/smoke.sh` whole, since every script sources `lib.sh`.

## Done when

- Every row of the shared table gets the same value and verdict from both scripts, equal to the "after" column.
- Neither script holds its own pattern for `session` or `name`.
- Under open call A, no row of `kind` shapes gets a different verdict from the two scripts.

## Risks

- Byte-level awk on BSD awk, in a reader every lint line depends on. A mistake shows up as false or missing `no lease` findings.
- Session values also pair the lint's two-STARTs finding; a corrected value can add or remove one on a hand-written thread.
- A bare value folded over two lines reads as its first line only, unlike YAML. Accepted.
- `merge/scripts/lanework-merge.py` `is_merge_comment` also looks for the literal text `session: "merge"`. It recognises the script's own uncommitted comment and reads no value, so it is left alone.
- `settle-question.sh` has its own `kind: agent` patterns. Not touched here.
- Order: after the `by_kind` card has merged, never in parallel. [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2) shares `lib.sh` and `sec_arm_pass`, no function; never in parallel.

## Open calls

- Does the `kind: agent` test move into this card? **A (recommended):** fold it in here; the done-when "same verdict" cannot hold without it. **B:** move it into the `by_kind` card, which builds first. **C:** a card of its own.

## Recommendation

Build, after the `by_kind` card: one reader replaces two sets of patterns that disagree (opus to build, adversarial review, one worker on one branch).

## Source

Notes from the review of [The merge-comment smoke cases pass on a prefix match and skip the real-then-merge order](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471) and [arm-pass reads the wrong session from a block-form by map, so it disagrees with lint-leases on a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed717d37-4525-436b-ab5a-f8c6b7ab6f61).
