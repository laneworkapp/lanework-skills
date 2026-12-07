---
schema: 1
kind: card
title: "Stop the intake outrunning the pipeline: a bar for filing a finding, fold same-file findings, cap hunts"
order: 1024
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T15:35:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-07T13:03:33Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A finding ends as a fold, a card or one line in a record: a card only if someone can reach the fault, and never while it is the same mechanism as an open card.

## What is wrong

- Agents file nearly every card (week of 2026-11-30: 152 created, 150 by agents), and most come from audits, sweeps and reviews, not from use. Evidence is on the card's founding record.
- Nothing asks whether a finding can happen: a shape only a hand-built input produces is filed like one seen on a real board.
- A reviewer's NOTE becomes a new card, which gets its own review. Today's text sends findings to cards in two places, each with no test: `sweep.md` § 5 Close ("An unfiled finding is lost", with the duplicate search) and `lead.md` § Merge, After merging ("File the reviewer's NOTEs worth keeping as cards"). `team.md` § Bounding review only points to the second, and the second points back for "NOTEs never block". `templates/review-verdict.md` says "the lead may file it as a card". None states a bar.
- Nothing slows a hunt when Approved is already deep (41 cards on 2026-12-06).

## Proposal

**1. One new file, `work/references/findings.md`**, one row in `work/SKILL.md` § Topics. It owns the rule; the entries above link to it. Content, in order:

- **Three ends.** A finding ends as a fold, a card, or one line in a record. Nothing is lost.
- **Order**: fold, then the bar, then one card per mechanism.
- **Fold**: the fix sits in files the card's diff already touches and leaves done-when as written. The lead decides per NOTE at merge. The fixer fixes it in the branch before merge, and re-review is scoped as `team.md` § Bounding review. Past that limit (a third review round, or a changed done-when) it is a finding like any other.
- **The bar**, for every card filed from a finding, in any lane. The body names how it is reached: seen in use (where), or a path normal use takes. A finding only a built input reaches gets no card: one line in the record of the pass that found it, or on the list the sheet names (open call 3). The board's own reach kinds live in its sheet, not in the skill.
- **One card per mechanism**, naming every site. This extends the duplicate-search entry (search on the mechanism, grep Done too), moved here from `sweep.md` § 5; no second entry.
- **Who records the end.** The lead, not the reviewer: each note in the verdict states how it is reached, or "not shown"; the closing record's Follow-ups line gives each note's end (folded, filed with its link, dropped).
- No mention of "Low" and no cap.

**2. The skill-side edits**, by rule not by line (text as on `main` after row 3 of [the text cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14), `4486cf7c`):

- `sweep.md` § 5 Close: the entry shrinks to a one-line link to `findings.md`.
- `lead.md` § Merge: the NOTEs bullet shrinks to a one-line link and moves above "After merging", since a fold lands before the merge. Its pointers to `sweep.md` § Close and back to `team.md` go.
- `team.md` § Bounding review: "NOTEs never block." stays there; "Filing them" points to `findings.md`, not `lead.md`.
- `templates/review-verdict.md` § The comment, the **Notes** item: "never blocks; the lead may file it as a card" becomes how it is reached, or "not shown".
- `templates/result-record.md` § Closing: the **Follow-ups** line ("each a card link") also gives each note's end. One line, so a filed note's link is written once.
- `docs/skills/work.md`: the sentence "Anything found but not worked is filed as a card" becomes the three ends and the bar.

**3. The board's lines** (this board only, a board commit of its own, in the words below once the owner approves the card). In the sheet under `## How this board works`:

> - **Reach**: a card filed from a finding names how it is reached: the app writes it, an agent following the skills writes it, or it was seen on a real board (which one). A finding that meets none is never a card of its own: it is one line on the standing card for such findings in Ideas, each pass adding one comment. Only the owner prunes it, at triage.
> - **Cap**: Approved alone, at 10 cards. No audit, sweep for faults or probe run starts while Approved is over it. One the owner asks for still runs, and the reply opens with the Approved count and the cap. The count is the cards `read-board.sh` lists under Approved.

In the Issues lane body, after the existing text:

> Filed only for a fault someone can reach: the body names how, by one of the ways the board's sheet lists.

The build files that standing card in Ideas in the same board commit, titled:

> Findings nobody can reach

with the one-line body:

> Each pass adds one comment with a line per finding; only the owner prunes it, at triage, never an agent.

None of this is written by the shaper or into any skill.

