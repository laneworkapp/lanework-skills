# Hardcoded names in skill scripts that neither the guide nor `.schema/` defines

Read at commit `8197922a`, from a detached worktree. Paths are under `skills/`. Line numbers hold for that commit only. Population: 36 scripts, every one read.

**Result**, on a board that renamed (or respelled) the thing:

- **REFUSES**: stops, or says so in its output
- **SILENT**: skips the work, says nothing
- **WRONG**: acts on the board or reports as if the case were another

**How**: `R<n>` = run on a throwaway board (case numbers in the run log). `read` = read from the code.

## A. Lane titles

| # | file:line | literal | names | source | result on a renamed board | how |
|---|---|---|---|---|---|---|
| 1 | `lanework/scripts/lib.sh:146`; read at `work/scripts/start-card.sh:58` | `Active`, `Working` | the working lane a start moves into | `lib.sh` constant `WORKING_LANES` | REFUSES: "no working lane" | R03 |
| 2 | `work/scripts/move-card.sh:105` | `Active`, `Working` | the lanes where an unstaked card gets a note | `lib.sh` constant | SILENT: no note | R07 control, R08 |
| 3 | `work/scripts/lint-leases.sh:190` (matched at `:80`) | `Active`, `Working` | lanes checked for "worked without a lease" | `lib.sh` constant | SILENT: `no lease: 0`, exit 0 | R09 control, R10 |
| 4 | `watch/scripts/arm-pass.sh:170` | `Active`, `Working` | lanes that print `unstaked` | `lib.sh` constant | SILENT: no line | R09 control, R10 |
| 5 | `work/scripts/start-card.sh:57` | `Frontier` | marks a plan board, whose tickets need `claim-ticket.sh` | inline | WRONG: the ticket is started and moved to `Working`, exit 0 | R04 control, R05 |
| 6 | `work/scripts/start-card.sh:65` | `Approved` | the only lane a card may start from | inline | WRONG: a card starts from any lane (the header says so) | R01 control, R02 |
| 7 | `watch/scripts/arm-pass.sh:64-66` | every `agent` row title (`Shaping`, `Approved`, `Active`, `Brief`, `Alternatives`, `Mockups`, `Drafting`, `Map`, `Working`) | lanes whose unleased cards are armed | `lanework/references/board-kinds.md`, read at run time; all board kinds together | SILENT: nothing armed. Titles passed as arguments replace the table | R14 control, R15 |
| 8 | `watch/scripts/arm-pass.sh:69-70` | every `none` row title (`Done`, `Rejected`, `Deferred`, `Dead ends`, `Filed`, `Facts`, `Settled`, `Decisions`, `Parked`, `Blocked`, `Resolved`, `Out of scope`) | lanes where no `unmarked` line prints | `board-kinds.md`, read at run time | WRONG: `unmarked` prints for a card there | R17 |
| 9 | `watch/scripts/arm-pass.sh:108` | `[Dd]one` | the lane that is never swept | inline | WRONG: finished cards print `comment` and `unmarked` again. `DONE` counts as renamed | R11 control, R12, R13 |
| 10 | `watch/scripts/arm-pass.sh:112,163` | `Approved` | the lane where only the first card is armed | inline | SILENT when renamed (row 7: nothing armed). WRONG when the new title is passed as an agent lane: every card is armed | R15, R16 |
| 11 | `plan/scripts/claim-ticket.sh:38` | `Frontier` | the lane a claim takes from | inline | REFUSES: "no Frontier lane" | read |
| 12 | `plan/scripts/claim-ticket.sh:39` | `Working` | the claim's destination | inline | REFUSES: "no Working lane" | R06 |
| 13 | `plan/scripts/file-ticket.sh:50,51` (destination `:72,106`) | `Frontier`, `Blocked` | where a new ticket lands | inline | REFUSES: "no Frontier lane", "no Blocked lane" | R22 |
| 14 | `plan/scripts/file-ticket.sh:65` | `Resolved` | a dependency that is closed | inline | WRONG: every dependency reads as open, the ticket lands in `Blocked` | R18 control, R19 |
| 15 | `plan/scripts/file-ticket.sh:64` | `Out of scope` | a dependency that is refused | inline | WRONG: the dependency is accepted, the ticket lands in `Blocked` | R20 control, R21 |
| 16 | `plan/scripts/frontier.sh:37,56,61` | `Frontier`, `Blocked`, `Working` | the three listed sections and their drift checks | inline | SILENT: the section prints empty, exit 0 | R23 |
| 17 | `plan/scripts/frontier.sh:54` | `Resolved` | a closed dependency | inline | WRONG: listed as "waits on T1 (Closed)", no drift warning | R19 |
| 18 | `plan/scripts/frontier.sh:53` | `Out of scope` | the dropped-dependency warning | inline | SILENT: no warning | R21 |
| 19 | `plan/scripts/resolve-ticket.sh:45` (checked `:51`, `:70`) | `Resolved`, `Working` | destination and source of a resolution | inline | REFUSES: "no lane titled Resolved", "not Working" | R27 |
| 20 | `plan/scripts/resolve-ticket.sh:46` | `Out of scope`; source list `Frontier Blocked Working` | destination and sources of a drop | inline | REFUSES: "no lane titled Out of scope", or the source lane named. The list is matched as substrings of one space-joined string: a lane titled `Blocked Working` passes | R27, R28 |
| 21 | `plan/scripts/resolve-ticket.sh:79,123` | `Blocked` | the tickets a resolution unblocks | inline | SILENT: nothing unblocked, exit 0 | R24 control, R25 |
| 22 | `plan/scripts/resolve-ticket.sh:123` | `Frontier` | where an unblocked ticket goes | inline | SILENT: nothing unblocked, exit 0 | R24 control, R26 |
| 23 | `plan/scripts/resolve-ticket.sh:83,127` | `Resolved` | "every dependency is closed" | inline | REFUSES: never reached, `:51` stops first | R27 |
| 24 | `discovery/scripts/file-question.sh:49` | `Asked` | where a question is filed | inline | REFUSES: "no Asked lane" | R29 |
| 25 | `discovery/scripts/file-record.sh:23,47` | `Asked` | default `--from` lane | inline | REFUSES: "no Asked lane" | R30 |
| 26 | `discovery/scripts/file-record.sh:45,80` | `Decisions` | where a record lands | inline | REFUSES: "no Decisions lane" | R30 |
| 27 | `discovery/scripts/settle-question.sh:43` | `Settled`, `Parked` | a ruling's destination | inline | REFUSES: "no lane titled ..." | R31 |
| 28 | `heal/scripts/heal-descriptors.py:385-396,468` | the lane titles of the pipeline, design-loop, datapoint and discovery sets | which lane set a board is, and which lanes get a descriptor | four lane tables (`lanework/templates/*-lanes.md`, `discovery/templates/lanes.md`), read at run time | REFUSES (says so): a renamed lane is listed "left as written"; under 75% present, "no known lane set" | R36, R37 |
| 29 | `heal/scripts/heal-descriptors.py:80-171` (used `:473-475`) | lane titles as keys; earlier template bodies as values | released lane bodies that `replace-body` may overwrite | inline copy of template text (`OLD_BODIES`) | REFUSES (says so, as row 28): a renamed lane keeps its old body and gets no actor sentence | R36; body match read |
| 30 | `heal/scripts/heal-descriptors.py:240-249` | the names in the template's `Agent lanes` bullet | the lanes the inserted bullet names | `lanework/templates/pipeline-index.md`, read at run time | WRONG: renamed agent lanes drop out; with `Shaping` and `Approved` renamed the bullet says only `Active` | R36 |

