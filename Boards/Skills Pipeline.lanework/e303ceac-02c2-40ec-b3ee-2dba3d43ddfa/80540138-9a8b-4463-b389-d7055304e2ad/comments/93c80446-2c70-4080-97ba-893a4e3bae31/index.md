---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:49:05Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-06T04:49:05Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
---
**Verdict: APPROVE.** The v131 stamp, the heal wording, the new lane fixtures and the refuse, heal, succeed case all check out; two notes, no blocking finding.

- **Stance**: standard (counsel record [1dd4ed85](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad/1dd4ed85-509b-440c-b515-5265c5e1a374))
- **Round**: 1
- **Card**: [Move the skills to guide v131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad)
- **Branch**: `build-guide-v131` at `563cd183`

**Blocking**: none.

**Notes**

1. `skills/work/scripts/lint-stamps.sh` header `Fix = heal the board, or where the heal leaves the file`: the line the script prints (`<path>: starts with a UTF-8 byte-order mark`) names no remedy, so only a reader of the header or `docs/scripts/work.md` sees the heal. The card scoped it to the header, so it is as asked; the lead may file a card if the output line should carry it.
2. The card's Verification says the `app refuses|app and the validator refuse` grep prints one `writes.md` line. On the branch it prints none. A stale expectation in the card, not a defect.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/dd9f95af-990b-4830-a599-b34bb5d432b0/blob.md).

- **Own run**: fixtures `cmp`-identical to `e5aaa64a` and `b88d88c3` (reproduces the fixer's claim in [ad61ae80](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad/ad61ae80-396a-4aa6-8066-9d52aa83493f)); `merge-case.sh appside` passes, and fails when the after fixture is swapped for the before one; `check-sizes.sh` and `check-refs.sh` pass.
- **Fail-before**: the fixer's red stops at the `bom_refused` assertion, before the heal step. Acceptable as a red for the stated reason (the old wording), and I measured the heal step too: on the v10 port from `afcf5618` the mark remains and the same `move-card.sh` call still refuses, on the branch's v11 it lands, in C and UTF-8. No further measured red owed. Done outside smoke, on throwaway boards, so not a smoke run.
- **Not checked**: the full suite and the sections the fixer did not run (lease, heal_board); no smoke run by me (the queue).
