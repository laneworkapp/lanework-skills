---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:54:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:54:55Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**COUNSEL: not yet: it branches from `main` after three builds have merged, `fix-restamp`, `fix-side-note` and `build-piped-body`; the last is new to this card and rewrites the lines `--check` shares with a post.**

Build stage. Follows [the second shape record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495/5329bc0a-c8db-48a3-ad75-4ca0c57f5ab7), which stands. Read from `main` and the worktrees; nothing run.

- **Approach**: the body as written, with three points fixed:
  - `--check` skips only the same-second test, then exits before the lease check. It keeps each refusal's own exit code (1 or 2). `start-card.sh` turns any refusal into exit 1.
  - A pass prints nothing, lint warnings included. The real post prints them.
  - No sixth refusal found by reading `move-card.sh` and `post-comment.sh` on `main`.
- **Not**: starting now and rebasing. [The piped-body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) changes how `post-comment.sh` reads `--body`, and [the stderr lines card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) changes its warning lines. Both sit in the stretch the check runs.
- **Split and order**: one worker, tests first and red.
  - Never in parallel with [the lease card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) or [the body-file card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0): `start-card.sh`, `post-comment.sh`, § Lease. The body-file card adds a refusal of a START that is not UTF-8. Whichever lands second adds the case that such a START is refused before the stake.
  - `README.md` sizes for `writes.md`: after [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) and part 1 of [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534), recounted.
  - `fix-utf8`, `fix-label-read` and [the Add Context card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ea72a215-5f34-4e63-9ad6-fc0bb67786c4) edit other rows of `docs/scripts/work.md`. No wait.
- **Tier**: sonnet
- **Review**: adversarial, unchanged.
- **Verify**: the body's cases and the three of the second record, plus:
  - `--check` on a body piped in gives the verdict of a real post of it;
  - a refused START with an `attach:` link: `start-card.sh` exits 1, `post-comment.sh --check` alone exits 2.
- **Open calls**: none
- **Back if**: the four lines of the second record, and:
  - a merged build has moved a refusal of `post-comment.sh` past the lease check
  - the piped-body change makes a second read of the START file lose it
