---
schema: 1
kind: card
title: "Shorten what the skills make agents write on cards"
order: 13312
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:28:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:06:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "fba9a872-a619-4f77-a44c-f3e1fbfb38ac"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "fba9a872-a619-4f77-a44c-f3e1fbfb38ac"}
  until: 2026-12-06T02:36:40Z
---
Agents following the skills write more on cards than either reader needs, and most of the excess traces to skill text: templates that ask for it, shapes that are missing, and a rule to attach evidence with no way to do it.

## Measured

Every Lanework board, agent comments since 2026-11-05. Word count is a measure here, not the goal.

| kind | n | median words | 90th percentile |
|---|---|---|---|
| ask | 673 | 36 | 57 |
| START | 516 | 77 | 210 |
| record | 4,081 | 126 | 341 |
| verdict | 593 | 248 | 1,271 |
| card body (agent-filed since 2026-11-15) | 693 | 289 | 978 |

Four samples were read in full beside their cards: 42 verdicts, counsel records and STARTs, 43 pipeline records, 36 records on docs, blog, site, tutorial and discovery boards, 29 card bodies. Shares below are the readers' estimates.

## Causes

- **Templates ask for it.** `templates/review-verdict.md` wants "the whole walk" under Checked (46% of verdict words, measured) and a Hypotheses section that restates findings (11%). The Shaping lane body asks for "scope, risks and a recommendation", so every card grows both sections.
- **Evidence has nowhere else to go.** `writing.md` says raw output goes in attachments. `post-comment.sh` has no attach flag and no template has an Attached line. Inline evidence is 10 to 18% of records and about 16% of bodies. The Skills Pipeline sheet and `evidence.md` read as "quote it".
- **Shapes are missing.** No template for a closing or built record, a ruling record, or a reply to an owner comment. Agents invent sections. Closings re-summarise the build record and the verdicts.
- **Asks hide in records.** Hand-check steps, "say if you would rather" and "choices you can overturn" sit in records, where nothing marks the card.
- **Bodies jump once, at shaping**, from about 300 words to 1,500 or more. They paraphrase the counsel record, paste repro output and cite file lines the builder re-derives. "Raw output → attachments" and "Cut: restating" cover records only.
- **Rules present, not followed.** START "about 40 words". "How the card got here → thread". "A record never mentions the human" (18 of 43). The record's Cut list.

## Keep

Blocking findings with their scenario. "Not verified" and "Not checked" lines. Departures from the card and choices taken without asking. Totals beside every count. The repro command. Rejected routes a builder would otherwise take. Recaps and answers the owner asked for.

## Proposed order

1. **Landed** (`b1e2675a`, the flag in `c18efa67`): the record rule "original stays, derivable goes", the verdict template as a short comment with the walk attached, `post-comment.sh --attach`.
2. A result-record template for built and closing records, and shapes for a ruling record and a reply.
3. `writing.md` § Card bodies: evidence and restating rules extended to bodies. The Shaping lane text loses "a recommendation".
4. A warn-only check at post time: a long first line, a long record with nothing attached, a record that asks. No length target in the skill text.
5. Resolve the evidence contradiction between `writing.md`, `evidence.md` and the board sheet.

## Done when

- The verdict shape is judged by the owner: done, "verdicts are fine" (chat, 2026-12-05). A closing record in the step 2 shape is judged the same way.
- Each change lands with its smoke case and docs page.
- The same measurement, re-run a month after release, is recorded here.

## Decided

- **Length**: a warning, never a target (step 4). The owner's rule is that word count is a measure, and the ask on it went unanswered, so its stated default applies.
- **Folding** is its own card: [Write the fold marker in agent records once the app folds comments](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40345f41-4d43-4407-8e31-cab473385a7d). The first-line check lives there.

## Risks

- A template per record kind grows the skill text this card's sibling is cutting. Held by: one result-record template for built and closing records, the ruling and reply shapes as a few lines in `writing.md`.
- A warning that fires often gets ignored. Held by: three conditions only, each one line, and the month-later measurement says whether it earns its place.
