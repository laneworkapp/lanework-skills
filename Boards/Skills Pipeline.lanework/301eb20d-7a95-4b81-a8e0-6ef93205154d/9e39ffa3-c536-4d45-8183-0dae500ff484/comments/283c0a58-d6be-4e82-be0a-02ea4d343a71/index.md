---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:38:21Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:38:21Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written, recommendation Build (sonnet, adversarial review); no open calls.**

- **Claims checked against main**: all hold. 29 sites in 15 of 28 `.sh` files (7 here-documents: 6 in `lib.sh`, 1 in `read-board.sh`; 22 here-strings); `.py` scripts hold none. The body also corrects the old one: some scripts write with a check skipped, not only error.
- **Added to the plan**:
  - The static pattern must not hit the `<< 10` Perl shift in `lib.sh`'s `perl` block, nor an arithmetic shift; it carries samples of each.
  - Swap rule under `pipefail`: early-closing or variable-setting readers (`grep -q`, `read`, `while read`) take process substitution; full-consuming `grep`/`sed` take a pipe. A `printf | grep -q` can end 141 on a long input.
  - The moved programs run as `python3 -I -B <file>`, which keeps the working directory and the script folder off the import path.
- **Overlap**: [db6a9f7a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566), [aef56b99](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925), [3439b409](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1) and [8c554ecf](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc) edit text commit 2 moves out of `lib.sh`; [2f923020](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) would replace the readers. Sequencing named in the body's Risks; not folded.
- Not run: smoke, any repro. Body validated.
