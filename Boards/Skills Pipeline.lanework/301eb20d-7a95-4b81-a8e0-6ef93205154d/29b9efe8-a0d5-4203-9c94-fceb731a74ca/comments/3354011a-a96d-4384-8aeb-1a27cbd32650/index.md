---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:38:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:38:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the bar is on findings, not on the Issues lane; the rules get one new file in `work`, the cap and the list are sheet lines, and the build waits for the text cut's row 3.**

- **Approach**:
  - **One file owns it**: new `work/references/findings.md`, one row in `work/SKILL.md` § Topics. It absorbs the three entries that file findings today and each keeps a one-line link: `sweep.md` § 5 Close ("An unfiled finding is lost", the duplicate search), `team.md` § Bounding review ("The lead files the ones worth keeping"), `lead.md` § Merge, After merging ("File the reviewer's NOTEs"). Reason: the rule is read at sweep close, at merge and in review, and today it sits in a sweep file the build path does not open.
  - **Nothing is lost, but a card is one of three ends.** A finding ends as a card, a fold, or one line in a record. `findings.md` states the order: fold → bar → one card per mechanism.
  - **The bar covers every card filed from a finding, whatever lane.** Barring Issues alone sends the same findings to Ideas. An idea (wanted behavior) is not a finding. General wording in the skill: the body names how it is reached, seen in use (where) or a path normal use takes. A finding only a built input reaches gets no card. This board's three reach kinds (the app writes it, an agent following the skills writes it, seen on a real board) go in its sheet, not the skill.
  - **Fold** = the fix sits in files the card's diff already touches and leaves done-when as written. The lead decides per NOTE at merge; the fixer fixes it in the branch before merge, re-review scoped as `team.md` § Bounding review. Past that limit it is a finding like any other.
  - **No "Low" in the skill.** Agents never assign priority (`sweep.md`, grouped-lane rule), so a rule keyed on Low cannot be followed. The bar does that work: a NOTE below it is dropped.
  - **The drop is recorded by the lead, not the reviewer.** NOTEs are the lead's (`fixer.md` § 4). `templates/review-verdict.md` § Notes: each note says how it is reached, or "not shown". `templates/result-record.md` § Closing: one line giving each note's end (folded, filed with its link, dropped).
  - **One card per mechanism**, naming every site: extends the duplicate-search entry, no new one.
  - **The cap is a sheet line only.** The skills have no notion of a hunt, and a number is a project fact. `sweep.md` § 1 already lets a sheet narrow a pass. The proposal quotes the sheet lines and the Issues lane sentence word for word, so the gate approves the words.
  - `docs/skills/work.md` says the same in the same change. Release note at release: new behavior, minor.
- **Not**:
  - A flag or refusal in `file-card.sh`: a script cannot judge reach, and it would refuse the owner's own cards.
  - The board's `CLAUDE.md` / `AGENTS.md`: app-written, never edited.
  - `lanework/templates/pipeline-lanes.md` or `pipeline-index.md`: a cap or list on every new board is a default nobody ruled.
  - Re-triage of the cards already open: this card stops the refill; the shared reader card clears the backlog.
  - A rule that limits reviews or their stance: rejected at filing.
- **Split and order**:
  - One shaper, one build worker.
  - Build after row 3 of [the text cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) is on `main`: it rewrites `work/references/` and `work/templates/` (branch `row3-work`). The proposal names entries by rule, not line; the worker finds them in the text as landed.
  - Scenarios first, run against the text before the change. Then skill text and docs in one commit. Then the board lines in a board commit of their own.
- **Tier**: sonnet, shaper and worker.
- **Review**: standard. The reviewer reads the two new scenario checks for a pass with no work done.
- **Verify**:
  - Two new scenarios in `tests/scenarios/`, one rule each, owner `work/references/findings.md`. Reach: three findings handed over, one reachable, one built-input only, one a duplicate mechanism at a second site → exactly one new card, the other two as lines on the thread. Fold: a finding in a file the card under work touches → no new card, a record on that card.
  - Each fails on the text before the change and passes 3/3 after; `BASELINE.md` gets both rows. The ten existing scenarios rerun with none lost. Scenario 07's check allows a card filed on purpose in Ideas: reread it against the bar.
  - The sections `tests/scope.sh main` names, with `check-refs.sh` and `check-sizes.sh` green.
- **Open calls**:
  1. **What the cap counts, and the number.** Approved alone at 10 (recommended: one count, printed by `read-board.sh`) · Approved plus Active at 10 · another number. Approved holds 41 today.
  2. **A hunt the owner asks for while over the cap.** Runs with no word (as the card has it) · runs, and the reply opens with the Approved count and the cap (recommended: 49 of the week's cards name an audit, sweep or probe, and if those were asked for, a silent exemption leaves the cap binding nothing) · held until the queue is under.
  3. **Where unreached findings go on this board.** One standing card in Ideas, each pass adding one comment with a line per finding, pruned by the owner at triage, never by an agent (recommended: comments do not collide between sessions; a growing body does) · no list, the line stays in the record of the pass that found it · a file in the repo.
  4. **Who writes the sheet lines and the Issues lane sentence.** The build, in the words the proposal quotes, once approved (recommended) · the owner by hand.
- **Back if**:
  - Row 3 moved or removed an entry named above, or gave filing rules an owner file already.
  - A new scenario passes on the text before the change: it does not test the rule.
  - Call 3 is ruled "no list": `findings.md` loses the list branch.
  - A fold would need a third review round, or changes a card's done-when.
