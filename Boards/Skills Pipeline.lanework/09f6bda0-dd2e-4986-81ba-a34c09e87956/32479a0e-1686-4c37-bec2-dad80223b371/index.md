---
schema: 1
title: "List the hardcoded names in heal and other scripts that no schema documents"
order: 24576
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}, {text: "heal", kind: {type: "skill", text: "Skill"}}]
created: {at: 2026-12-06T01:27:37Z}
modified: {at: 2026-12-06T01:43:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
kind: card
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:13:50Z
---
An inventory of every name the scripts hardcode that neither the board guide nor `.schema/` defines, such as the lane title "Done", with what each script does on a board that renamed it. No script changes.

## What is wrong

The guide says lane titles carry the workflow and fixes none of them. Many scripts match exact titles, label values and text markers of the skills' own. No page lists which ones, so a rename can be refused with a message, ignored, or acted on wrongly.

## Proposal

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/80f5d1d3-3e9f-4024-ade6-b6714c45f640) binds, as changed by [its check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/ac3f73bc-4aff-42b9-9bb0-36ffa786368b), inside [the scoping comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/a4d9bd73-95ea-41c3-9870-b15395bf55ac).

- **In**: a literal in `skills/**/scripts` that the guide and `.schema/` do not define: lane titles, label kinds and values of a skill's own, citation prefixes, instruction-sheet anchors, comment and body markers a script matches, copies of template text. `tracker` in the reserved names is in: the guide names the other four.
- **Out**: what the guide or `.schema/` states (keys, file and folder names, stamps, version lines, the `priority` kind, the other reserved names). Also headings of a script's own input file, and markers of an imported tool's format. Also the app's board healer, `tests/` and `docs/`.
- **One row per literal**: file and line, what it names, where the value comes from (inline, a `lib.sh` constant, a template or `board-kinds.md` read at run time), and the result on a renamed board: refuses with a message, skips silently, or acts wrongly. Each result says whether it was read from the code or run on a scratch board.
- **Commit**: the table names the commit it read and reads files as committed there.
- **Follow-ups**: one Ideas card for the direction (titles stay the contract, kept in one place and documented, or boards declare lane roles). It carries the table, and most rows that skip or act wrongly ride in it, since they stop being faults if titles stay the contract.
- **Issues cards**: only for a fault that stands under either direction: title matching that differs between scripts, label values stamped whatever the board defines, the second `Agent lanes` bullet. One card per script or shared cause, never per row.

## First look

Confirmed by grep at commit `88fea03f`. Results were read from the code unless marked run. The table may add rows and correct these.

**Acts wrongly**

- `start-card.sh`, `Approved`: renamed, the "starts from Approved" check is dropped and a card starts from any lane. The script's header already says so: "a board that renames its queue loses this gate".
- `start-card.sh`, `Frontier`: it marks a plan board. Renamed, a ticket starts without `claim-ticket.sh` and its checks.
- `arm-pass.sh`, `[Dd]one`: renamed, finished cards are swept again.
- `file-ticket.sh` and `frontier.sh`, `Resolved`: renamed, every dependency reads as open. `Out of scope`: renamed, a dependency on a dropped ticket is no longer flagged.
- `file-ticket.sh`, `file-record.sh`, `file-question.sh`: the `ticket`, `record`, `status` and `round` label values are stamped as written in the script or its template, whatever the board defines.
- `heal-descriptors.py`, `- **Agent lanes**`: a renamed bullet gets a second one inserted.

**Skips silently**

- `lib.sh` `WORKING_LANES` (`Active`, `Working`), as read by `move-card.sh`, `lint-leases.sh` and `arm-pass.sh`: no unstaked note or finding.
- `arm-pass.sh`, `Approved` and the agent lanes of `board-kinds.md`: a renamed lane is never armed.
- `resolve-ticket.sh`, `Blocked` and `Frontier`: nothing is unblocked.
- `frontier.sh`, `Frontier`, `Blocked`, `Working`: the section prints empty.

**Refuses or says so**

- `claim-ticket.sh`, `file-ticket.sh`, `resolve-ticket.sh`: their destination lanes.
- `file-question.sh`, `file-record.sh`, `settle-question.sh`: `Asked`, `Decisions`, `Settled`, `Parked`.
- `start-card.sh`: no working lane.
- `heal-descriptors.py`, lane sets and `OLD_BODIES` keyed by title (run): with two of eight pipeline lanes renamed, the set still matches and both are listed as left as written. With three, it reports no known set.

**Result still to place**

- Record markers: `START_ERE`, `SHAPE_ERE`, `LEASE_LOST_PREFIX`, the takeover notice in `lease.sh`, the `Recap:` click, the `**Given**:` line, the merge comment's header and `session: "merge"`.
- Citation and title prefixes `Q`, `T`, `ADR`, `PDR`.
- `heal-descriptors.py`: the `**Two human gates**` and `**Flow**` anchors, the released sentences in `OLD_SHEET`, and the hand-kept template bodies in `OLD_BODIES`.
- `migrate-asks.py` and `post-ask.sh`: `Options:` and the other lines of the old question form.
- Title matching differs: `lane_by_title` is exact, `heal-descriptors.py` ignores case, `arm-pass.sh` allows only `Done` or `done`.

## Files

None changed. Read: every script under `skills/*/scripts/`, and the templates and `lanework/references/board-kinds.md` they read at run time. The table is attached to the closing record.

## Verification

- The closing record carries the grep commands that produced the rows, so a second run reproduces the count.
- These rows appear: `[Dd]one` and `Approved` in `arm-pass.sh`, `Approved` and `Frontier` in `start-card.sh`, `WORKING_LANES`, `OLD_BODIES`, and the lane titles in the `plan` and `discovery` scripts.
- A result marked run is shown on a scratch board outside the repo, never this one.

## Done when

- The table is attached, covers every script, and each row has all its columns.
- The record names the commit and the grep commands.
- The Ideas card carries the table, any Issues cards are grouped as above, and all are linked here.
- No file under `skills/` changed.

## Risks

- Grep misses a literal built from parts or read from a table. Each script is read, not only grepped.
- The build goes back to counsel on a result that writes to a lane or card other than the one named, or removes or overwrites content. The two `start-card.sh` rows are neither: each writes the named card to the lane meant, and only a check is lost.
- Fixes in flight move line numbers. Rows hold for the named commit only.

## Open calls

None.

## Recommendation

Build, as one worker: the inventory is bounded, changes nothing, and gives the direction question its evidence.
