---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:49:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:49:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the earlier title is written under this merge's own heading whenever this merge lost one; a heading already in the body never decides**

- **Approach**: in `merge_doc`, the last guard tests the body's text for `## Merged from the earlier edit`. It is there to avoid a second heading from the same merge. Replace the text test with what this call wrote. A body that holds a heading from an earlier merge then gains a new section, with its own stamp and the earlier title. The conflict branch already appends that way, so the two paths agree.
- **Not**:
  - Not a stop or a loss line: a lane or board has no thread, and the title goes inline (ruling A in the code).
  - Not one merged section for old and new headings: each merge keeps its own stamp.
  - Not a second mechanism beside [the merge loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622): its board `config` lines go under the same heading. The title joins whatever that card builds for them.
- **Split and order**: one worker, together with [the added-on-both-sides card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cfec8b23-3bd2-4a37-932a-47f07824dd96): one landing branch, two commits, one run. After the merge loss card, never beside it: same function. That card waits on [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) and [the restamp card for the Python scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711). None of the five fixes in build is needed; four edit `tests/smoke.sh`, so branch from main after them. Files: `skills/merge/scripts/lanework-merge.py`, `tests/smoke.sh` (`sec_merge`); `merge/references/rules.md` and `docs/scripts/merge.md` only if their title row says otherwise.
- **Tier**: sonnet to shape (short), sonnet to build
- **Review**: standard. Adversarial if the diff changes when the driver stops.
- **Verify**: red first, lane and board each, title changed on both sides, body already holding a heading: bodies equal; one side's body changed; both changed with a clean merge. The earlier title is in the merged body under a new heading, exit 0, the validator passes. Pins, green before and after: no earlier heading; a body conflict writes one heading, not two.
- **Open calls**: none
- **Back if**: the merge loss card lands a different inline path for a board; a body is found where the new section is read as part of the earlier one.