## B. Label kinds and values of a skill's own

| # | file:line | literal | names | source | result on a board that defines it otherwise | how |
|---|---|---|---|---|---|---|
| 31 | `plan/scripts/file-ticket.sh:42-45` | `Grilling`, `Research`, `Prototype`, `Task`, with ranks and glyphs | `ticket` kind values | inline copy of `plan/templates/board.md` | WRONG: stamped as written; `Grilling` lands on a board that lists `Interview` | R32 |
| 32 | `plan/scripts/file-ticket.sh:89-94` | `{type: ticket, text: Ticket}` | the kind itself | `plan/templates/ticket-card.md`, read at run time | WRONG: stamped whatever the board defines | R32 |
| 33 | `discovery/scripts/file-record.sh:40` | `ADR` = 1, `PDR` = 2 | `record` kind values and ranks | inline | WRONG: `ADR` stamped on a board listing `Architecture`, `Product` | R33 |
| 34 | `discovery/scripts/file-record.sh:61-65` | kinds `record` and `status`, value `accepted` rank 1 | the record's labels | `discovery/templates/record.md`, read at run time | WRONG: `accepted` stamped on a board listing `live` | R33 |
| 35 | `discovery/scripts/file-question.sh:97,117` | `Round <n>`, `{type: round, text: Round}` | the question's round | `discovery/templates/question-card.md`, read at run time | WRONG: stamped on a board that defines no `round` kind | R34 |
| 36 | `discovery/scripts/found-discovery-board.sh:23` | `round` | the kind every discovery board is founded with | inline; resolved in `lanework/templates/label-kinds.md` | REFUSES: founding only; a catalog without it fails "unknown label kind" | read |

