---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:15:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:15:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**START: build the approved card on branch `fix-restamp-quoted`, per counsel's plan 8fc738cc: the two Python restamps and the later-stamp read understand a quoted or spaced `modified` key.**

- **Scope**: `skills/merge/scripts/lanework-merge.py` (`split_doc`, `fm_get`, `restamp`, `render`, `later`), `skills/heal/scripts/heal-descriptors.py`, the `merge/references/rules.md` line, `docs/scripts/merge.md`, `docs/scripts/heal.md`, `tests/smoke.sh` (`sec_merge`, `sec_heal_descriptors`) and optionally `tests/merge-case.sh`, plus the `README.md` § Sizes recount. A leading comment and a `"#":` key both come through a merge as written. No shared module, no `77e02bc4` or `952c9e79` territory.
- **Verify**: red cases in their own commit, each seen red on today's main; then the sections `tests/scope.sh main` names on the branch; `tests/check-sizes.sh` and `tests/check-refs.sh`; the full run is owed on the landing branch.
- **Where**: worktree `.claude/worktrees/fix-restamp-quoted`, branch `fix-restamp-quoted` off main; adversarial review (opus); never beside 77e02bc4 or 952c9e79.
