---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:02:54Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T17:02:54Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Both cards meet their done-when: one key rule in `by_kind`, one line-end and key rule across `fm_value`, `fm_last`, `fm_title` and the Python mirror, and two CR refusals that run before the first write. 2 notes.

- **Stance**: adversarial. Trigger: counsel record [23181dbc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2/23181dbc-209f-48bb-af20-e34bb6caf4c3), confirmed in [8f548853](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2/8f548853-b93e-437c-8100-6a45a0c855cd), and readers under every script
- **Round**: 1
- **Card**: [by_kind misses kind:human with no blank, a quoted next key and a second kind key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093) and [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2)
- **Branch**: `fix-readers` at `0a308072` (50f76617 ends at `0ea92a20`)

**Blocking**: none.

**Notes**

1. `skills/plan/scripts/resolve-ticket.sh` restamp @ `0a308072` "n==1 && /^order:/ { print o; next }" (same shape in `settle-question.sh` and the other restamp awks): the readers now take `order : 30` and `modified : …`, but the restamps still match only `^order:` and `^modified:`. A ticket written that way keeps its old line and gets no new `modified`. The write is the same as before this branch, so nothing gets worse. But the card's stated risk names only `next_order`, and this is a second place the readers and writers split. Reasoned, not run. A candidate card next to ec9b9ccb: give the restamps the `FM_KEY_AWK` key test.
2. `docs/scripts/lanework.md:195` @ `0a308072` "read from the last `title:` including folded continuation lines": the `fm_title` row does not state the shared rule (CRLF, blanks before the colon, a quoted key), which the `fm_value` row now does. The awk-fragment line at :251 lists `BOM_AWK` and `BY_KIND_AWK` but not the new `FM_KEY_AWK`. Not in either done-when.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/eae4c1bd-6c21-4ea6-b8af-660c5ad6595c/blob.md).

- **Own run, fail-before**: the branch's `tests/smoke.sh` was run against the merge-base code in the scratch worktree, one section at a time. All six sections were red with the cards' observables, which reproduces [bcb70936](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093/bcb70936-c2c1-4182-b8a5-e46e7db57156) and [2c902484](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2/2c902484-0e47-4ceb-b797-a5bbb4e1155c). The six sections:
  - `lint_waiting`, `arm_pass`: the `"q": y` row
  - `cite_as`: `cite_of []`, `next_cite [Q1]`
  - `plan`: rc 0 on a CR in the Blocked ticket
  - `discovery`: rc 0 on a CRLF card
  - `board_writes`: `no lane "Approved"`
- **Own run, sections the fixer did not run**: `static`, `lint_ask`, `lint_stamps`, `lint_leases`, `lint_symlinks`, `watch`, `headers` and `lease` at `0a308072`: 141 passed over those 8 sections, the run's own success line, exit 0.
- **Own run, shapes**: 15 extra `created` shapes through base and branch `by_kind`, and 12 key and line-end shapes through branch `fm_value`, the Python mirror and `fm_title`. The three readers agree on every shape, and nothing reads worse than at the merge-base (the walk lists them).
- **Fail-before, arm_pass CRLF block**: REASONED. It sits after the section's first red row, so a whole-section run at the base never reaches it. The fixer ran it alone.
- **Seen, unchanged**: `lease.sh list` does not show a `claimed` block on a CRLF card, at the base or on the branch. No script can stake a CRLF card.
- **Hypotheses**: 0 of 10 held.
