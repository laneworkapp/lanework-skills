---
schema: 1
kind: card
title: "Stop the intake outrunning the pipeline: a bar for Issues, fold same-file findings, cap hunts"
order: 11264
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T15:35:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:35:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
An Issue is filed only for something reachable, a finding in the files under work joins the card under work, and hunts stop while the build queue is full.

## What is wrong

- Agents file nearly every card on this board, and most come from audits, sweeps and reviews, not from use.
- Nothing asks whether a finding can happen: a shape only a probe produces is filed like one seen on a real board.
- A review's leftovers become new cards, each of which gets its own review.
- Nothing slows a hunt when Approved is already deep.

## Proposal

1. **A bar for an Issue.** The body names how it is reached: the app writes it, an agent following the skills writes it, or it was seen on a real board (which one). A finding that meets none of these goes as one line on a standing list card, never a card of its own.
2. **Fold, don't file.** A finding made while fixing or reviewing a card, in files that card already touches, joins that card or its landing batch. A Low finding left over from a review is fixed in place or dropped, with a line in the verdict.
3. **One card per root cause.** A hunt that finds one fault in six scripts files one card naming the six.
4. **A cap on hunts.** No audit, sweep for faults or probe run starts while Approved holds more than 10 cards. A hunt asked for by the owner is exempt.

## For the shaper to settle

- Which rule goes where. General filing rules belong in `work/references/` (one topic, one file; extend an entry before adding one). A number for this board belongs in the board's instruction sheet, not in a skill.
- Where the standing list lives, and who prunes it.
- How a reviewer's verdict records a dropped Low finding (`work/references/reviewer.md`, `work/templates/`).
- Whether the cap counts Approved alone or Approved plus Active.

## Done when

- The filing rules are in the `work` skill, each in one file, and the docs page says the same.
- The board's instruction sheet carries the cap.
- A scenario run shows an agent folding a same-file finding and declining to file an unreachable one.
