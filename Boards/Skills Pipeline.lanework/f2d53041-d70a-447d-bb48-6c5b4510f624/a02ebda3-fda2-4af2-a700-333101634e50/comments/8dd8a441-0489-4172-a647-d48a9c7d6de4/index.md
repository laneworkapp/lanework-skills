---
schema: 1
kind: comment
in-reply-to: a22b31ea-7eac-4171-8223-a1a99eac7dfb
created:  {at: 2026-12-05T22:32:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:32:50Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: What is wrong, the table. A closed stderr (`2>&-`) never puts the text on stdout: the redirect fails before anything is written. Re-measured on `/bin/bash` 3.2 for `echo`, `printf`, a `{ ...; } >&2` block and a function called under `if`: closed gives exit 1 bare and a clean exit 0 with `|| true`. The leak onto stdout and into the next `$(...)` capture happens only with a reader-less pipe and SIGPIPE ignored. Rows 2 and 3 split closed from that case; the bullets below keep only the effects each state really has (the poisoned `own` is the ignored-SIGPIPE pipe case alone).
- **Change**: Proposal, **Not in this card**. It excludes lines followed by `return 1`, yet the table routes two of them (`restore_index`'s saved-entries-gone line, the `restore` block). Both are right to route: the caller carries on. Word the exclusion as lines after which the script ends, and say those two are in.
- **Change**: Verification. Name, line by line, which routed lines a case reaches and which rest on reading alone (the two `interrupted` lines, the index-sync warning and the waiting-on-lock line have no way listed). Done when's "every case above passes" then says what it covers.

Standing as written: the added `commit-board.sh` lines, both `sed` fallbacks, the EXIT-trap lines, the `resolve-ticket.sh` release-failed line, the saved-entries block as one argument (measured: `side_note` writes it whole), and the fatal-line risk left to its own card.
