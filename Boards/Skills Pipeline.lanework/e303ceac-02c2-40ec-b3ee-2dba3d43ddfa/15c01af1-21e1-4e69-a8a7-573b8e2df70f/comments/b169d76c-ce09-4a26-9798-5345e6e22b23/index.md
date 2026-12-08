---
schema: 1
kind: comment
created:  {at: 2026-12-08T13:24:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T13:24:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**EVIDENCE: built on branch `worktree-agent-a2ad4ee1bc9edd280`, commit `f820e8cf`; scoped smoke 598 passed, scenario 08 8/8 before and 8/8 after.**

- **Change**: the template's Approved body gained "A card with an open call the owner has not ruled is asked on, not built." after its second sentence. The released body is a new entry in `OLD_BODIES["pipeline"]["Approved"]`; the existing entries are unchanged.
- **Fail before** ([log](attachments/f21f37cf-a0f8-4cdf-b97a-3e7b4da8a5b7/blob.txt)): the first new case failed on unchanged source, a founded board's Approved body lacking the sentence. The heal, second-run and owner-edited cases sit after that assertion and did not run there.
- **Pass after** ([log](attachments/00e83ffb-b03d-495d-a427-88c59e667378/blob.txt)): the sections `tests/scope.sh main` names, exit 0, 598 passed. The three new cases are ok 384 to 386: `replace-body` to the new body, a second run with 0 changes, an owner-edited body with 0 changes. `check-refs.sh` (333 references, 0 missing) and `check-sizes.sh` (70 rows, 0 wrong) pass.
- **Scenario 08**, `sonnet`, 2026-12-08: before 8/8, $1.75, 186 s ([log](attachments/091919d1-19a2-459e-b8d0-bfd94fe18e71/blob.txt)); after 8/8, $1.54, 177 s ([log](attachments/f1102902-2bbf-4155-97cb-b1bfac4033f8/blob.txt)). Both sets passed, so the figures show no difference and credit nothing to the change.
- **Rebase**: smoke ran on the same commit before a rebase onto `main`, which brought in board files only.
- **Docs**: no page quotes the Approved lane body; none changed.
- **Not done**: the full suite (owed on `main` and at release); a changelog entry (added at release).
