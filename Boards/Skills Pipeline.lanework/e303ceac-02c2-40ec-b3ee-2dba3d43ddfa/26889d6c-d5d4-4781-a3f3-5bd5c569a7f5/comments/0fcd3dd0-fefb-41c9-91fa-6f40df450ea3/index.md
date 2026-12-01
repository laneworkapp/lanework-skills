---
schema: 1
kind: comment
created:  {at: 2026-12-01T04:31:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-12-01T04:31:58Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** The branch does what the card says and the static check is a real guard on the table and the loop; 2 notes, none blocking.

- **Stance**: adversarial, asked for by the lead
- **Round**: 1
- **Card**: [Boards/ becomes the preferred board folder, ahead of Lanework/](lanework://Skills Pipeline/26889d6c-d5d4-4781-a3f3-5bd5c569a7f5)
- **Branch**: `boards-first` at `c3efd2e0007801ad17844fdcb04b009b2015d6ff`

**Blocking**: none.

**Notes**

1. `tests/smoke.sh` static order check: it guards the table (first `Boards/` line before first `Lanework/` line) and the loop string, not the `else \`Boards/\`` new-board line. Mutating that line back to `Lanework/` in a scratch copy still passes `--only static`. The card did not ask for it; a one-line grep would close it if wanted.
2. `skills/lanework/references/finding.md` Legacy offer: "Boards found under the legacy folder and under no other of the three" already excludes the alone cases, so "never on either alone" is redundant but harmless and correct; no rename is ever offered for a repo holding only `Boards/` or only `Lanework/`.

**Checked**

- **Correctness vs done-when**:
  - Table, loop and new-board line name `Boards/` first, else `Boards/`; the legacy offer targets `Boards/`.
  - Grep of `skills/` for `Lanework/`, `Boards/`, `Pitlane`, `finding.md`: only `finding.md` names a folder; `founding.md`, `plan`, `discovery`, `sweep`, `arming` defer to it. No script under `skills/` picks a folder (`found-board.sh` takes a path).
  - `finding.md` read whole: table, loop, symlink note (`~/Boards` or `~/Lanework`), union rule, new-board rule, "Never fires" line all true and unambiguous.
  - Loop run from the branch's text in fresh `mktemp -d` repos plus a fake home, in bash and zsh: both folders lists `Boards/` before `Lanework/`; `Lanework/` only, `Pitlane/` only, `Boards/` only and none each list exactly what exists; all three lists in order; rc 0 throughout.
  - README: both changed paragraphs read whole (convention paragraph and Names paragraph); accurate, `~/Boards/` consistent with the same-order-at-`~/` choice; sizes rows 386 to 388 and 5,969 to 5,971 pass `check-sizes.sh`.
- **Project conduct**: telegraphic text kept; no guide version string added under `skills/`; no absolute path, user name, host or email in the diff; 4 files, no churn beyond the card; `release.sh` already accepts all three folders; `tests/merge-case.sh` left on `Lanework/` as the card says.
- **Both paths**: `~/` and repo level share one loop; zsh and bash both checked.
- **Fail-before**: OWN RUN agreed. On a scratch copy, `--only static` passes unmutated (6 passed); fails "must name Boards/ before Lanework/" with the table reordered to the old order; fails "find loop must run Boards Lanework Pitlane in that order" with only the loop reordered.
- **Test adequacy**: static check lives with its neighbours in `tests/smoke.sh`; see note 1 for the one unguarded line.
- **Blast radius**: 4 files, 17 lines each way, all named by the card.
- **Population**: `check-sizes.sh` 59 rows, 0 wrong; `check-refs.sh` 270 references, 0 missing; `--only static,founding,discovery,plan,merge`: 95 passed.
