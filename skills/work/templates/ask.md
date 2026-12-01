# Ask

The one comment that asks the human. Rules: `references/writing.md` § The ask. Three cases:

- **Options** (the usual ask, the one the template below shows): line 1 is the question, no handle, on a board whose guide line has handle-free asks (`writing.md` § The ask). Elsewhere it leads with `@anyone`.
- **For a named person**, a gate the board's sheet names: their handle leads line 1 (`@kim <the ask>`), several people: every handle (`@a @b <the ask>`).
- **No options** (an imperative, "reply here when done"): keeps `@anyone` on line 1, on every board.

Post with `scripts/post-ask.sh --for <anyone|handle>`: lint, clock stamp and the card's `waiting` in one step.

```markdown
<the ask in one sentence: a question with a `?`>

Options, only when choosing (the `Recap` line ends them, always):
- A: <one line>
- B: <one line>
- Recap: Explain this in plain terms first

Why now: <one line>
If no answer: <the default and when it applies, or "blocked">
Context: <the comment above | body ▸ <section>>. Nothing restated.
```

## Filled

```markdown
@kim Did you drag [572e3b41](lanework://0b1e2a3c-4d5e-4f60-8a7b-9c0d1e2f3a4b/572e3b41-5762-44dc-993c-66875f954f6b) and [7259cd45](lanework://0b1e2a3c-4d5e-4f60-8a7b-9c0d1e2f3a4b/7259cd45-d65e-467a-8825-74f680dac3fc) to Issues on purpose at 17:30Z and back at 17:31Z?

Options:
- A: Yes, both moves were on purpose.
- B: No, only one was.
- Recap: Explain this in plain terms first

Why now: cards you dragged today re-move themselves on every reload.
If no answer: blocked. The diagnosis depends on it.
Context: the comment above.
```

## Not this

> @kim this is live in your running build: cards you dragged today are changing lanes on their own each time the board reloads. Worth a quit-and-relaunch to see whether it clears, and a note here of whether you dragged 572e3b41 / 7259cd45 to Issues on purpose at 17:30 (and back at 17:31) or only once.

Tail of a 160-word record: two hedged asks in one sentence, handle mid-thread, evidence restated, cards bare. It should have been three comments: the record, the ask above, and a second ask for the relaunch (`If no answer: I assume it did not clear`).
