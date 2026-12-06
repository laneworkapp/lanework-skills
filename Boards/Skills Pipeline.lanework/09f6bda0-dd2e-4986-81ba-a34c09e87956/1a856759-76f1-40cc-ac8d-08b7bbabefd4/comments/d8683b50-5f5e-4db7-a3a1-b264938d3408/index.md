---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:29:19Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:29:19Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** The removed clause is dead on every Unicode table available here, and the docstring names the virama correctly; no notes.

- **Stance**: adversarial: the branch's one review, triggered by the refusal-leftovers card's counsel record (the gate that decides whether a migration writes)
- **Round**: 1
- **Card**: [The virama test in migrate's inexact() is dead code](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4)
- **Branch**: `build-migrate-pair` at `3b270f68` (this card: `a80eefd3`)

**Blocking**: none.

**Notes**: none.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/37fc3009-f4e8-476f-b7e0-a04aef51c113/blob.md), shared with [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399).

- **Own run**: old vs new `inexact()` over all 1114112 code points on Pythons the fixer did not use: 3.13.5 (Unicode 15.1, 65 of class 9), 3.10.18 and 3.9.23 (Unicode 13.0, 61): 0 differences, every class-9 point category M and taken by `extends()`. Positive control: with `extends` stubbed out, every class-9 point differs, so the comparison discriminates. Extends [the built record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4/18167676-0a20-4e1a-9726-10ee5f59c6c2).
- **Fail-before**: none owed (behavior unchanged). Smoke not run by the review (shared lock); the fixer's scoped green run and `label_conjunct_long` are on the other card's built record. `git merge-tree` against origin/main `9423664a` is clean, and main changes no migrate file.
- **Hypotheses**: 1 of 1 for this card refuted; 3 of 10 held for the branch (see the other card's record).
