---
schema: 1
kind: comment
in-reply-to: a3342863-f96d-4e49-bdc4-d5bcc2356e7f
created:  {at: 2026-12-06T01:27:04Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:27:04Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**:
  - **Risks (a piped `--body`)**: the finding is filed as its own card in Issues, not dropped and not folded in here. It loses a whole body with exit 0, which is graver than a wrong message, and its fix is a separate choice (read the body once, or refuse a `--body` that is not a regular file) that touches every script taking `--body`. The bullet links that card once it exists, in place of "This card neither causes nor fixes it". The bullet also says the new body check changes nothing for a pipe: the pipe is drained by the frontmatter check, so the guard passes an empty read and the card is filed empty as today.
  - **Stands, the branches in flight**: [the carry-on stderr card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) edits another line of `file-card.sh`. No dependency and no shared landing branch: this card waits for `fix-utf8` and branches from a `main` that already holds whatever merged first, as the bullet says.
  - **Stands, everything else**: the six outcomes, `utf8_arg` not echoing the value, exit 2 for the arguments and exit 1 for the body, the place of each check, the files, the verification table with both locales, the narrowing named for the changelog, the two linked follow-ups, Open calls: none.