## C. Citation and title prefixes

| # | file:line | literal | names | source | result on a board that cites otherwise | how |
|---|---|---|---|---|---|---|
| 37 | `lanework/scripts/lib.sh:288` | title `<prefix><n>: ` | a legacy citation counted for the next number | inline regex; prefix from the caller | SILENT: not counted, numbering can restart at 1 | read |
| 38 | `discovery/scripts/file-question.sh:58,99,121` | `Q` | question citation and legacy title | inline | SILENT: other prefixes not counted; files `Q<n>` anyway | read |
| 39 | `plan/scripts/file-ticket.sh:79,91,98` | `T` | ticket citation and legacy title | inline | SILENT: as row 38 | read |
| 40 | `discovery/scripts/file-record.sh:40,63,69` | `ADR`, `PDR` | record citation and legacy title | inline (`--record`) | SILENT: as row 38 | read |
| 41 | `plan/scripts/deps.sh:58-59` | `T`, title `T<n>: ` | a ticket's number, for dependency order | inline | SILENT: sorts with the unnumbered | read |
| 42 | `plan/scripts/resolve-ticket.sh:136` | title `T<n>: ` | the short name in an `unblocked` line | inline | SILENT: the whole title prints | read |

## D. Instruction-sheet anchors and copies of template text

| # | file:line | literal | names | source | result on a renamed or reworded sheet | how |
|---|---|---|---|---|---|---|
| 43 | `heal/scripts/heal-descriptors.py:69` (used `:523`) | `- **Agent lanes**` | the bullet that is already there | inline; the line itself from `pipeline-index.md` | WRONG: a second bullet is inserted beside the renamed one | R35 |
| 44 | `heal/scripts/heal-descriptors.py:70` (used `:528`) | `- **Two human gates**` | where the new bullet goes | inline | SILENT: it goes after the first bullet list instead | R38 |
| 45 | `heal/scripts/heal-descriptors.py:509,511` | `- **Flow**` | the bullet `replace-flow` rewrites | inline; new line from `pipeline-index.md` | SILENT: untouched | R39 |
| 46 | `heal/scripts/heal-descriptors.py:179` (used `:505`) | `A chore the owner files in Tasks has passed both.` | a released sentence to drop | inline copy of template text | SILENT: a reworded sentence stays | read |
| 47 | `heal/scripts/heal-descriptors.py:180-182` (used `:513`) | the released `Flow` bullet | a bullet replaced whole | inline copy of template text | SILENT: any other wording is left | read |
| 48 | `heal/scripts/heal-descriptors.py:183,516-517` | `and Tasks as the owner's side entrance ...` -> `and Tasks as a side entrance` | a released clause and its replacement | inline copies of template text | SILENT: untouched | R39 (under another bullet name) |

## E. Comment and body markers a script matches

