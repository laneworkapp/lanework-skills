# Ask

The one comment that asks the human: a question, its `ask` frontmatter key written by `scripts/post-ask.sh`. Rules: `references/writing.md` § The ask. This file is the body, prose: no handle, no option lines.

- **Options** (the usual ask): `--option "<Label>: <text>"` per option, two or more; the script adds Recap last.
- **For a named person**, a gate the board's sheet names: `--for <handle>`; several people: one `--for` each. Otherwise `--for anyone`.
- **No options** (an imperative, "reply here when done"): no `--option`.

```markdown
<the ask in one sentence: a question with a `?`, or an imperative>

Why now: <one line>
If no answer: <the default and when it applies, or "blocked">
Context: <the comment above | body ▸ <section>>. Nothing restated.
```

## Filled

```sh
scripts/post-ask.sh "$BOARD" "$CARD" --body ask.md --model "$MODEL" --for kim \
  --option "A: Yes, both moves were on purpose." --option "B: No, only one was."
```

`ask.md`:

```markdown
Did you drag [572e3b41](lanework://0b1e2a3c-4d5e-4f60-8a7b-9c0d1e2f3a4b/572e3b41-5762-44dc-993c-66875f954f6b) and [7259cd45](lanework://0b1e2a3c-4d5e-4f60-8a7b-9c0d1e2f3a4b/7259cd45-d65e-467a-8825-74f680dac3fc) to Issues on purpose at 17:30Z and back at 17:31Z?

Why now: cards you dragged today re-move themselves on every reload.
If no answer: blocked. The diagnosis depends on it.
Context: the comment above.
```

The key it writes:

```yaml
ask:
  for: kim
  options:
    - {label: A, text: "Yes, both moves were on purpose."}
    - {label: B, text: "No, only one was."}
    - {label: Recap, text: "Explain this in plain terms first"}
```

## Not this

> @kim this is live in your running build: cards you dragged today are changing lanes on their own each time the board reloads. Worth a quit-and-relaunch to see whether it clears, and a note here of whether you dragged 572e3b41 / 7259cd45 to Issues on purpose at 17:30 (and back at 17:31) or only once.

Tail of a 160-word record: two hedged asks in one sentence, handle mid-thread, evidence restated, cards bare, no key. It should have been three comments: the record, the ask above, and a second ask for the relaunch (`If no answer: I assume it did not clear`).
