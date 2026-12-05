---
schema: 1
kind: card
title: "Shorten what the skills make agents write on cards"
order: 11264
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:28:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
waiting: {for: anyone, since: 2026-12-05T13:28:49Z, comment: 054221ac-acaa-4e31-ab1a-46bc4beb8896}
modified: {at: 2026-12-05T13:28:50Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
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

1. Verdict template: one line per check on the card, the walk and the hypothesis list attached. An attach flag on `post-comment.sh`.
2. A result-record template for built and closing records, and shapes for a ruling record and a reply.
3. `writing.md` § Card bodies: evidence and restating rules extended to bodies. The Shaping lane text loses "a recommendation".
4. A warn-only check at post time: a long first line, a long record with nothing attached, a record that asks.
5. Resolve the evidence contradiction between `writing.md`, `evidence.md` and the board sheet.

## Done when

- A pilot rewrite of one real verdict and one real closing record is judged by the owner.
- Each change lands with its smoke case and docs page.
- The same measurement, re-run a month after release, is recorded here.

## Open calls

- Whether records get a length target, a warning, or neither.