| # | file:line | literal | names | source | result when a comment or body spells it otherwise | how |
|---|---|---|---|---|---|---|
| 49 | `lanework/scripts/lib.sh:153`; `work/scripts/start-card.sh:54` | `^(\*\*)?START` | a START record | `lib.sh` constant `START_ERE` | REFUSES: "--comment is no START record" | read |
| 50 | `work/scripts/lint-leases.sh:87` | `START_ERE` | STARTs counted for collisions | `lib.sh` constant | SILENT: not counted | read |
| 51 | `lanework/scripts/lib.sh:154`; `start-card.sh:54`, `lint-leases.sh:87` | `start (shaping)`, `start: shaping` | a handoff, not a builder | `lib.sh` constant `SHAPE_ERE` | WRONG: another wording counts as a builder's START | read |
| 52 | `lanework/scripts/lib.sh:369`; written `lease.sh:224`, matched `lint-leases.sh:88` | `**Lease lost**:` | the loss record | `lib.sh` constant `LEASE_LOST_PREFIX` | SILENT: not counted | read |
| 53 | `lanework/scripts/lease.sh:322` | `**Lease lost**`, `^(\*\*)?START` | the `prior:` line shown on takeover | inline second copy of rows 49 and 52 | SILENT: no `prior:` line | read |
| 54 | `lanework/scripts/lease.sh:256` (written `:325`) | `**Takeover notice**:` ... `from session <id> at ` | a notice the holder's timer answers | inline | SILENT: the lease is not renewed early | read |
| 55 | `work/scripts/ask-key.py:894` (read `:1002`) | `Recap`, `Explain this in plain terms first` | the standing option | inline | REFUSES (warns): "options do not end with the standing ..." | read |
| 56 | `work/scripts/lint-ask.sh:110,172,180,231`; written `post-ask.sh:108-109`, `discovery/scripts/file-question.sh:78` | `- Recap: Explain this in plain terms first` | the same option in the old question form | inline copies of row 55 | REFUSES (warns): old form must end with that line | read |
| 57 | `discovery/scripts/settle-question.sh:54` | `Recap:` | a click that is no ruling | inline | WRONG: a click under another label is taken as the owner's answer | read |
| 58 | `watch/scripts/arm-pass.sh:96` | `**Given**:` | a ruling record that closes an ask | inline | WRONG: the answered card still prints `unmarked` | read |
| 59 | `work/scripts/lint-waiting-clears.sh:57` | `**Given**:` | the same | inline second copy | REFUSES (says so): `NO-QUOTE` | read |
| 60 | `discovery/scripts/settle-question.sh:41` | `**Given**` | the same, checked on `--record` | inline; looser: anywhere in the file, no colon | REFUSES: exit 2 | read |
| 61 | `work/scripts/lint-ask.sh:57,154,227`; `migrate/scripts/migrate-asks.py:230`; written `post-ask.sh:104`, `file-question.sh:78` | `Options:` | the options block of the old question form | inline | SILENT: not seen as a block; `migrate-asks.py` leaves the line in the body | read |
| 62 | `watch/scripts/arm-pass.sh:97`; `work/scripts/lint-waiting-clears.sh:54`; `discovery/scripts/settle-question.sh:88`; `work/scripts/lint-ask.sh:55` | first body line starting `@` | an old-form question, below the ask-key guide | inline | SILENT: not seen as a question | read |
| 63 | `plan/scripts/frontier.sh:58` | `## Depends on` | an old dependency list in a ticket body | inline | SILENT: the hint is left off the warning | read |
| 64 | `lanework/scripts/lib.sh:862` (also `merge/scripts/lanework-merge.py:759-760` writes it) | `session: "merge"` | a merge comment, which is no session's work | inline | WRONG: signed otherwise, it counts as work (`unstaked`, "worked without a lease") | read |
| 65 | `merge/scripts/lanework-merge.py:34` (matched `:764`) | `**Merged two edits to this card.**` | the pass's own comment, appended to | inline | SILENT: a second merge comment is posted | read |
| 66 | `merge/scripts/lanework-merge.py:632` (written `:619,634`) | `## Merged from the earlier edit` | a section already holding an earlier title | inline | Reworded: a new section is appended. Present from an older merge: the losing title is dropped, no loss line (already filed) | read |

## F. Reserved name

| # | file:line | literal | names | source | result | how |
|---|---|---|---|---|---|---|
| 67 | `lanework/scripts/lib.sh:349` | `tracker` | a name no writer may sign | `lib.sh` constant `RESERVED_NAMES` | REFUSES: "tracker is a reserved name". No board renames it | R40 |
| 68 | `lanework/scripts/heal-board.py:98` (used `:1992`) | `tracker` | the same | inline copy | REFUSES | read |
| 69 | `heal/scripts/heal-descriptors.py:71` (used `:612`) | `tracker` | the same | inline copy | REFUSES | read |

The card rules `tracker` in because the guide names the other four. `.schema/HEAL.md` line 41 names all five: a correction to the card's premise, not applied here.

## G. How title matching differs (R41, R42, R43)

One `Active` lane written several ways. `1` = the reader still sees a worked card there.

| title line | `lane_by_title` (`move-card.sh`) | `lint-leases.sh` | `arm-pass.sh` | `heal-descriptors.py` in the set |
|---|---|---|---|---|
| `Active`, `"Active"` | found | 1 | 1 | yes |
| `"Active" # build`, `Active # build` | found | 0 | 1 | yes |
| `"Active "` | not found | 0 | 1 | no |
| `"Active"` | found | 0 | 1 | no |
| `active` | not found | 0 | 0 | yes |
| `"Active"`, no `kind: lane` | not found | 0 | 1 | yes |

