# Reviewer verdict

Rules: `references/reviewer.md` § Verdict, `references/team.md` § Bounding review.

Two parts: the comment, and the walk attached to it (`scripts/post-comment.sh … --attach <walk file>`). Both plain Markdown, no code fence, no hard line breaks inside a paragraph or list item, a blank line after every list. Anchors, symbols, shas and paths in inline code; every card and comment a `lanework://` link.

- `**Blocking**: none.` on one line when clean.
- **Questions for the lead** sits above Notes; leave it out when none.
- **Notes**: only what a person could act on, or a result someone will cite; a check that came up clean goes in the walk only. `**Notes**: none.` on one line when empty.
- **Checked**: only what the walk adds to the thread. One bullet per item that departs from a clean pass (REASONED, a path not run, a count without its total), per limit seen, per run of your own. Evidence the fixer already posted is linked, never restated: a run that confirms the fixer's record links that record and says "reproduced" (`references/writing.md` § The record). All clean → the first line alone.
- **Hypotheses**: adversarial reviews only; the count here, the list in the walk.

## The comment

**Verdict: APPROVE.** <one sentence: why, and the note count>

(or **Verdict: REQUEST-CHANGES.** and one sentence naming the blocking count)

- **Stance**: <standard | adversarial, and the trigger>
- **Round**: <1 | 2 | lead-ruled re-check>
- **Card**: [<title>](lanework://<board>/<card>)
- **Branch**: `<branch>` at `<head sha read off the branch>`

**Blocking**

1. `file:line @ sha` "<quoted fragment>": <failure scenario: input or state -> wrong result>. Fix: <direction>.

**Questions for the lead**

1. <owner-only or scope question>

**Notes**

1. <anchor>: <never blocks; the lead may file it as a card>

**Checked**: all nine items walked, <N depart from a clean pass | all clean>. [The walk](attach:<walk file name>).

- **Own run**: <what was reproduced, the record it confirms as a link to that comment: `lanework://<board>/<card>/<comment>`, never the card alone>
- **<checklist item>**: <the departure: REASONED and why | not run | no denominator>
- **Seen, unchanged**: <a limit the diff leaves as it was>
- **Hypotheses**: <N of M held>

## The walk (attached)

One bullet per checklist item (`references/reviewer.md` § Checklist), every item present, nested bullets where an item has several facts. Raw output goes here, not in the comment.

- **Context**: <card, thread and linked threads read; LINKED CONTEXT real>
- **Diff from the merge-base**: <the base sha, files and line counts read>
- **Correctness vs done-when**: <what was compared against the card's observation>
- **Project conduct**: <repo CLAUDE.md bars checked; any "assume Y" shapes>
- **Both paths**: <second path handled, flagged, or why only one applies>
- **Fail-before**: <FIXER RUN checked | OWN RUN agreed | REASONED, and why>
- **Test adequacy**: <named and located like its neighbours>
- **Blast radius**: <Phase-2 actual vs Phase-1 expected; unexplained churn>
- **Population**: <every delta arrived with its denominator, or didn't>

**Hypotheses**, written before reading <the reports, as links>. <N of M held.>

1. <hypothesis, and what refuted or confirmed it>
