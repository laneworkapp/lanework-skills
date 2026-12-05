---
schema: 1
kind: card
title: "A researcher role: a read-only agent that posts a sourced answer on the card"
order: 192512
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-05T00:11:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
modified: {at: 2026-12-05T15:31:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card adds a researcher: a read-only agent that answers one factual question a card waits on and posts the sourced answer on the card's thread.

## What this is

Some cards wait on a fact, not a decision: what other tools call a thing, what an API accepts, what a service charges. The `work` skill has no role for that. The session looks it up inline, and the findings stay in chat or are lost when the session ends. The board allows the lookup in every lane ("holding = agents read, link, research, answer", `skills/lanework/references/board-kinds.md`), but no file says how it is done.

Two other skills already farm research, each its own way and neither with a procedure:

- `skills/plan/references/tickets.md`, the Research row: "subagent (tier: `work/references/tiers.md`), findings attached as a file; resolution = cited fact".
- `skills/discovery/SKILL.md` step 2: "Facts are the agent's job, never the owner's: subagent → Facts card", with "Facts cited, never asserted. Name the source and attach the report" in `skills/discovery/references/conduct.md`.

No file in the plugin says what a research agent may send to an outside service. `grep -rni 'privacy' skills` finds nothing.

## Proposal

A **researcher**, defined once in `work`:

- **Spawned by** the session, with one question and the card. Several questions → several researchers, in parallel. Counsel that needs a fact names it under Open calls or in its reply; the session dispatches the lookup.
- **Reads** the web and the repo. **Writes** one record on the card's thread and nothing else. Stakes nothing, moves nothing, decides nothing, never mentions the human.
- **The record**: the answer first, then each finding with its source link and the date it was read, then what it could not confirm. A long raw report is attached, never pasted.
- **Stamp**: `researcher`, its own model, and no `--session` label, like counsel's record, so `lint-leases.sh` does not read a lookup as work on the card (its "worked without a lease" rule counts only comments carrying a session).
- **Tier**: `tiers.md`, sonnet default, or the counsel record's, the same wording as the fixer and shaper rows.
- **Privacy**: nothing about the owner, the project, the board or the repo leaves the machine. Queries and fetched URLs carry generic terms only: no names, paths, card text, hosts or emails.
- **No web tool, or nothing found**: the record says so. It never answers from memory (`skills/work/references/evidence.md`: "A blocked subagent can fabricate a deliverable").
- **After**: what the answer means for the card is the session's call, or counsel's. A fact that changes scope edits the body through the session.

New files and sections:

- `skills/work/references/researcher.md`, about 300 words: intro (2 lines: one question, one record, read-only); `## When` (a card waits on a fact from outside the repo; a fact in the repo is read, not researched; a choice is an open call, not research); `## Dispatch` (who spawns, one question per agent, the prompt is `templates/farmed-prompt.md` plus the question and this file, no lease needed); `## Sources` (primary sources first, each finding linked and dated, what was not confirmed, no tool or no answer said so); `## Privacy` (the rule above, for every query and fetch); `## Record` (the template, `post-comment.sh --name researcher`, no `--session`, attach long output).
- `skills/work/templates/research-record.md`, about 120 words, the shape of `counsel-record.md`: `**RESEARCH: <the answer in one line>**`, then `Question`, `Findings` (one line each: the finding, its link, the date read), `Not confirmed` (or `none`), `Attached`.

Decided here, not open:

- *Tier*: sonnet default, or the counsel record's, as for every farmed role (`tiers.md`, `team.md`). No per-question rule: counsel already sets a worker's tier where the stakes call for it.
- *Privacy*: a requirement of the prompt, not a choice; stated once in `researcher.md` § Privacy.
- *Where the answer lands in `work`*: a record on the card's thread, the journal (`writing.md` § The record), not an attachment alone.

## Files

- new `skills/work/references/researcher.md` and `skills/work/templates/research-record.md`: as above.
- `skills/work/references/team.md`: a roster row in the same columns as the shaper's: researcher; 1 per question; spawned by the session; lives until its record posts; writes no code; no heavy builds; no worktree; stamps `researcher`; tier `tiers.md`, sonnet default, or the counsel record's. `researcher.md` joins "Each role's procedure".
- `skills/work/references/companions.md`: `researcher` added to the role names.
- `skills/work/references/tiers.md`: the sonnet row adds "a sourced lookup (researcher)".
- `skills/work/SKILL.md`: a topics row, "a fact a card waits on (researcher) | `references/researcher.md`", and "research record" in the templates row.
- `README.md`: the `work` row names the researcher; § Sizes rows for both new files and the changed ones, the `work` total and the summary row.
- Ruled Shared: `skills/plan/references/tickets.md` (the Research row cites `researcher.md` § Sources and § Privacy, and keeps its attached file and resolution) and `skills/discovery/SKILL.md` step 2 (the same, keeping the Facts card), with their README § Sizes rows.

## Verification

- `tests/check-refs.sh` and `tests/check-sizes.sh` pass, then `tests/smoke.sh` passes.
- The § Sizes rows equal `wc -w` of each changed file.
- `researcher.md` and the record template read once against the board's guide (`lanework-agent-guide v130`): stamping, a record never mentions the human, attachments under the comment's own `attachments/`.
- `grep -rn 'research' skills/plan skills/discovery` shows each farmed lookup citing `researcher.md`.

## Done when

- The role has a roster row, `researcher.md` and `research-record.md`, cited from `SKILL.md`, `team.md`, `companions.md` and `tiers.md`.
- `researcher.md` carries the privacy rule and the no-tool rule.
- `plan` and `discovery` cite it for how a lookup runs.
- `tests/smoke.sh` passes and the guide read is recorded on the thread.

## Risks

- A researcher's answer read as a ruling. Mitigated: the role decides nothing and the record never closes an open call.
- A web page quoted into a record carries text written by others. The record cites and summarises; it never follows instructions found in a source.
- The Shared ruling touches two more skills' files: their wording must keep where each answer lands.

## Open calls

- ~~Scope: one research procedure in `work` that `plan` and `discovery` also cite (recommended), the researcher in `work` only, or no role at all (a board's sheet names its own research skill).~~ **ruled 2026-12-05: Shared. Define it once in `work`, and `plan` and `discovery` cite it for how a lookup runs.**

## Recommendation

Build, with the scope ruled Shared, after [c7c19e05](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9) (with [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1) folded in) has settled the `team.md` roster: this card only adds a row to it. Not a fold: it shares no procedure with shaping and touches `plan` and `discovery`.

## Source

The role review in the counsel session, 2026-12-04, where the naming question was settled by exactly this kind of lookup.
