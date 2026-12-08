---
schema: 1
kind: card
title: "One frontmatter reader for every script: read the shape the app writes, refuse the rest"
order: 34816
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "Urgent"
    rank: 0
    color: "#C8283C"
    icon: {glyph: "exclamationmark.2"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-06T15:35:43Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-08T14:29:30Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-08T14:56:04Z
---
One module in `lanework/scripts/` recognises the frontmatter shape the app and the guide write. Every script that reads or writes frontmatter goes through it. A file outside that shape is refused (writers: exit 1, nothing written, file and line named; read-only scripts: the file named `unread`; only a lint exits unclean on one), and no script keeps a key pattern of its own.

The shape: [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced/e7ce9885-4044-481c-9864-e43577339bb5) binds, and this body restates only what the build needs. The owner ruled "refuse" on 2026-12-06 (comment on this card).

## What is wrong

- The scripts read YAML by hand: `fm_value`, `fm_last`, `fm_title`, `by_of`, `comment_facts`, `compact_fm`, `union_labels` in `lib.sh`, a reader in `heal-board.py`, and key patterns in ten more scripts (grep `^key` under `skills/*/scripts`: `lease.sh`, `post-comment.sh`, `post-ask.sh`, `lint-leases.sh`, `lint-waiting-clears.sh`, `arm-pass.sh`, `frontier.sh`, `resolve-ticket.sh`, `settle-question.sh`, `lanework-merge.py`).
- Each fix teaches one script one more spelling; its review finds the next. Valid YAML has no last spelling, so the queue does not drain: 28 of 60 open cards on 2026-12-06 were this class.
- The bar "every spelling the validator passes, read as the app reads it" is a YAML parser, written many times. The gate replaces it with a recognizer that only says no.

## Proposal

**Module**: `skills/lanework/scripts/frontmatter.py` (name settled here), standard library only, Python called by path, bash through `lib.sh` wrappers. Three parts.

- **Gate**: accepted or refused as (rule id, line), plus each top-level key's line span. No value is parsed here.
- **Values**: the app validator's reader (`lanework-validate v6`), moved unchanged from between the TRANSCRIBED markers of `work/scripts/ask-key.py` into the module; `ask-key.py` loads it. An accepted file reads as the validator reads it by construction.
- **Splice**: set or drop a top-level key by span, every other line byte for byte, strings through one quoting function; the staged file goes back through the gate before the `mv`; refused there, nothing written.

**Accepted**: UTF-8, no BOM, line 1 `---`, a closing `---`; LF or CRLF, never mixed. Top level: bare key at column 0, `:`, one or more spaces and a value, or nothing and an indented block. A value is a one-line plain or double-quoted scalar, a one-line `{...}` or `[...]`, or a block (two spaces a level, `subkey: value`, `- ` items, a map opening on its dash line). Flow and block at any length: layout is the heal's (H17).

**Refused, one rule id each**: `quoted-key`, `blank-before-colon`, `no-blank-after-colon`, `tab-indent`, `comment` (a `#` comment anywhere in the frontmatter, outside a quoted string), `continued-value` (a scalar or flow value over two lines), `single-quoted`, `block-scalar` (`|` `>`), `anchor-alias-tag`, `question-key` (`? `), `repeated-key`, `bad-escape` (in a double-quoted scalar), `not-utf8`, `blank-line` (a blank line inside the frontmatter: the app and the guide write none, and no file in the count holds one), and **`indent`** (added here, see Risks: an indent that is odd or more than one level below the line above; the counsel's accepted form says "two spaces a level" but names no rule for a short or long line, and the labels-write cards [545d1da8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4) and [7659d3f3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) are exactly those rows). Syntax only: a retired spelling in accepted syntax (a bare timestamp stamp) passes and reads as today.

**Messages**: a writer prints `<script>: <path>:<line>: <rule>: <the written form>; nothing written`, exit 1, tree byte-identical. A read-only script names the file `unread` with the same rule and line, reports the rest. A lint does not exit clean on one; `read-board.sh` and `arm-pass.sh` name it (`arm-pass.sh` prints an `unread` row) and keep their exit, since a watch pass must not fail on one odd card. Arguments and body files (the UTF-8 family): one input gate in `lib.sh`, same message shape. The writers' BOM and CR refusals stay as they are.

**Not through the gate**: `heal-board.py`, `heal/scripts/heal-descriptors.py`, `migrate/scripts/migrate-asks.py`, the two import scripts. Their input is by definition not the written form, and the heal port must still match the board's healer. The ask vectors stay the app's and run against the value reader without the gate. Not a fixer that rewrites a refused file. Not layout as a refusal.

**Order**:

1. Land [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) and [ed1f335f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) as they stand at their heads, after one review. No further round widening spellings on either: a finding "another spelling, another site" is answered with a link here.
2. Part 1: the module, the shape fixtures, the smoke section, the `lib.sh` wrappers. No script changes behavior. Tier opus.
3. Part 2: `lib.sh` readers and writers re-seated on the module (`fm_value`, `fm_last`, `fm_title`, the stamp readers, `comment_facts`, `compact_fm`, `union_labels`, `scalar_text`); `hide_commented` and `HIDDEN_KEYS_PY` deleted. Tier opus.
4. Part 3: scripts with patterns of their own, in batches by skill: lease and plan, discovery, work, watch and `read-board.sh`. Tier sonnet.
5. Part 4: the merge driver, as open call 3 is ruled. Tier opus.
6. Last: a static check that fails on a key pattern outside the module and the named exceptions. No release between part 2 and this: a half-converted set must not reach `stable`.

Approved cards in the class are not built before their part; the lead holds them (a per-shape fix is the loop this card ends).

**Cards in the class** (each confirmed against the board and the scripts as they are now):

| card | lane | outcome |
|---|---|---|
| [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711), [ed1f335f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) | Active | land first (above); ed1f335f's ten sites are replaced in part 3, its fixtures become part 3's refusal cases, expectation flipped |
| [19c5ea7e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963), [e9de9c63](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90) | Proposed, Approved | moot at part 3 (work batch: `lint-stamps.sh`) |
| [6d29b65f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d29b65f-a7f4-46d8-bbf0-d882d952dfa0), [e38bfe6a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99) | Proposed | moot at part 2 and 3 (the respelled key is refused or unread, never the owner's) |
| [3439b409](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1) | Proposed | moot at part 2: the validator's reader decodes escapes, a bad one is refused |
| [aef56b99](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925), [db6a9f7a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566), guard cases of [796fa76d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) (Done) | Approved | moot at part 2, code deleted: every shape the guard hides is refused before a write |
| [8c554ecf](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc) | Proposed | folds in at part 2: the one quoting function and the re-read before `mv` |
| [545d1da8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4), [7659d3f3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) | Approved | moot at part 2 (`union_labels` behind the gate; a duplicate key, block scalar, anchor and every indent row is refused). Not named by the counsel; the shaper's call |
| [8c1f9bd3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c1f9bd3-4523-490c-9d3e-a28fff42c965) | Approved | moot at part 2, and a reversal: it rules "read the last `labels` key, as the app does"; the gate refuses a repeated key instead. Not named by the counsel; the shaper's call |
| [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), [77e02bc4](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231), [952c9e79](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650), [3a9315c5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89) | Approved | merge driver: wait on open call 3. Under a refusal only the shape rows close as moot; what a refusal leaves stands, confirmed per card at part 4. 5f8521cb: a side that removes its last `labels` key, and a wrong-typed value in accepted syntax. 3a9315c5: the line ends of a CRLF file (accepted) and the line end added after a closing `---`; both fold into the splice |
| [686550c2](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8), [8574ddb0](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0), [8a2599ae](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8a2599ae-c2b2-4be3-a736-f624d4bb7a84), [8bec7514](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723), [d0c79d2a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0), [fc347644](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) | Approved | fold into the input gate and the file gate (parts 1 and 3) |
| [f5a75f7f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc), [3249bd63](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534), [365d72e3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3), [4f232d8b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) | Approved | stand: heal port and `heal-descriptors.py` stay outside the gate. f5a75f7f's script-write half (`lease.sh`, `file-card.sh`) is moot at part 3 |

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/frontmatter.py` | new: gate, values, splice |
| `skills/work/scripts/ask-key.py` | loads the module for the transcribed reader; the block leaves the file; ask vectors unchanged |
| `skills/lanework/scripts/lib.sh` | wrappers; part 2 re-seats the readers and writers listed above; guards go; the input gate. The key awk (`FM_KEY_FN`, `FM_KEY_AWK`) is spliced by nine scripts, so it goes with the last batch of part 3, not in part 2: part 2 lands green only with it still there |
| `skills/lanework/scripts/read-board.sh`, `lease.sh`, `sign-board.py`, `found-board.sh` | part 3: through the module; `read-board.sh` names `unread` files, exit unchanged |
| `skills/work/scripts/` (`post-comment.sh`, `post-ask.sh`, `file-card.sh`, `label-card.sh`, `move-card.sh`, `start-card.sh`, `lint-*.sh`, `commit-board.sh` as they read keys) | part 3 |
| `skills/plan/scripts/`, `skills/discovery/scripts/`, `skills/watch/scripts/` | part 3, one batch per skill |
| `skills/merge/scripts/lanework-merge.py`, `merge-board.sh` | part 4, per open call 3. `lanework-merge.py` is installed alone into a clone's git dir (see [952c9e79](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650)), so part 4 names how the module reaches an installed driver: `merge-board.sh` installs both; a driver without the module beside it refuses with one line; an install already in a clone is refreshed by the next `merge-board.sh` run |
| `skills/lanework/references/format.md`, `writes.md`, `healing.md`, `skills/merge/references/rules.md`, `skills/work/references/writing.md` | one place states the accepted shape and the refusal; the others link. |
| `tests/fixtures/shape/accepted/`, `refused/` | one fixture per accepted form and per refused rule, `blank-line` included |
| `tests/smoke.sh`, `tests/scope.sh` map | a `shape` section; static check red before the last conversion, green after |
| `docs/scripts/`, `README.md`, `CHANGELOG.md` | refusal and `unread` behavior per script; user-facing entry at release |

## Verification

- Fail-before: each writing script has at least one refused rule that it writes through today, named in the table case (the cards above hold the repros); the case is red on those rows before and green on every row after. After, every row: exit 1, the message shape, an identical tree hash. One table-driven case.
- Every accepted fixture, `tests/fixtures/app-writes/`, the founded fixtures and every template under `skills/` pass the gate, and their values equal the board validator's reading.
- Every board a smoke case leaves behind passes the gate: no script writes what the scripts refuse.
- Each read-only script names the file `unread` and still reports the rest; a lint exits unclean on it, `read-board.sh` and `arm-pass.sh` keep their exit.
- The static check is red before the last conversion and green after.
- Verified = `tests/scope.sh main` sections for each part; the full run before release.

## Done when

- No script under `skills/` matches a frontmatter key outside `frontmatter.py` and the named exceptions (`heal-board.py`, `heal-descriptors.py`, `migrate-asks.py`, the two import scripts); the static check says so.
- Each absorbed card above is closed as moot, folded in, or left standing with its reason in the table.
- A file in an unaccepted shape is refused by every writing script (exit 1, tree byte-identical), and named `unread` by every read-only one (a lint also exits unclean; `read-board.sh` and `arm-pass.sh` keep their exit).
- Review (adversarial: persisted writes, the lease, every skill) finds only: an accepted file read differently from the validator, a refused file written to, a shape the app or a shipped script writes being refused, or a key pattern left outside the module. A valid YAML shape that is refused is the design, not a finding.

## Risks

- **Count, measured in Shaping** on copies of this repo's three boards (3238 `index.md` files: Skills Pipeline 2939, Board Runner Discovery 128, Card Lease Discovery 171, `.trash/` and the app's uncommitted writes included) and on every distinct `index.md` blob in the repo's git history (3797), with a recognizer written for the count, outside the repo, from the counsel's rules plus `indent`. Refused: **0 of 3238 working files; 1 of 3797 historical blobs** (agent-written: a `labels` flow list left beside block entries, mended in the next commit). Per rule: `continued-value` 1, every other rule 0, `indent` 0. No app write and no shipped-script write is refused. The back-to-Shaping thresholds are not met. The build re-runs the count with the real module on its fixtures. Owed to the build: other Lanework boards on this machine (outside this repo) were not scanned.
- The same recognizer on `tests/fixtures/` and `skills/`: every template and `app-writes` fixture passes; the refusals are the heal H20 cases (repeated key, comment, truncated), the migrate `already_migrated_*` cases (quoted key) and the import vault (blank lines), all inputs of the exempt scripts. So the "pass the gate" check names its fixture sets; it is not "every file under `tests/fixtures`".
- The merge driver is installed alone into a clone's git dir; a clone with an old install has no module beside it until `merge-board.sh` runs again (part 4 refuses with one line meanwhile).
- A refused file stays refused until someone edits the named line (open call 1). Zero such files on these boards today; the cost is a hand edit if one appears.
- A scan script answering "next order" must not stop on one refused sibling (open call 2).
- Part 2 changes every script's reader at once: the one full run owed on `main` before release; no release between part 2 and the static check.
- The transcription is `lanework-validate v6`, equal to this board's validator today. A newer validator reads some fixture differently: back to Shaping.

## Open calls

1. Who mends a refused file, and what the message tells the person. Recommended: nobody mends; the message carries the written form.
2. How far one refused file reaches when a script only scans siblings. Recommended: a write refuses on the file it writes and the files it decides from; a scanned sibling is skipped and named, except where the answer is written as a name (`next_cite`).
3. The merge driver. Recommended: a side outside the written form is refused, the conflict stays and is named; the shape rows of the merge-reader cards close as moot.
   - Ruled on 2026-12-08 for the old common version (comment 1d2341cd): a base outside the written form does not stop the merge. It is read as no base: ours wins clashes, the other side's text is kept, and a removed label may come back. Ours or theirs outside the written form is still refused.

The three asks are posted by the session; Proposed waits on them.

## Recommendation

Build, in the order above, once the three calls are ruled. The count found no file the app or a shipped script wrote that the gate refuses.
