---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:30:34Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:30:34Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: the body follows counsel's order fix, but two of the counsel record's "Back if" conditions are met, so it goes back to counsel before a build.**

- **Back if, third refusal**: three more refusals are knowable before the stake: a folder of the card's id in the working lane, a source lane with no `kind: lane`, and a START `attach:` link with no file.
- **Back if, refuses what starts today**: a card with `modified: [1, 2]` fails the validator as read yet starts, because the stake overwrites the line. Proposed: refuse it.
- **Proposed beyond the record**: `post-comment.sh --check` for the START verdict, so the attach parser is not copied. Mirror the two `move-card.sh` tests as one line each.
- **Corrections to the record**: an `Options:` line over a plain list starts; the refusal needs two `- Label: text` lines. "Differs in `modified` alone" holds only for a card already in compact form. A record refused after the move leaves `order` at its old value.
- **Corrections to the old body**: the pre-check is the fix, not optional, and the validator alone covers one of five refusals.
- **Order**: now also after the stderr lines card, if `--check` stands. The five branches in flight change neither refusal; nothing here depends on their behaviour.
- **Evidence**: nine inputs on throwaway boards; no smoke run.
- **Attached**: [the repro table](attachments/edf257b8-1f54-4d96-b846-64f4eadf134a/blob.md).
