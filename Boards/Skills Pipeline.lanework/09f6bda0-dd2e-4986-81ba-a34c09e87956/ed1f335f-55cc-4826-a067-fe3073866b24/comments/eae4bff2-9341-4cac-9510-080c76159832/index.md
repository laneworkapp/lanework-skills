---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:15:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:15:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: build the approved card on branch `fix-waiting-spelling`, per counsel's plan 7553a5eb: the waiting and claimed keys are matched in any spelling in the ten places the shape record names.**

- **Scope**: drops at `post-ask.sh`, `settle-question.sh`, `resolve-ticket.sh` (`restamp`), `lease.sh` (`write_card`); readers at `settle-question.sh` (`waiting_comment`), `frontier.sh` (`waiting_set`), `arm-pass.sh` and `lint-waiting-clears.sh` (`has_waiting`), `lease.sh` (`read_claim`), `lint-leases.sh`; the headers and the five docs pages; smoke cases. `lib.sh` gets no more than a comment; no `skills/*/references/` edit.
- **Verify**: red cases in their own commit (lease: `stake` exit 0 with two `claimed` keys), each red on main for the body's stated reason; plain boards byte-identical against main for all eight scripts; `bash -n` on them; the board validator on every written file; the sections `tests/scope.sh main` names on the branch (near-full); the full run is owed on the landing branch. Scratch boards carry a guide at the floor (`mkguide <board> 130`).
- **Where**: worktree `.claude/worktrees/fix-waiting-spelling`, branch `fix-waiting-spelling` off main; adversarial review (opus); never beside 8574ddb0, 5dc35449, 673d28a8, 31d0f1fd, 31843b17, fc347644 or d0c79d2a.
