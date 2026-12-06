---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:42:08Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:42:08Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build stage: build now beside the five fixes, on one branch with the virama card; adversarial review; the pair waits on no other branch to land.**

- **Approach**: one worktree off main for this card and [The virama test in migrate's inexact() is dead code](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4). Nothing here waits on [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91), [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) or [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc).
  - Read at main 8197922a: no worktree has a change under `skills/migrate/`, and every `tests/smoke.sh` hunk of theirs sits outside `sec_migrate`. Four of them will edit `lib.sh`; by their Files sections none edits `guide_version`, `guide_gate` or `key_only_asks`.
  - The broken `lib.sh` copies of the new cases are cut from the live `lib.sh` at run time, by function name. A saved copy or a line number breaks when a `lib.sh` fix lands.
  - The new cases stay inside `sec_migrate`. A helper outside it turns the scoped run into `full`.
- **Not**: not `--only migrate` alone. The run is the line `tests/scope.sh main` prints for the committed branch; the map row of `migrate-asks.py` names `label_kinds`, `migrate` and `usage_guard`. One run for both cards.
- **Split and order**: the virama commit first, then this card's: cases red, then the fix.
  - Landing: the branch that is green first lands first. This pair waits on none of the five and none waits on it.
  - Each of the five owes a full run (`lib.sh` or `heal-board.py`), so migrate is covered again after this lands. If one of them lands first, merge main and rerun the scoped line before landing.
  - Either side of [Move the skills to guide v131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad).
- **Tier**: sonnet, one worker for both cards.
- **Review**: adversarial, one reviewer for the branch. Trigger: the diff is in the gate that decides whether a migration writes. This raises the shape record's standard. To attack: each new case with the fix reverted; a v129 board converting under any broken `lib.sh`.
- **Open calls**: none
- **Back if**: `tests/scope.sh main` prints `full` or a section beyond those three; a merge of main changes `guide_version`, `guide_gate`, `key_only_asks` or `sec_migrate`; the two cards' hunks meet.
