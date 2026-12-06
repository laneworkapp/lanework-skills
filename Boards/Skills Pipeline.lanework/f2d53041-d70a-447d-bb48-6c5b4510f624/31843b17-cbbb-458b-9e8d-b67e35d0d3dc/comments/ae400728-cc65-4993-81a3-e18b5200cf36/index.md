---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:32:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:32:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: one new check, `tests/check-docs.sh`, holds what a machine can read in `docs/` (coverage, links, flags); seven header and reference lines are corrected; the `file-record.sh` gap leaves as its own card**

- **Approach**: the body is rewritten around what is left, and retitled to match. Three parts.
  1. `tests/check-docs.sh`, run where `check-refs.sh` runs. It fails when: a script under `skills/*/scripts/` has no `## ` heading in `docs/scripts/<skill>.md` or no index row; a heading or row names a script that is gone; a skill has no `docs/skills/<name>.md`; the stated script and skill counts are wrong; a relative link or anchor under `docs/` is broken; a flag in a script's usage is missing from its docs section; a flag in the section's usage block or Inputs table is not in the script. Flags are in because the layout row in the repo `CLAUDE.md` names them and they are the one part of a page a machine can compare; a trial over all 36 scripts is clean today ([detail](attachments/cd58b1dc-4143-4ebc-8a3a-1c9b1a6444c2/blob.md)).
  2. `tests/scope.sh` adds a stderr note for each changed script whose `docs/scripts/<skill>.md` the branch left alone. Behavior prose is what no check reads; the note reaches the fixer at the moment the run is chosen.
  3. Header and reference text: items 1, 3, 5, 6, 7, 9 of the attached table. Items 2 and 4 are already right on main.
- **Not**: no exit-code comparison between header and page: headers word their codes in several shapes, and a check would force rewording 36 headers for the docs' sake. No failing check on "script changed, page did not": most fixes change no page. The scope note never alters the printed line or the exit code. Item 8 is a new refusal in a discovery script with its own smoke case: an Issues card, not a fold. Nothing in [Script headers disagree](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77afdf22-0c32-4189-996b-987ceee15aa1) is reopened; its usage guard stays as it is.
- **Split and order**: one worker, one branch. Built after [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50), [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc), [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) and [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) are on main: between them they edit `post-ask.sh`, `frontier.sh`, `file-question.sh` and `found-board.sh`. Each header is re-read on the merged file, and the docs sections of every script those four changed are re-read once against it. `mapping.md`, `migrate-asks.py` and part 1 wait on nothing.
- **Tier**: sonnet.
- **Review**: standard.
- **Verify**: on scratch copies, as `check-sizes.sh` is tested: a clean copy passes; a copy with one script heading removed, one with a flag added to a script's usage, one with a broken anchor each fail, naming the fault. `tests/scope.sh --check` stays clean with the new file and the `docs/*` row mapped. The scope note prints for a branch that changes a script alone and not for one that changes its page too.
- **Open calls**: none
- **Back if**: the flags comparison needs a docs page or a header reworded beyond one line to pass; the note cannot be added without changing what `scope.sh` prints on stdout or returns; one of the four fixes rewrites a header line named in the table so the item no longer reads as listed.
