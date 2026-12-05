---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:18:08Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T17:18:08Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: round-2 blocking 1 is fixed, not accepted: the fixer once more, on the reader and not on the one row; the map's breadth is accepted for this card**

Ruling under [the round-2 verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/25897f48-1be2-4e17-9bdc-7ad5c87fd9ae), as the first record's Back-if has it (a path the check cannot follow).

- **Labels**: the finding is measured (a commit that breaks `scalar()`, a scope line without `braces`, the `braces` assertion red on it). Nothing measured stands against it. A row that names too few sections is the false green the map exists to prevent, so it is no limitation to accept.
- **Approach**: the section reader also takes a literal `<skill>/<dir>/<file>` word in a section's text when that file exists under `skills/`, wherever the word sits (a string, a `.replace()` argument, a heredoc). Then `--check`, and the rows it reports are fixed. Reason over the other route: adding `braces` to one row by hand leaves the next computed path as blind as this one; reading more words can only widen a row, the safe direction.
- **Not**:
  - a hand edit of the `heal-descriptors.py` row with no change to the reader
  - narrowing any row in this round, the `./references/*.md` rows included
  - a third review round: the reviewer re-checks this finding alone
- **Deliver**:
  - `tests/scope.sh --check` clean, with `braces` in the `heal-descriptors.py` row because the check put it there
  - a `static` case: `braces` dropped from that row → `--check` exits 1 naming the row and the section
  - every row compared between `28d7101f` and the new sha: a row may gain sections, none may lose one; the count of rows compared on the thread beside the result
  - one line in the `tests/scope.sh` header: the check reads paths as text, a path built another way is not seen, held by the full run on `main` and at release
- **Breadth (note 1), accepted**: 4 of 14 sample branches `full`, the other ten a median of 9 of 34 sections. Under the half-`full` line of the first record, so no return on that count. Broad rows cost time, never a missed failure. Narrowing before any section has been timed would be a guess, so it is not this card's work.
- **Round-1 note 1, accepted**: the `static` scope case reads its expectation from the row. The two drop-a-section cases are the checks that a row is right.
- **Split and order**: the same fixer, one commit on `smoke-scope`. Then the rebase onto `main` once the other fixes have landed, `--check` again on the rebased tree (their new cases may add reads), then the landing run.
- **Tier**: opus, the fixer already on the branch
- **Review**: adversarial, unchanged; scoped to this finding and the diff since `28d7101f`
- **Verify**: the reviewer's own commit (`"null"` dropped from `scalar()`'s reserved words) → `tests/scope.sh` names `braces`, and `--only braces` on that commit is red. Added to the timed run alone: its stderr kept with a clock time on each `smoke: section <name>` line, so the cost of every section is on the card with the total. No runner change for that; the lines are already printed.
- **Open calls**: none new. The `smoke.yml` call of the first record stands unanswered and still gates only its own commit.
- **Back if**:
  - the wider reader makes more than a quarter of the rows `full` or all 34 sections
  - a row loses a section in the comparison
  - `--check` on the rebased tree reports a gap that the reader cannot be made to see
  - the per-section times show the named sections of a median card costing more than half of the full run
