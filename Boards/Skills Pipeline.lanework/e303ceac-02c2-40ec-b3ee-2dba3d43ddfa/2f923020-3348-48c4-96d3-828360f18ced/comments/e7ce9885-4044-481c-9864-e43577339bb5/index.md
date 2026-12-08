---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:42:07Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:42:07Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a strict shape gate in front of the app validator's own reader, one module in `lanework/scripts/`; repair tools stay outside it; the two builds in flight land first; three calls go to the owner before Proposed**

- **Approach**: one Python module, used by path from Python and through `lib.sh` wrappers from bash. Three parts in it.
  - **Gate**: a recognizer, not a parser. It says accepted or refused (rule id, line), and gives each top-level key's line span.
  - **Values**: the app validator's reader, already transcribed unchanged in `work/scripts/ask-key.py` (between its TRANSCRIBED markers). It moves into the module and `ask-key.py` loads it. An accepted file then reads as the validator reads it by construction. No new value parser is written.
  - **Splice**: set or drop a top-level key by its span, every other line byte for byte, strings through one quoting function. The staged result goes back through the gate before the `mv`; refused there, nothing is written.
  - Why this beats a new reader: a tenth hand parser restarts the same queue. The gate is small because it only has to say no.
- **The refusal rule**. Accepted, all of it:
  - UTF-8, no byte-order mark, line 1 `---`, a closing `---`. LF or CRLF throughout, never mixed (line ends are not shape; the writers' CR refusal stays as today).
  - A top-level line is a bare key at column 0, `:` straight after it, then one or more spaces and a value, or nothing and an indented block. No key twice.
  - A value is a one-line scalar (plain or double-quoted), a one-line `{…}` or `[…]`, or a block: two spaces a level, `subkey: value` lines, `- ` items, a map opening on its dash line. Flow and block are both accepted at any length; layout is the heal's business (H17).
  - Refused, one rule id each: a quoted key, a blank before the colon, no blank after it, a tab in indentation, a `#` comment anywhere in the frontmatter, a scalar or flow value continued on a second line, a single-quoted scalar, `|` or `>`, an anchor, alias or tag, a `? ` key, a repeated key, a bad escape in a double-quoted scalar, a byte that is not UTF-8.
  - The gate judges syntax only. A retired spelling in accepted syntax (a bare timestamp stamp) passes it and reads as it does today: retirement is the validator's and the heal's business.
  - **Writing scripts**: exit 1, tree byte-identical, one line `<script>: <path>:<line>: <rule>: <the written form>; nothing written`.
  - **Read-only scripts**: the file is named `unread` with the same rule and line in the script's own output, never silently absent. A lint that met one does not exit clean. `arm-pass.sh` prints an `unread` row for the card.
  - **Arguments and body files** (the UTF-8 family): one input gate in `lib.sh`, the same message shape, called by every script that takes a name, model, session, title, label or body file.
- **Not**:
  - Not `heal-board.py`'s reader as the shared one: it is a lenient hand port tied to the heal version.
  - Not through the gate: `heal-board.py`, `heal/scripts/heal-descriptors.py`, `migrate/scripts/migrate-asks.py`, the two import scripts. Their input is by definition not the written form, and the heal port must still match the board's healer. The standing app-first ruling on the port is untouched: this card reverses "no refusal" for script reads and writes only. Done-when 1 names these as the exceptions.
  - Not a fixer that rewrites a refused file into the written form: that is the lenient reader again.
  - Not layout as a refusal: a hand-expanded block reads.
  - The ask vectors stay the app's: they run against the value reader without the gate and pin the transcription.
- **The two builds in flight**: land both, as they stand at their current heads after one review. Not wasteful.
  - [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) is in `heal-descriptors.py`, which stays outside the gate, and in the merge driver, which waits on an owner call. Its fix is kept either way.
  - [ed1f335f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) closes a silent lease takeover today. This card is days from a build. Its ten sites are replaced in part 3 whatever they hold, and its smoke fixtures become that part's refusal cases with the expectation flipped.
  - Bound: no further round widening spellings on either. A review finding of the kind "another spelling, another site" is answered with a link here, not a fix.
- **Cards in the class** (the shaper confirms each, as the body says):
  - Moot when their script goes through the module: [19c5ea7e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/19c5ea7e-251c-4e72-b2d3-f5f824716963), [e9de9c63](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90), [6d29b65f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6d29b65f-a7f4-46d8-bbf0-d882d952dfa0), [e38bfe6a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99): the respelled key is refused or unread, never read as the owner's.
  - Moot: [3439b409](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1). Escapes are decoded by the validator's reader; a bad one is refused.
  - Moot, with code deleted: [aef56b99](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925) and [db6a9f7a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566). Every shape the compaction guard hides is refused before a write, so `hide_commented` and `HIDDEN_KEYS_PY` go, with the guard cases of [796fa76d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1).
  - Folds in: [8c554ecf](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc). It is a writer fault; the one quoting function and the re-read before the `mv` are its fix.
  - Stands outside: [f5a75f7f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) and the other heal-port cards. They follow the app's healer, not this card.
  - The merge cards wait on open call 3. The seven UTF-8 cards fold into the input gate and the file gate.
- **Split and order**:
  1. In Shaping, before the body is final: a count on copies of this machine's boards and of this board's history, with a throwaway script outside the repo. How many files each refused rule would hit, and who wrote them. The numbers go in the body's Risks. Never on the live Skills Pipeline board.
  2. Part 1: the module, the shape file with a fixture per accepted form and per refused rule, the smoke section, the `lib.sh` wrappers. No script changes behavior yet.
  3. Part 2: `lib.sh` readers and writers re-seated on the module (`fm_value`, `fm_last`, `fm_title`, the stamp readers, `comment_facts`, `compact_fm`, `union_labels`); the guards deleted.
  4. Part 3: the scripts with patterns of their own, in batches by skill: lease and plan, discovery, work, watch and `read-board.sh`.
  5. Part 4: the merge driver, as open call 3 is ruled.
  6. Last: the static check that fails on a key pattern outside the module and the named exceptions. No release between part 2 and this one: a half-converted set must not reach `stable`.
- **Tier**: opus for parts 1, 2 and 4. sonnet for part 3.
- **Review**: adversarial (persisted writes, the lease, every skill). Bounded: a valid YAML shape that is refused is the design, not a finding. Findings are only an accepted file read differently from the validator, a refused file written to, a shape the app or a shipped script writes being refused, or a key pattern left outside the module.
- **Verify**:
  - Every accepted fixture, the app-written fixtures, the founded fixtures and every template under `skills/` pass the gate, and their values equal the board validator's reading.
  - Every board a smoke case leaves behind passes the gate: no script writes what the scripts refuse.
  - One table-driven case: each writing script against a card per refused rule gives exit 1, the message shape, and an identical tree hash.
  - Each read-only script names the file `unread` and still reports the rest.
  - The static check above is red before the last conversion and green after.
- **Open calls**:
  1. **Who mends a refused file.** The founding record's limitation reads "until the app rewrites it". The guide and `.schema/HEAL.md` say otherwise: the app keeps bytes it does not edit, and H17 leaves a repeated key, a comment inside a value, a block scalar and all quoting and spacing alone. So a refused file stays refused until someone edits the named line. Options: accept that, with the message carrying the written form (recommended); or drop the rules nothing can mend and keep reading those shapes.
  2. **How far one refused file reaches.** A filing script reads every card in a lane for the next `order`. Options: a write refuses only on the file it writes and the files it decides from (the board file, the lane it names), and a sibling it only scans is skipped and named, except where the scan's answer is written as a name, as `next_cite` does (recommended); or any refused file a script reads stops the write, so one card can block a lane.
  3. **The merge driver.** Options: a side outside the written form is refused, the conflict stays and is named, which narrows the skill's "no human" line, and the merge-reader cards close as moot (recommended); or the driver keeps its own reader and those cards stand.
- **Back if**:
  - the count finds a refused file that only the app or a shipped script wrote, or agent-written refusals above one file in a hundred on any board
  - the board's validator is newer than the transcription and reads a fixture differently
  - a script cannot decide without reading a file outside the written form
  - the app's source shows it does rewrite a refused shape on open: open call 1 is then restated
