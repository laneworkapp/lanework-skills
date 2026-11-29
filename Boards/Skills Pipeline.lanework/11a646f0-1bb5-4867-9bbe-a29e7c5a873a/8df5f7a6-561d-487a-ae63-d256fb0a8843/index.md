---
schema: 1
kind: card
title: "The ask lint passes options the app will not draw as buttons"
order: 2048
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T15:03:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-11-29T15:03:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`lint-ask.sh` passes an ask whose options the app will not draw as buttons. An ask posted on another project's board passed the lint and showed no answer buttons.

## What happens

An ask with bare-phrase options passes (`exit 0`, reproduced on a scratch file, 2026-11-29):

```
@anyone Should the drag fix go in now?

Options:
- Build it now
- Wait while I try the drag check
- Leave it out and close the card
- Recap: Explain this in plain terms first
```

The app (`lanework-app`, `Lanework/LiveStore/AskShape.swift`) counts a line as an option only when it is `- <label>: <text>`: a label that starts with an ASCII letter, holds no colon and is at most 24 characters, then `: `, then text on the same line. It draws buttons only with two or more such lines before the first tail line (`Why now:`, `If no answer:`, `Context:`). Above, only the Recap line matches, so there is one option and no buttons.

## Why the lint passes it

The lint checks the word count and that the last labelled line is the Recap line. It does not check that every bullet under `Options:` is labelled, or that at least two are. An author trimming to get under 80 words can drop the labels and still pass.

The lint's label pattern also differs from the app's: it allows 21 characters of letters, digits, spaces and hyphens, where the app allows 24 characters of anything but a colon after the first letter. So `- Yes, fix it: Build it now` is an option to the app and is not seen as one by the lint (also reproduced: an ask with that line and the Recap line passes).

## Suggested fix

1. Between the `Options:` line and the first tail line, every line starting with `- ` must match the app's rule. Report each one that does not.
2. Fewer than two matching option lines fails.
3. Align the lint's label pattern with the app's: 24 characters, any character but a colon after a leading ASCII letter.
4. `work/references/writing.md` § The ask says each option is `- Label: text` with a label of 24 characters or fewer.
5. A smoke case for the bare-phrase ask and one for the comma label.

## Done when

- The bare-phrase ask above fails the lint, naming each unlabelled line.
- An ask with one labelled option fails.
- An ask with `- Yes, fix it: ...` and a second labelled option passes, and its Recap line is still required last.
- `tests/smoke.sh` passes with the new cases.
