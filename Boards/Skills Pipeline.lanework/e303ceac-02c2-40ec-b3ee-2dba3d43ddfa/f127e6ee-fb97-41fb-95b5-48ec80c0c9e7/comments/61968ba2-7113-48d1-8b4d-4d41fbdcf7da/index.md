---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:58:34Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:58:34Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The sum bound removes the false fail, still fails a key on neither side and an over-count, and a failed read is named; one note.

- **Stance**: adversarial: the kindless-label card loosens a guard on merged data, and its counsel record asks for it
- **Round**: 1
- **Card**: [The merge fails a board when each side adds a different kindless label to one card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7)
- **Branch**: `fix-merge` at `e1185669` (this card's commit `e1185669`)

**Blocking**: none.

**Notes**

1. `skills/merge/scripts/lanework-merge.py:1684 @ e1185669` "have[k] > sum(s[k] for s in sides)": the accepted limit is wider than the card's Risks states. Slack is per key (document plus retired-key text, index as N), not per entry, so every entry both sides share lends slack to any other entry of that key: base `[x]`, ours `[x, c]`, theirs `[x]` bounds at 2+1 = 3, and a faulty `[x, c, c]` passes, though only one side holds `c`. Reasoned, not run. The label merge's own dedupe still guards it, and no shipped doc claims the narrower limit, so nothing to fix in the diff; the lead may want the card's Risks line to say "any entry, up to the count both sides share". A whole duplicated card (lane and trash dropped from the key) also passes the count now, and is caught instead by the validator's `duplicate-identity` failure on boards whose copy has it.

**Checked**: all nine items walked; 2 depart from a clean pass. [The walk](attachments/eee3bd1c-6379-4f94-9eb5-d7618e972426/blob.md).

- **Own run**: fail-before at the merge-base, with the branch's `tests/merge-case.sh`: `merge` mode red on `ask removed: ...` (the comment read `kept the later ask`), `retired` mode red on `adds: merge-board.sh exit 1`. `tests/smoke.sh --only merge` on the branch: `smoke: 20 passed (sections: merge)`, reproduced. `check-sizes.sh` 67 rows, 0 wrong; `check-refs.sh` 321 references, 0 missing.
- **Fail-before**: the `retired` mode stops at its first failure, so only `adds` was seen red here; `replace` and the unread sub-cases are the fixer's runs alone ([the record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7/67554258-8284-4332-bbdd-0873335eaf78)). The probe's three stub runs are the fixer's only ([the record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6027b588-8db4-477d-a68d-27b772f6cf7d/6b4f6794-17c8-4622-9f2c-762512f2c7c2)).
- **Read order**: the fixer reports came in the same read as the card bodies, so the hypotheses were written after seeing them, but before any run of my own.
- **Seen, unchanged**: a cherry-pick has no retired-key case of its own (same code path as a merge); the silent no-such-board side has no case (the body).
- **Hypotheses**: 1 of 7 held (the Note on the sum's slack).
