---
schema: 1
kind: comment
created:  {at: 2026-12-05T19:55:00Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T19:55:00Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: smoke runs one at a time, a card runs only the sections `tests/scope.sh` names, and the hosted workflow skips board-only pushes, merged to main as `2be4f99c` (reviewed as `6f77bde5`).**

- **Evidence**: [the workflow and rebase build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/074495b2-bcc5-4966-ac1b-a92fa61f2b82), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/fc325844-6746-4cc9-83a8-7036f9b7ea7f)
- **Since the verdict**: rebased over one board commit, no difference outside the board. The timed full run at `6f77bde5` exited 0 with 610 passed in 90 minutes, load 10 at the start and 37 at the end. `tests/scope.sh --check` exits 0 on the merged tree.
- **Accepted**: a newer push to `main` also cancels the run before it, so a failure can show up hours late on a busy day.
- **Follow-ups**: [the braces section is most of the full run](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858)
- **Not verified**: the changed workflow on the hosted runner. No changelog entry yet; it is written at release.
- **Attached**: [the timed run](attachments/13a9581d-7a0f-4a1d-b213-1d8069cd98be/blob.log): a clock time on every line, temporary paths removed.
