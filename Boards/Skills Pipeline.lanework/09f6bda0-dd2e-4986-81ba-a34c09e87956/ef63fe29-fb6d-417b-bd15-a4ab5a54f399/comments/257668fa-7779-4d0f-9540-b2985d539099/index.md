---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:29:19Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:29:19Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** The three rows of the body give the wanted verdicts, apply and --dry-run, and each fix part is pinned by its own red case; 2 notes, both edges under hand-made inputs, neither blocking.

- **Stance**: adversarial: counsel record [dbd1f95e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/dbd1f95e-e891-4c1a-ad55-fe34a9030c42) (the diff is in the gate that decides whether a migration writes)
- **Round**: 1
- **Card**: [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399)
- **Branch**: `build-migrate-pair` at `3b270f68` (this card: `cf3243a4` cases, `3b270f68` fix)

**Blocking**: none.

**Notes**

1. `skills/migrate/scripts/migrate-asks.py:510 @ 3b270f68` "if int(parts[0]) < int(parts[1]) else (\"lib\",)": a guide stamped `v99999999999999999999` (any number at or over 2^63) with a clean lib.sh now gets "cannot read lanework/scripts/lib.sh … installed side by side", the install remedy for a board fault: bash 3.2's `[ -ge ]` fails on it, so `key_only_asks` fails while `guide_version` prints a number not below 130. Before: "guide line is 99999999999999999999, below 130". Both refuse and write nothing, so this refutes counsel's "can never refuse a working install" only at that edge. A direction if anyone cares: compare the numbers before calling it a lib fault only when both fit, or leave as is.
2. Same line: `int()` raises ValueError where `isdigit()` passed. A lib.sh hand-edited to `ASK_KEY_ONLY_GUIDE=²` gives a traceback on v129 and v130, and `--dry-run` exits 1. Nothing is written; the guide side cannot reach it (`guide_version` greps `[0-9]+`, measured on Arabic-Indic, superscript and full-width digits). Hand damage the card does not chase; `isdecimal()` or an ASCII check would close it.

**Checked**: all nine items walked, 3 depart from a clean pass. [The walk](attachments/150c1644-58af-4d7f-8cf8-5eed975af437/blob.md), shared with [The virama test in migrate's inexact() is dead code](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4).

- **Own run**: direct runs of the merge-base and head scripts on throwaway boards, 10 hand-broken lib.sh copies x 4 guides x apply and --dry-run (160 runs), plus 13 guide shapes with a clean lib.sh (52 runs). The body's three rows go from wrong to wanted; v129, v130, no guide, no number, stamped twice, an unreadable guide, a guide equal to the gate and leading zeros give the same verdict at base and head. A lib.sh with a syntax error, a missing one, and one that prints then exits or returns 1: the lib.sh refusal, same exit and same stderr line at base and head. Confirms [the built record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/cae00a28-0a65-402b-bcc7-fa97f8298b02).
- **Fail-before**: FIXER RUN checked and REASONED (the brief allows no smoke run): the red log's 8 failure lines are the card's old observables; the same shapes reproduce from the old source in my runs; smoke.sh is byte-identical at `cf3243a4` and the head; 14 ok lines in `sec_migrate` at both.
- **Merge**: `git merge-tree` against origin/main `9423664a` is clean; main's lib.sh hunk adds Add Context functions only, and its smoke.sh hunks sit above `sec_migrate`. `tests/scope.sh main` prints `static,migrate,label_kinds,usage_guard`; check-sizes 67 rows, 0 wrong; check-refs 321, 0 missing.
- **Seen, unchanged**: a lib.sh that runs `exit 0` at top level, or whose `guide_version` always prints 131, converts a v129 board at base and head alike. A lib.sh lacking `guide_version` now refuses a board with no guide file (it converted before): intended by the body, not pinned by a case.
- **Hypotheses**: 3 of 10 held (the two notes, and the pre-existing exit-0 lib.sh).
