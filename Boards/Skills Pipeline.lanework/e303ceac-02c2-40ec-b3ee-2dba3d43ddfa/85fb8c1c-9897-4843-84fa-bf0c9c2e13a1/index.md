---
schema: 1
kind: card
title: "The committed board validator has no ask rules, so the merge test cannot fail on ask shape"
order: 188416
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T06:07:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T00:55:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The Skills Pipeline board's committed validator, healer and guide are the versions the skills target, and the merge test proves its validator has the `ask` rules before it relies on it.

## What is wrong

`tests/merge-case.sh` runs the board's validator (`VAL` is `Boards/Skills Pipeline.lanework`) in `validate_board` after the base, each side and the merge, and in the rebase control, and copies the board's `.schema` and `CLAUDE.md` into its scratch board. What it reads depends on the checkout:

| copy | `lanework-validate.py` | `lanework-heal.py` | guide |
|---|---|---|---|
| committed (`HEAD`; a clean checkout, the CI runner) | v5, no `ask-` rule | v9 | v114 |
| working tree (the app has since rewritten it) | v6, 16 `ask-` references | v10 | v130 |

Checked by counting `ask-` in each copy and reading the stamp lines. So a local run uses v6 and CI uses v5: the merge case's "the merged board validates" check can catch a malformed `ask` locally and cannot in CI. The skills are stamped for guide v130 and heal v10 (`CLAUDE.md` of this repo), so the committed board also lags those stamps; the side-by-side heal cases need a board healer at v10 and are skipped on a v9 checkout.

The card's other claims hold: the merge keeps one side's `ask` byte for byte, so the gap is the instrument's. One correction: the other `.schema` JSON files of this board (`common.json`, `comment.json`) are unchanged and carry no `ask` definition; the validator's rules are in Python. The working-tree changes to commit are `.schema/HEAL.md`, `.schema/bin/lanework-heal.py`, `.schema/bin/lanework-validate.py`, `CLAUDE.md`, `AGENTS.md` and `.gitignore`. (`git status` also shows other boards under `Boards/` rewritten by the app; those are not part of this card.)

Repro for the gap, on a scratch copy of the repo at `HEAD` (`git worktree` or `git archive`, never the checkout): copy `tests/fixtures/ask-vectors/reject/for-a-number.md` in as a comment of a throwaway board, run the committed validator on it: it ends `failures    0`. The working-tree validator reports `ask-for-invalid` and fails.

## Proposal

- Commit the six files above as their own board commit, plain message, the way the earlier app-updated catalog was committed. App-written, so no content is edited by hand. Nothing under `skills/` changes.
- Add a probe to `tests/merge-case.sh`, once, in `merge` mode only (so not eighteen times), right after the base validates: write a copy of the base board with one comment carrying the reject vector's `ask` (a numeric `for`), run the same validator command, and require a non-zero result with an `ask-for-invalid` line. A validator without the rules fails the probe, which is the instrument check the card wants and it holds for any future stale copy.

## Files

- `Boards/Skills Pipeline.lanework/.schema/HEAL.md`, `.schema/bin/lanework-heal.py`, `.schema/bin/lanework-validate.py`, `CLAUDE.md`, `AGENTS.md`, `.gitignore`: committed as they are in the working tree; no edit.
- `tests/merge-case.sh`: the probe after the first `validate_board` call. It reads `tests/fixtures/ask-vectors/reject/for-a-number.md`; no new fixture.

## Verification

- Fail-before: in a scratch copy at `HEAD`, with the probe added, `tests/merge-case.sh <dir> merge` stops at the probe (v5 has no `ask-` rule). Pass-after: with the six files committed, the same run passes.
- A control for the probe itself: point `VAL` at a scratch board whose validator is the v5 text, and see it fail; point it at v6 and see it pass.
- `tests/smoke.sh --only merge` and `--only versions` pass on the committed state (a clean checkout after the commit; `git status` shows nothing left under this board's `.schema`).

## Done when

- `git show HEAD:<board>/.schema/bin/lanework-validate.py` carries the `ask-` rules, and the guide, healer and validator at `HEAD` are v130, v10 and v6.
- `tests/merge-case.sh` fails when the validator it copies has no `ask` rules, and passes with the committed one.

## Risks

- The commit is app output: committed, it can differ from what the app writes next time it opens the board, and it will be rewritten again. A later app update repeats the same commit; the probe makes a stale copy visible.
- On a CI run the heal side-by-side cases now run for the first time on the runner; they already pass locally on the same bytes.
- The other boards' `.schema` rewrites in the working tree are not touched here; commit them separately, or leave them.

## Recommendation

Build: the commit closes a real local-versus-CI difference at no code cost, and the probe keeps the merge test's validation step honest; the one open call, the guides, is ruled below.

## Open calls

- ~~**Whether the two app-written guides are committed with the tools.** Options: *A*: commit the validator, healer, catalog and ignore file, and leave both guides out. *B*: commit all six files, guides included.~~ **ruled 2026-12-04: B. All six files are committed, guides included, after a check that neither guide carries a home path.**

## Source

A note from the review of [The board merge drops one side's ask without a trace](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f).
