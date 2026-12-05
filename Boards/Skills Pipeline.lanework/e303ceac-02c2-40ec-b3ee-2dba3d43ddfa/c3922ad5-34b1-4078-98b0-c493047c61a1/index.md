---
schema: 1
kind: card
title: "Counsel checks a proposal before the owner's gate, replacing the undefined proposal reviewer"
order: 191488
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:11:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "role review"}}
modified: {at: 2026-12-05T13:53:41Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card has counsel check a shaped proposal before it reaches the owner's gate, so the owner is no longer its first reviewer.

## What this is

Builds separate the maker from the checker: the fixer builds, the reviewer checks. Proposals have no checker. `skills/work/references/team.md` carries a placeholder for one, "**proposal reviewer** | not defined yet", and nothing in `skills/work/references/counsel.md` covers a finished proposal: its § Back lists five reasons to go back to counsel (a `Back if` line, a departure from the record, Phase-2 blast radius, open BLOCKING findings, doubtful evidence), and none of them is a finished proposal.

The role review gave the reason the split matters, from Anthropic's harness write-up: agents "reliably skew positive when grading their own work". That quote is inherited from the review, not re-checked here.

A second gap the check exposes: the roster says counsel lives until "its card closes", but a card shaped under counsel does not close; it leaves for the owner's gate in Proposed, and the build stage consults afresh (`counsel.md` § When: no consult when "the thread already holds a counsel record for this stage"). Nothing says when a shape-stage counsel is shut down.

## Proposal

No new role. Counsel already made the card's shaping calls on the top tier, so it checks the result.

- **When**: the shaper hands back ([c7c19e05](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9), `shaper.md` § Hand back). Before the session posts any ask or moves the card, it sends the proposal back to the same counsel agent, by name.
- **What counsel reads**: the body against its own record and the proposal bar (the board sheet's sections, else `shaper.md` § Proposal).
- **What it returns**: a follow-up record on the thread, stamped `counsel` as every counsel answer is: `**CHECK: ready**`, or `**CHECK: change**` with each point and the section it is in, plus any open call it adds or drops.
- **Rounds**: a change goes to the shaper (the same agent, by name), then a second check. Still not ready after round 2 → each open point becomes an open call on the card, asked by the session. No third round, as for review (`team.md` § Bounding review).
- **No check**: counsel recused at shaping (low stakes, its call). A session on the top tier consults no one, so it checks its shaper's proposal itself against the same bar; when it shaped the card itself, the owner's gate is the first reader (Risks).
- **Shut down**: a shape-stage counsel stops after its last check. The build stage spawns a new one.
- The placeholder row leaves `team.md`, and counsel's "lives until" reads "its card closes, or its proposal check at shaping".

Decided here, not open:

- *A record on the thread, or only a reply to the session?* A record. `counsel.md` § Back already says "Answer = a follow-up record on the thread, same stamp", and `templates/counsel-prompt.md` ends "Asked back later on this card: answer with a follow-up record". The thread is where the next agent resumes from (`team.md` § Channels). The check is one short record, about 40 words.
- *Cost, one more top-tier turn per shaped card*: paid only where counsel stayed in, so only on cards with a real call. It is counted with the other consults in the final report (`sweep.md` § Close) and falls inside the consult-cost trial the counsel card already left open ([afa5a72f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/afa5a72f-8b2a-48cb-9c7b-087e3a06fc1b), "Left for a trial"). Approving this card is the decision to pay it.

## Files

- `skills/work/references/counsel.md`: a new `## Check` section, about 110 words, between § The record binds and § Back: when, what counsel reads, what it returns, two rounds, the three no-check cases. § Cost gains the shape-stage shutdown line.
- `skills/work/templates/counsel-record.md`: a `## Check` shape, about 45 words: the `CHECK:` line, then `Change` (each point, its section) and `Open calls` (added, dropped, or none).
- `skills/work/templates/counsel-prompt.md`: one line before the last, about 20 words: "Asked to check the proposal: `counsel.md` § Check, the shape in `counsel-record.md` § Check." No new stage value: the check is a message to the agent already spawned, not a new spawn.
- `skills/work/references/team.md`: counsel's "lives until" cell; the placeholder row removed (shared with [c7c19e05](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9)).
- `README.md` § Sizes: new counts for the changed files, the `work` total and the summary row.

## Verification

- `tests/check-refs.sh` and `tests/check-sizes.sh` pass, then `tests/smoke.sh` passes.
- The § Sizes rows equal `wc -w` of each changed file.
- `counsel.md` § Check and the `Check` record shape read once against the board's guide (`lanework-agent-guide v130`): a record never mentions the human and holds no question, and the asks stay with the session.
- `grep -rn 'proposal reviewer' skills` prints nothing.

## Done when

- `counsel.md` says when a proposal goes back, what counsel returns, how many rounds, when there is no check, and when a shape-stage counsel stops.
- `counsel-record.md` has the `Check` shape and `counsel-prompt.md` points at it.
- `team.md` has no undefined row.
- `tests/smoke.sh` passes and the guide read is recorded on the thread.

## Risks

- A top-tier session that shaped a card itself gets no independent check. Accepted: spawning a top-tier checker for every such card costs a turn on exactly the sessions that already run on the top model, and the owner's gate remains.
- Counsel checking a proposal built on its own record may share its blind spots. It reads against the bar, not only its record, and the owner's gate still follows.

## Open calls

None. The two listed before are decided above.

## Recommendation

Fold into [c7c19e05](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9): the check reads against the proposal bar that card writes into `shaper.md`, and both edit the same `team.md` roster and the same hand-off. [f8ccf948](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011) is unaffected.

## Source

Depends on the counsel change (0.15.0). Source: the role review in the counsel session, 2026-12-04.
