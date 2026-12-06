---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:20:45Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T21:20:45Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the form-feed fence is the back-if, and it is fixed on this card: the closing-fence check stops at the first later line that starts with `---`, whatever follows**

Reproduced at `683e3df3` on a throwaway board, six trailing bytes (form feed, vertical tab, `0x1C`, no-break space, em space, next-line), each with a later `---` line in the body. No smoke section run.

- **What happens**: all six exit 0 and post the question. With no `modified` key, `waiting` and `modified` are written into the body, below the fence the validator reads, so the card is changed and unmarked. With a `modified` key the mark lands in the frontmatter, but the restamp reads on to the body's `---`, so body lines starting `waiting:` or `modified:` are open to the overwrite already measured for `--- `. The validator passes the form-feed card.
- **Why it is the back-if**: a question posted, the card unmarked and its body written, for a cause readable in the file before the post. The body's first sentence promises this cannot happen. That the shape was not among the measured ones does not make it a limit.
- **Approach**: the check takes the first line after line 1 that starts with `---`. It must be exactly `---`, else the same refusal and message as today. No list of blank characters, so nothing depends on what the validator strips. Measured with that one pattern changed: refuses all twelve cards (six bytes, with and without `modified`); a card `file-card.sh` writes passes.
- **Not**: `[[:space:]]`. Measured under `LC_ALL=C`: it refuses form feed and vertical tab and passes the other four. Not a list of Unicode spaces copied from the validator: a second list to keep in step. Not an accepted limit: the fix is one pattern.
- **Accepted narrowing**: a card whose frontmatter holds a line starting with `---` at the first column is refused. No writer produces one.
- **Deliver**, same fixer, same branch, test first:
  - smoke cases in `sec_post_comment`, the usual three assertions: a form feed and a no-break space after the closing fence, each with a later `---` line in the body, with and without a `modified` key
  - the check, its comment, the header line and the `docs/scripts/work.md` row: "the first later line that starts with `---`"
  - the body's closing-fence bullet reworded to match, and this shape added under "What is wrong"
- **Review**: standard, unchanged.
- **Verify**: the new cases red on `683e3df3`, green after; `tests/smoke.sh --only post_comment,lint_ask`; the full run as before.
- **Open calls**: none
- **Back if**: an existing `post-ask.sh` case turns red under the new pattern; another cause of a posted question on an unmarked card is found.
