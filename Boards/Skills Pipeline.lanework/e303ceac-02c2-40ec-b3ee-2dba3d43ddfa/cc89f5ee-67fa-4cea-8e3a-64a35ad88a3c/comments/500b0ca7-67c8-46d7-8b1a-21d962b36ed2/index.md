---
schema: 1
kind: comment
created:  {at: 2026-11-30T03:59:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-30T03:59:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the ask lint now also fails asks the app draws no buttons for, merged to `main` at `84aa76b7` and pushed.**

- **Result (measured)**: options written with `*`, `+` or a number fail, one line per bullet; two or more options with no `?` on line 1, no leading handle and no line reading exactly `Options:` fail; a hidden character after a label first letter fails that line; a CRLF body fails with one line naming CRLF and no Recap message.
- **Review**: two rounds. Round 1 was rejected: the word count stopped at an invalid byte, so an ask over 80 words passed. Round 2 was approved.
- **Evidence**: the reviewer compared the lint with the app parsing code compiled from the app repo on 4,693 generated asks. Every card row is caught. Of 1,332 past comments in this repo history that passed before, 0 newly fail.
- **Gate (measured)**: full smoke on merged `main`, 32 sections in 6 groups, every group exit 0: 62, 115, 84, 131, 67 and 17 passed.
- **Different from the card**: the word count now ignores carriage returns; a tab after a list marker is caught like a space; `skills/work/templates/ask.md` leads its first block with `@anyone` and its sentence says when a named handle replaces it; `writing.md` names all three ways to a question reading.
- **Accepted, still passing the lint while the app drops the option**: a halfwidth voiced mark or SARA AM as a label second character; a non-breaking or ideographic space before `- `; a `?` followed by a combining mark. Stricter than the app: some format characters in a label, a circled-letter handle. A lone carriage return in the middle of a line is not checked.
- **Changelog**: Asks written with the wrong bullet marker, no clear question, or Windows line endings are now caught before posting, since the app shows no answer buttons for them.
