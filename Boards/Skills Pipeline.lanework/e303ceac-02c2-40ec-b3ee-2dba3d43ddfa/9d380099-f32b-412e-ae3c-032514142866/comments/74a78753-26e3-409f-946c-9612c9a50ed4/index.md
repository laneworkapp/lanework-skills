---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:12:16Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:12:16Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Delta review of `db055ef2..d098be72`, round 3: a single comment-line rewording that clears the `versions` smoke failure and changes no behavior; 1 note.

- **Stance**: standard, delta only
- **Round**: 3 (delta `db055ef2..d098be72`; the earlier verdict [fe1187f5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866/fe1187f5-4648-4190-a194-1a435de1b96e) approved through `db055ef2`)
- **Card**: [A guide with no readable number, or unreadable guide files, reads as current](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866)
- **Branch**: `card/guide-gate` at `d098be72`

**Blocking**: none.

**Notes**

1. `skills/work/scripts/post-ask.sh:10 @ d098be72` "release 0.12.0": every other place under `skills/` names that release `v0.12.0` (`post-ask.sh` lines 12, 78, 80, 82, 105; `lint-ask.sh`; `discovery/scripts/file-question.sh:84`). The variant is forced here, because line 10 also says `guide_gate` with no full stop before the version, and it is still unambiguous (CHANGELOG has `Version 0.12.0`). Nothing to do unless someone later wants one spelling everywhere.

**Checked**

- **Correctness vs done-when**: `git diff db055ef2 d098be72` is 1 file, 1 insertion, 1 deletion: line 10 of `skills/work/scripts/post-ask.sh`, a `#` comment, `as v0.12.0` -> `as release 0.12.0`. Nothing else changed. The wording is true: the below-the-gate branch (line 78 on, line 105's checks) does check the body as release 0.12.0 did.
- **Project conduct**: the guide-version stamp still lives only in the repo's CLAUDE.md; no skill text names a guide version.
- **Both paths**: n/a, comment only.
- **Fail-before**: OWN RUN agreed. The `names_guide_version` regex copied from `tests/smoke.sh @ d098be72`, run on `git archive` extracts of `skills/` in a temp dir: at `db055ef2` it flags `skills/work/scripts/post-ask.sh`, and at `d098be72` it flags nothing. That matches the fixer's record [64e0d230](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866/64e0d230-14c2-4dd9-8c09-a2a25db45bac).
  - The other `v0.12.0` lines (`post-ask.sh` 12, 78, 80, 82, 105) do not match, because none of them says "guide" before the version without a full stop between.
  - `bash -n` on the archived `post-ask.sh` at `d098be72`: clean.
- **Test adequacy**: no test change is needed; the existing `versions` section is the check that caught it.
- **Blast radius**: expected one comment line; got one comment line.
- **Population**: whole `skills/` tree at `d098be72` scanned: 0 files flagged.
