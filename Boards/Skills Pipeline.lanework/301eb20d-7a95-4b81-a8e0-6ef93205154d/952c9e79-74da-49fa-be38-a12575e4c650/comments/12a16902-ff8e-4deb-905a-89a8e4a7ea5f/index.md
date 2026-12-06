---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:55:43Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:55:43Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: keep the second copy, add the quoted-key colon cut, and close the other two differences by refusal; built on one branch with [77e02bc4](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231)**

- **Approach**: the merge copy of `uncomment` gains one rule: inside a flow value, a `#` straight after a quoted key's `:` opens a comment, as `lib.sh` has it. Measured on main: `labels: [{"text":#why` then `a}, x]` is written as `{text: "#why a"}`.
  - Block-scalar text and a plain value over several lines (the reviewer's widening): not ported. The reader refuses both, by the 77e02bc4 record, so the copies never disagree on a value that is read.
  - The contract, stated in both comment blocks: wherever the merge reader reads a value, its comment cut equals `lib.sh`'s; where the copy cannot tell, the value is refused.
- **Not**: one shared source. `lanework-merge.py` is installed alone in the clone's git dir, and the `lib.sh` rule leans on `heal-board.py` (`hb.split_key`). Not a full port of the `lib.sh` rule (holder, continuation, cut-short): three more behaviours to keep in step by hand, for values the reader refuses anyway.
- **Split and order**: no build of its own. Same fixer, branch and run as 77e02bc4; depends on its block-scalar and several-line refusals for the widened part. Nothing unlanded needed: `lib.sh` on main (comment rule, block-scalar header rule) is the reference.
- **Tier**: sonnet.
- **Review**: adversarial (opus), as 77e02bc4: the driver writes on every pull unattended.
- **Verify**: a merge case each for the quoted-key colon, a block scalar holding ` #` text, and a several-line plain value whose second line opens with a quote holding ` #`: the first reads as YAML does, the other two keep the later side's lines byte for byte. A smoke case running both copies over one fixed, seeded corpus (several-line values, block-scalar headers with and without a comment, quoted keys): every value is either refused by `parse_value` or cut the same by both. It must fail on main.
- **Open calls**: none
- **Back if**: the corpus finds a value the reader reads and the copies cut differently, outside the three shapes named here; the fix needs `lib.sh` changed.
