---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:56:59Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T15:56:59Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
---
**Verdict: APPROVE.** The diff meets done-when as the counsel record decides, with no blocking finding and no note.

- **Stance**: standard
- **Round**: 1
- **Card**: [heal-descriptors reads a null title as text where heal-board reads null](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc)
- **Branch**: `fix-nulltitle` at `af9f0423`

**Blocking**: none.

**Notes**: none.

**Checked**

- **Context**: card body, thread and counsel record `9114e25c` read; no Back-if line fired. The only `title()` calls that decide anything are behind the `if not d.title()` filter in `find_changes`.
- **Correctness vs done-when** (measured, own throwaway board): the dry run at the head names only `null` (the quoted one), `Nullable` and `nULL` outside the set, and `lane Proposed: fill-body` still prints. The check sits on the plain branch after the comment cut, and the four spellings match the tuple in `heal_title`.
- **Project conduct**: `heal-board.py`, `read-board.sh`, `lib.sh` and `docs/` are not in the diff. Neither heal doc page nor the heal skill says how a null title reads, so no doc edit is due. No "assume Y".
- **Both paths**: quoted and comment-only titles return earlier and are unchanged; an empty `title:` stays falsy. A plain title folded over several lines is still read from its first line only, as before this diff.
- **Fail-before**: FIXER RUN checked and reproduced.
  - The script at `0bdfb386`, run from an archived copy on the same kind of board, prints the fixer's line: `~, null, Null, NULL, null, null, Nullable, nULL`.
- **Unchanged output** (measured): identical dry-run output and digest at base and head on a board with extra lanes `2026`, `True`, quoted `null`, `Nullable`, a commented title and a comment-only title. On the null-spellings board the digest is also the same; only the info line differs.
- **Test adequacy**: one block in `sec_lane_actors` next to the comment-only case; it asserts the whole line with `-x`, so it fails if a spelling is missed, the comment cut comes after the check, or the match turns case-insensitive.
- **Blast radius**: 2 files, 7 insertions, 1 deletion; matches the plan.
- **Population**: own run of `--only lane_actors,heal_board,heal_descriptors`: 57 passed, 0 failed. The full smoke run was not done here.
