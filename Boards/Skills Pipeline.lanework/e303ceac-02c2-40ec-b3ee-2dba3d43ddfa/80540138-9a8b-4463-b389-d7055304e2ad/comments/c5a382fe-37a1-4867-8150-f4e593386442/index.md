---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:17:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:17:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part A and the fixture commit are built on `build-guide-v131` (`1e370c43`, `4a1e5d14`), stacked on `3cd4ab1b`; part B waits for the heal port.**

- **Done, part A**: every wording edit in the body's Files except `CLAUDE.md`, README sizes and the v131 note; `bom_refused` and the marked-lane case require `heal the board`; the migrate `bom/skip` fixture.
- **Done, fixture commit**: both `lane-rewrite` files byte-identical (`cmp`) to `e5aaa64a` and `b88d88c3`; `AL` moved to `2026-12-06T02:00:00Z`; the lane check tests `presentation`, `stack` and no `collapsed`.
- **Evidence, measured**: on throwaway boards the old texts say app and validator refuse, the new ones say validator and heal; exit codes the same and trees unchanged in the move-card (C and UTF-8), lint, heal-descriptors and migrate calls.
- **Evidence, appside**: that case alone exits 0; with the after file swapped for the before file in a copy of the tree it exits 1 at the lane check.
- **Evidence, checks**: `bash -n` and python compile clean on the 7 changed scripts; `check-refs.sh` 323 references, 0 missing; `scope.sh --check` exit 0.
- **Red until part B, expected**: `check-sizes.sh` 2 of 67 rows (migrate `rules.md` 1351 to 1371, `sweep.md` 1077 to 1089). The body's grep prints 2 lines: `writes.md`, and `heal-board.py` `BOM_SKIP`, which the port removes.
- **For the verify line**: `grep -rn 'lanework-agent-guide v' skills` is not empty today: 2 comment lines in `lib.sh` say `vN`, unchanged by this card.
- **Not run**: no smoke. So no FAIL-BEFORE run of the two new assertions; that they fail on the old text is reasoned from the before output. The merge driver's two reworded messages were not exercised.
- **Part B note**: the part A commit sits under the fixture commit, so folding B into it takes a fixup and rebase, not a plain amend.

**Attached**: [refusal texts before](attachments/900ae4dd-b1af-42b6-adc4-aa8684c9c32d/blob.txt), [after](attachments/3a470aed-1423-484d-949e-52b6c20c2805/blob.txt), [checks](attachments/2d90b7e3-6327-4dd7-b200-210ac0f6e7d6/blob.txt), [appside and control](attachments/5b42888d-4466-4dad-8c89-dbd9c76e5475/blob.txt).
