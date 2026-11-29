---
schema: 1
kind: card
title: "The ask lint passes options the app will not draw as buttons"
order: 1024
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T15:03:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-11-29T15:18:46Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T15:48:44Z
---
`lint-ask.sh` passes an ask whose options the app will not draw as buttons. An ask posted on another project board passed the lint and showed no answer buttons.

## What happens (reproduced on scratch files, 2026-11-29)

This ask passes with exit 0:

```
@anyone Should the drag fix go in now?

Options:
- Build it now
- Wait while I try the drag check
- Leave it out and close the card
- Recap: Explain this in plain terms first
```

Only the Recap line is an option to the app, so it draws no buttons. An ask with `- Yes, fix it: Build it now` also passes, while the lint does not see that line as an option at all.

## The app rule (read from `AskShape.swift` on the app repo `main`)

- The option list is every line from below the first line to the first line starting `Why now:`, `If no answer:` or `Context:`.
- An option line: optional spaces or tabs, `- `, a label, `: `, then non-empty text on the same line.
- A label starts with an ASCII letter, holds no colon and is at most 24 characters.
- Buttons need two or more option lines. A line reading `Options:` is not required.

## Why the lint passes it

The lint only checks that the last line matching its own label pattern is the Recap line. Its pattern is narrower than the app's (21 characters of letters, digits, spaces and hyphens), and it never checks that every bullet is labelled or that there are two.

## The fix

In `skills/work/scripts/lint-ask.sh`, over the same span the app reads (below the first line, up to the first tail line):

1. Every line that starts with `- ` after optional spaces or tabs must be an option line by the app rule. One violation line per bullet that is not, quoting it.
2. With any bullet in that span, fewer than two option lines is a violation.
3. The Recap check uses the app rule to find the last option line, so a comma label counts.
4. The label limit is 24 characters, counted as characters, not bytes.

`skills/work/references/writing.md` § The ask gains the option shape in one line: `- Label: text`, label 24 characters or fewer, starting with a letter, no colon. `skills/work/templates/ask.md` already shows the right shape and stays as it is.

## What it touches

- `skills/work/scripts/lint-ask.sh` (and its header comment)
- `skills/work/references/writing.md`
- `tests/smoke.sh`, `lint_ask` section
- `README.md` Sizes rows if a word count moves

## Verified by

New `lint_ask` smoke cases, each failing on the old script where it should:

- the bare-phrase ask above: fails, naming each of the three unlabelled lines
- one labelled option and nothing else: fails
- `- Yes, fix it: Build it now` plus the Recap line: passes; the same ask with Recap not last: fails
- a label of exactly 24 characters passes, 25 fails; a 24-character label holding a non-ASCII letter passes
- a label starting with a digit, a label holding a colon, and a labelled line with no text after `: ` each fail
- an indented option line counts
- a bullet after the `Context:` line is not checked
- an ask with no bullets, and a record that mentions nobody, still pass untouched
- every ask body in this repo history that passed before is run through old and new lint; any that newly fails is listed in the closing record with the reason

Then `tests/smoke.sh --only lint_ask,post_comment,label_kinds`, then the full smoke.

## Done when

- The bare-phrase ask fails the lint with one line per unlabelled bullet.
- An ask with a single option line fails.
- An ask with a comma label and the Recap line passes, and Recap is still required last.
- `tests/smoke.sh` passes with the new cases.

## Accepted

- One real option plus the Recap line passes, because the app counts Recap as an option and draws both buttons.
- A list that is not a set of options cannot sit above the tail lines of an ask any more. An ask has under 80 words, and such a list belongs in a record.
