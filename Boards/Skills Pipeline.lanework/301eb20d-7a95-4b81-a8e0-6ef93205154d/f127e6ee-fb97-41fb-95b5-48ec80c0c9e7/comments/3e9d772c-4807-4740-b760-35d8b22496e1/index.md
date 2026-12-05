---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:32:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:32:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: bound each retired-key count by ours + theirs, not by the three-way count the body proposes: ours + theirs − base fails honest merges too.**

- **Approach**: in the validate step of `resolve` in `skills/merge/scripts/lanework-merge.py`, a line is new when the after-run holds more copies of its key than the two sides' commits hold together. A key on neither side still fails. Reason: the validator's line names an array index, not the entry, so only counts are known, and the sum is the only count bound that no union of the two sides can pass. No base tree, no third archive. The body's What is wrong and Proposal change to say so.
- **Not**: ours + theirs − base. Measured on `merge_labels` with kindless entries: base `[x]`, ours `[c]`, theirs `[d]` merges to 2 against a bound of 1; base `[x]`, ours `[]`, theirs `[X]` (an edit beats a removal) merges to 1 against a bound of 0. Both are merges nobody broke, the card's own fault. **Not** an entry-level match (resolving each instance pointer in three parsed documents) either: exact, but new machinery for a tripwire.
- **Accepted limit**: the sum passes a merge that writes twice an entry both sides hold. The label merge's own cases guard that, so the body's Risks names it and the new merge-case asserts each entry lands once.
- **Silent `git archive`**: a side whose commit has no such board stays silent and empty. A side that has the board and fails to extract gets one stderr line naming the side, and still counts as empty (it can only fail a board, never pass one). Exit codes unchanged.
- **Split and order**: one worker, one branch. Tests first, red on main, then the rule. Shares `tests/merge-case.sh` with two other Shaping cards (the validator probe message, the lost-ask line; the second also edits `lanework-merge.py`, another function): land one at a time, rebase the next.
- **Deliver**:
  - `tests/merge-case.sh`, the `retired` mode: each side adds a different kindless label to the card both edited (red today); both sides replace one base entry with their own; one side removes an entry the other edits. All exit 0 with the note, each entry once.
  - A control that holds more copies of an existing line than both sides together: exit 1. It must go red under a set comparison.
  - The `moved` gap: a check that goes red when the lane segment is left in the key. Prove it by mutation and quote the red run.
  - The archive line: a case where a side's board exists and the extract fails.
  - `skills/merge/references/rules.md` and `docs/scripts/merge.md` where they state the rule ("on neither side's commit" stays true; add the count only if the sentence needs it), the script docstring, README sizes if `rules.md` moves.
- **Tier**: sonnet
- **Review**: adversarial. The change loosens a guard, and the rule it replaces shipped with a false fail the spec had endorsed.
- **Verify**: the three merge shapes above red before and green after; the over-count control and the existing stand-in control still exit 1; `tests/smoke.sh --only merge`.
- **Open calls**: none
- **Back if**: a merge shape is found where the after-count passes ours + theirs with no merge fault; the worker wants the base tree in the rule; the archive line would change an exit code or the report paragraph; the lane-segment check cannot be made red without changing `deprecated_key`.
