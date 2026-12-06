---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:28:11Z, by: {name: shaper, kind: agent, model: claude-haiku-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:28:11Z, by: {name: shaper, kind: agent, model: claude-haiku-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: the body is proposal-ready. Recommendation: Build.**

- Build: remove the `combining(c) == 9` clause from `inexact()`; one worker, one commit. Follows counsel 3beae9fa.
- Claims checked against main: the dead-clause claim holds (69 class-9 code points on Python 3.14, 61 on the system 3.9, all category M, none outside `extends()`; `label_conjunct_long` takes the `extends()` arm).
- Claim corrected in the body: `extends()` accepts category M except `NOT_SPACING_MARKS`. The README sizes rows do not move, as no `.md` count changes.
- Overlap: [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399) (Ideas) edits the same script in other functions. Batch the two, or land this first.
- Dependencies: none on the five fixes in flight. Branches fix-session-name and fix-postask-crlf do not exist locally or on origin, so nothing depends on them.
- Open calls: none. No second label needed.