- `lane_by_title` (`lib.sh:131-140`): exact, needs `kind: lane` (`:136`), one-line value decoded by `scalar_text`.
- `lint-leases.sh:80,103-104`: strips surrounding quotes only; needs `kind: lane`.
- `arm-pass.sh:73`: `fm_title` (joins folded lines, trims); `Done` or `done`; no `kind` needed.
- `heal-descriptors.py:312-327,388,468`: own reader, ignores case, no `kind` needed.
- `move-card.sh:56` also needs `kind: lane` on the card's source lane (read).
- R42: an `Approved` lane with no `kind` key drops the start gate. R43: so does `approved`. The guide says a lane's `kind` is optional on reading.

## Left out, and why

- **Stated by the guide or `.schema/`**: frontmatter keys (the skills' `claimed` among them, under the "keys" rule), file and folder names, stamps, version lines, the `priority` kind and its suggested definition, the built-in `text` kind, the names `anyone`, `board`, `healer`, `shortcuts`, the guide's "human answers to" line, the relation words `depends-on` and `supersedes` (guide § Relations shows them; `rel` is free text), the lines `Why now:`, `If no answer:`, `Context:` (the guide's ask shape; `migrate-asks.py:39`, `lint-ask.sh:143`).
- **A script's own input**: `## Options`, `## Recommended` in a `--body` file; the lane and label tables passed to `found-board.sh`; the ` Plan` and ` Discovery` title suffixes of the founding argument.
- **Another tool's format**: everything matched by the two importers.
- **Written, never matched**: `**Claimed** by`, `**Charted.**`, `**On the frontier now.**`, `## Ruling`, `## Resolution`, `**Lease ignored**`, `**Lease released by force**`.
- **The scripts' own files**: lock, temp and state names, `merge.lanework` git config, `.plugin.lanework-signature`, skill file paths in `watch-boards.sh`.
- **The app's healer**: `heal-board.py` carries no lane title; its record text and rules are those of `.schema/HEAL.md`. Only row 68 is listed.
- **Scripts with no row of their own**: `import/*` (2), `found-board.sh`, `found-plan-board.sh`, `read-board.sh`, `sign-board.py`, `merge-board.sh`, `watch-boards.sh`, `file-card.sh`, `label-card.sh`, `post-comment.sh`, `commit-board.sh`, `lint-stamps.sh`.

## Commands

From the worktree root, at `8197922a`. G1 to G5 are searches; G6 prints the lines that were found by reading.

```sh
# G1 lane lookups
grep -nE 'lane_by_title|lane_of |WORKING_LANES|is_working_lane|working_lane|cards_in' skills/*/scripts/*.sh | grep -vE ':[0-9]+:[[:space:]]*#'
# G2 lane titles
grep -nE "\b(Ideas|Issues|Tasks|Shaping|Proposed|Approved|Active|Done|Frontier|Blocked|Working|Resolved|Out of scope|Asked|Settled|Parked|Decisions|Brief|Facts|Map)\b|\[Dd\]one" skills/*/scripts/*.{sh,py} | grep -vE ':[0-9]+:[[:space:]]*#'
# G3 markers
grep -nE 'START_ERE|SHAPE_ERE|LEASE_LOST_PREFIX|Lease lost|Takeover notice|from session|Recap|Given|Options:|Merged two edits|HEADER|Merged from the earlier|session: "merge"|== "merge"|Depends on|\^@' skills/*/scripts/*.{sh,py} | grep -vE ':[0-9]+:[[:space:]]*#'
# G4 citation prefixes
grep -nE "\^Q|\^T|CITE=|ADR\)|PDR\)|re_t=|stamp_cite" skills/*/scripts/*.{sh,py} | grep -vE ':[0-9]+:[[:space:]]*#'
# G5 labels, templates, anchors, reserved names
grep -nE 'LABEL=|RANK=|LABELS=round|TEMPLATES|KINDS=|board-kinds|RESERVED_NAMES|tracker|PERMISSION_MARK|ANCHOR_MARK|OLD_BODIES|OLD_SHEET|\*\*Flow\*\*|and Tasks|_MARK' skills/*/scripts/*.{sh,py} | grep -vE ':[0-9]+:[[:space:]]*#'
# G6 found by reading
grep -nE 'match_set|def compose_permission|kind == "lane"|key == "title"|startre|index\(first, lost\)|render "\$STAGE/fm.md"|first ~ /\^@/|a handle starting line 1|kind\)" = lane|title_of\(\) \{|def title|case " \$FROM "|sets\[kind\]|== RECAP|recap|space:\]\]\*@' skills/*/scripts/*.{sh,py}
```
