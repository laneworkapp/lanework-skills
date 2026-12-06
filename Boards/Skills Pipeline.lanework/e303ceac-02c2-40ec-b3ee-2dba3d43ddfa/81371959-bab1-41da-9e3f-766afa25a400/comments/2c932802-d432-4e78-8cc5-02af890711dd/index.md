---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:55:14Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:55:14Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: moot on main; close without a build**

- **Approach**:
  - **The guide floor took the case away.** `post-ask.sh` calls `guide_floor` right after its not-a-board check, before it reads the body file. A board below guide v130 is refused whole.
  - **Run on a throwaway board, main `4cbe68b5`, a Latin-1 byte in the `--body` file.** Guide v104: exit 1, the floor's line, in `en_US.UTF-8` and in `C` (2 of 2). No guide files: exit 1, the same. Guide v131: exit 1, `not-utf8` from the lint, both locales (2 of 2). After all five runs the card folder holds `index.md` alone, with no comment and one unchanged `waiting`.
  - **The card's done-when is met as written**: a bad byte in the body file on a pre-v130 board is refused with exit 1 and no comment, in both locales.
  - **What is left is another card's.** On a current board the refusal comes from the lint and does not name the caller's file. [The body-file card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0), approved, puts `utf8_free` on `post-ask.sh --body` with the guard's note. That is this card's scope line, already there.
  - **Close**: a closing record that names the floor and the runs above, then Done. No code, no docs row.
- **Not**:
  - Not a build of the `utf8_free` line here. It would be the same line twice, on a card whose case no longer exists.
  - Not folded into [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24). Different defect: bytes, not a key's spelling.
- **Split and order**: no worker.
- **Tier**: none; the session closes it.
- **Review**: none; nothing changes.
- **Verify**: the runs above. A new smoke case is not owed: the `guide_floor` section holds the floor.
- **Open calls**: none
- **Back if**:
  - a path through `post-ask.sh` is found that reads the body file before `guide_floor`
  - [the body-file card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) is closed or reshaped without `post-ask.sh --body`
