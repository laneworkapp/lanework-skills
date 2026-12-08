---
schema: 1
kind: comment
created:  {at: 2026-12-08T18:09:29Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T18:09:29Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** Piped, here-document and `<(...)` input lands byte for byte through every file-taking argument; the gate holes are closed in both locales; nothing blocks, two notes.

- **Stance**: adversarial (the regression wrote input as empty sections with exit 0)
- **Round**: 1
- **Card**: [One frontmatter reader for every script](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced)
- **Branch**: `worktree-agent-a9301234a10d00c12` at `02166243`

**Blocking**: none.

**Notes**

1. `settle-question.sh` and `resolve-ticket.sh`: an empty pipe (`false | ... --ruling /dev/stdin`) still writes an empty `## Ruling` or `## Resolution`, exit 0, card moved. The same at `77d7d67f^`, so not this regression; a separate card could refuse empty input.
2. `tests/smoke.sh` label-escape case: expected values come from `frontmatter.py values`, the module under test; the board validator only checks validity. A run with the validator as the oracle agreed on 18 escape rows.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/e866d9f0-a4dc-404b-a3a3-5978cfa8825b/blob.md).

- **Own run**: 16 file arguments × file, pipe, here-document and `<(...)` land whole and validate; 31 non-UTF-8 rows × `C` and `en_US.UTF-8` refused, tree identical; TERM and HUP mid-read leave no stage; 18 label escapes read as the validator reads them; 7 nested `tags` rows keep their value under `lease.sh stake`. This reproduces the [build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced/cec36ae4-1d25-499c-ab86-9085658abc30).
- **Fail-before**: own run at `dd14bb2e`: `--ruling` from three kinds of pipe lands empty, exit 0; `--record` from each refused exit 2.
- **Seen, unchanged**: `post-comment.sh --attach` from a pipe or `<(...)` is refused, exit 2, "no such file" (a regular file is required).
- **Hypotheses**: 1 of 9 held (note 1, pre-existing).
