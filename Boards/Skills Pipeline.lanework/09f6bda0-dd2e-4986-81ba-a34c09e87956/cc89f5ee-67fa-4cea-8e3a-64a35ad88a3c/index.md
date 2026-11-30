---
schema: 1
kind: card
title: "The ask lint still passes some asks that draw no buttons"
order: 1024
labels: [{text: "work", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}]
created:  {at: 2026-11-29T15:49:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-30T00:23:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-30T00:53:43Z
---
`lint-ask.sh` still passes some asks the app draws no buttons for. Found by the reviewer of [8df5f7a6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8df5f7a6-561d-487a-ae63-d256fb0a8843), outside that card.

## What happens (reproduced on scratch files against `main`, 2026-11-30)

| ask | lint today | app |
|---|---|---|
| options written `* Yes: …` or `1. Yes: …` | passes | no options, no buttons |
| first line `Pick one for the drag fix,` then the handle, then two `- ` options | passes | no buttons: line 1 has no `?` and does not start with a handle, and no `Options:` line |
| the same with an `Options:` line above the options | passes | buttons |
| `- A` followed by a zero-width joiner, then `: text` | passes | that option is dropped |
| CRLF line ends | fails, with the misleading message "options must end with the standing line" | buttons, each answer carrying a stray carriage return |

## The app rule for a question reading (read from `AskShape.swift` on the app repo `main`)

Buttons need two option lines and one of: the first non-blank line holds a `?`; the first non-blank line starts with a handle; a line reading exactly `Options:` sits above the first option.

## The fix

In `skills/work/scripts/lint-ask.sh`, inside the option check that 8df5f7a6 added, over the same span:

1. **Other markers**: a line starting with `* `, `+ ` or a number and `. ` or `) ` (after optional spaces or tabs) is a violation: options use `- `. One line per such bullet, quoting it.
2. **Question reading**: an ask with two or more option lines must have a first line that holds a `?` or starts with a handle, or a line reading exactly `Options:` above the first option. Otherwise one violation naming the three ways.
3. **Hidden characters after the first letter**: a label whose second character is a joiner, a format character, an emoji modifier or a tag character is not an option, the same way a combining mark already is not.
4. **CRLF**: a body with a carriage return at a line end gets one violation saying so, and the option check is skipped, so the misleading Recap message no longer prints.

`skills/work/references/writing.md` § The ask: the option-shape line also says `- ` bullets only. The line 1 rule is already there (`@<handle>` on line 1); add the three ways only if they fit in the same line.

## What it touches

- `skills/work/scripts/lint-ask.sh` (and its header comment)
- `skills/work/references/writing.md`
- `tests/smoke.sh`, `lint_ask` section
- `README.md` Sizes rows if a word count moves

## Verified by

New `lint_ask` smoke cases, each failing on the old script where it should:

- `* ` options, `+ ` options, `1. ` options and `1) ` options each fail, naming each bullet
- a `* ` bullet after the `Context:` line is not checked
- no `?`, handle mid-line, no `Options:` line, two options: fails
- the same with an `Options:` line: passes; with a `?` on line 1: passes; with the handle leading and no `?`: passes
- an ask with no options and no `?` still passes (an imperative ask)
- a zero-width joiner after the first letter of a label: that line fails
- a CRLF body fails with the CRLF line and without the Recap line
- every ask body in this repo history that passes the lint on `main` is run through the new lint; any that newly fails is listed in the closing record with the reason
- both fenced asks in `skills/work/templates/ask.md` still pass

Then `tests/smoke.sh --only lint_ask,post_comment,label_kinds,discovery`, then the full smoke.

## Done when

- Each row of the table above that draws no buttons fails the lint with a line that says why.
- The CRLF ask fails with a message that names CRLF.
- No ask shipped in `skills/` as an example fails.

## Accepted

- Label length stays counted in code points. A label of joined emoji can fail the lint and work in the app. Counting the way the app does needs a grapheme table that the Python standard library does not have.
- A numbered or starred list that is not a set of options cannot sit above the tail lines of an ask. Such a list belongs in a record.