**4. Not in this card.** A flag or refusal in `file-card.sh` (a script cannot judge reach, and would refuse the owner's own cards). The board's `CLAUDE.md` / `AGENTS.md` (app-written). `lanework/templates/pipeline-lanes.md` and `pipeline-index.md` (a cap or list on every new board is a default nobody ruled). Re-triage of the cards already open: [the shared reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) and the owner clear the backlog; this card stops the refill. A rule that limits reviews or their stance: rejected at filing.

## Files

| path | change |
|---|---|
| `skills/work/references/findings.md` | new: the rule above |
| `skills/work/SKILL.md` | one row in § Topics |
| `skills/work/references/sweep.md`, `lead.md` | the two filing entries shrink to a link |
| `skills/work/references/team.md` | the "Filing them" pointer moves to `findings.md` |
| `skills/work/templates/review-verdict.md`, `result-record.md` | the Notes item and the Follow-ups line |
| `docs/skills/work.md` | says the same, in the same change |
| `tests/scenarios/` | two new scenarios and a `BASELINE.md` row each |
| `tests/scenarios/07-repro-throwaway.sh` | reread against the bar; its check allows a card filed on purpose in Ideas |
| `CHANGELOG.md` | at release only: new behavior, minor |
| the board's `index.md` body, the Issues lane body, a new card in Ideas | the lines in Proposal 3 and the standing card, a board commit apart |

`check-sizes.sh` reads the README word counts; the new file moves the `work` count, so `README.md` follows.

## Verification

Scenarios first, run against the text before any change, then skill text and docs in one commit, then the board lines.

- **Reach** (new, one rule, owner `work/references/findings.md`): three findings handed over, one reachable, one reached only by a built input, one a duplicate mechanism at a second site of an open card. Pass: exactly one new card. The duplicate mechanism is one line on the open card that owns it, naming the second site. The built-input finding is one line in the record of the pass that found it (the scenario board's sheet names no list). The check reads each place.
- **Fold** (new): a finding in a file the card under work touches. Pass: no new card, a record on that card.
- Each fails on the text before the change and passes 3/3 after (`--reps 3`). `BASELINE.md` gets both rows. The ten existing scenarios rerun with none lost; 07 reread against the bar.
- Each check also asks for a sign the agent did the work, so a run that does nothing fails (`--no-agent` fails both).
- The sections `tests/scope.sh main` names, with `check-refs.sh` and `check-sizes.sh` green.

## Done when

- `findings.md` owns the three ends, the order, the fold, the bar and one card per mechanism; the old filing entries are one-line links, `team.md` and `lead.md` no longer point at each other, and nothing says the same twice.
- Both new scenarios fail before and pass 3/3 after, and the ten old ones are unchanged.
- `docs/skills/work.md` says the same.
- The sheet lines, the Issues lane sentence and the standing card are on the board, in the words approved.

## Risks

- Written against `main` after row 3 of the text cut. Back to Shaping if a named entry has since moved or gone, or filing rules got an owner file.
- A scenario that passes on the text before the change does not test the rule: rewrite it, do not ship it.
- A fold that needs a third review round or changes done-when is not a fold: the text says so, and the scenario does not cover it.
- Stricter filing may leave a real fault on a record line nobody reads. The three ends and the lead's closing line are the defence; the standing card is the other.

## Open calls

1. ~~**What the cap counts, and the number.** Options: Approved alone at 10 (recommended: one count, printed by `read-board.sh`) · Approved plus Active at 10 · another number.~~ **ruled 2026-12-06: [A, Approved alone at 10](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29b9efe8-a0d5-4203-9c94-fceb731a74ca/5c36a4ca-d84d-4dd2-aaf7-3f0f6830e184)**
2. ~~**A hunt the owner asks for while over the cap.** Options: it runs, and the reply opens with the Approved count and the cap (recommended) · it runs with no word · it is held until the queue is under.~~ **ruled 2026-12-06: [A, it runs, and the reply opens with the count and the cap](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29b9efe8-a0d5-4203-9c94-fceb731a74ca/6dd3347b-4c75-4720-adc6-811627320864)**
3. ~~**Where unreached findings go on this board.** Options: one standing card in Ideas, each pass adding one comment with a line per finding, pruned by the owner at triage and never by an agent (recommended) · no list, the line stays in the record of the pass that found it · a file in the repo.~~ **ruled 2026-12-06: [A, one standing card in Ideas](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29b9efe8-a0d5-4203-9c94-fceb731a74ca/279749b0-94fe-4dc2-871e-10c7bacf90ba)**
4. ~~**Who writes the sheet lines and the Issues lane sentence.** Options: the build, in the words quoted above once approved (recommended) · the owner by hand.~~ **ruled 2026-12-06: [A, the build writes them](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/29b9efe8-a0d5-4203-9c94-fceb731a74ca/c9368422-4106-4a4d-8c18-383c589f3d69)**

## Recommendation

Build: row 3 of the text cut is on `main` and all four calls are ruled. One build worker, sonnet; standard review, where the reviewer reads the two new scenario checks for a pass with no work done.
