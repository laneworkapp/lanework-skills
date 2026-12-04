---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:24:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:24:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan and evidence: trailing comment on a lane title or order, outside-the-set line** (built with [b0fea4ff](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) on branch `card/heal`, commit 2af2e307 plus a README word-count commit)

- Plan: `Document.title()` takes a quoted value up to its closing quote (only blanks and a `#` comment may follow), a plain value is cut at the first `#` after a blank; `order()` accepts a trailing comment. `find_changes` prints `lanes outside the set, left as written: <titles>` after `lane set:`, one line, info only (not in the digest). `descriptors.md` § Match names it.
- Decision: the info line lists titles as the board spells them, in lane order.
- Smoke: new case in `lane_actors`: `title: "Proposed"   # gate`, `title: Proposed # gate`, `order: N # x` each give `lane Proposed: fill-body`, the title or order line is byte-identical after `--apply`, board validates; a board with a `Rejected` lane gets the info line and that file is unchanged; a board with no extra lane gets no such line.
- FAIL-BEFORE (merge-base 550aedc4, dry run on a founded board with the quoted-comment title and empty body): `lane set: pipeline` / `0 changes in 0 files` (raw in scratchpad build/heal/old-case2.txt). Same run on the fix: `lane Proposed: fill-body`, 1 change.
- PASS-AFTER: `smoke: 26 passed (sections: lane_actors)`; scoped run of six sections: 68 passed; check-refs 0 missing; check-sizes 0 wrong (README heal rows moved 586 to 594 and 897 to 905).
