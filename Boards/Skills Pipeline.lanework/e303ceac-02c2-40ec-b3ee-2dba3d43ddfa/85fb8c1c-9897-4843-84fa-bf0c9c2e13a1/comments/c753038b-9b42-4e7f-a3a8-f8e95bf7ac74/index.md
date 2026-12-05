---
schema: 1
kind: comment
created:  {at: 2026-12-05T00:55:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T00:55:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the board's validator, healer and guides are committed as one current set, and the merge cases probe the validator copy for the ask rules, merged to main as `08332a60` (the board files) and `f791fa33` (the probe, reviewed as `6f007f52`, the same change before clean rebases).**

- **What changed**: the six app-written board files committed together, guides included, as ruled on this card; six lines in `tests/merge-case.sh`: a probe, run once in merge mode, that the board's validator copy rejects a numeric ask `for`.
- **Fail-before**: with the earlier validator in place the probe is red, as it is with a crashing stub and an exit-0 stub; with the committed validator it is green. `merge` 20 and `versions,static` 11 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/85fb8c1c-9897-4843-84fa-bf0c9c2e13a1/e0c4126d-2946-4073-b1ba-a82f2f2ee0dc), APPROVE).
- **Gate**: full smoke on `b07e825e`, the head of both cards stacked, six groups in parallel: all six exit 0 (79, 134, 106, 172, 68 and 18 passed; 577 in all, 0 `not ok`). Main then moved by board commits and by prose-only commits to Markdown files this change does not touch; the branch was rebased with its five files byte for byte as gated, and on the rebased head `static,versions` passed 11, `check-refs.sh` read 301 references, 0 missing, and `check-sizes.sh` 64 rows, 0 wrong. No second full smoke: the lead ruled the prose-only drift covered by those checks.
- **Left open**: the probe prints one fixed message for every failure; filed in [The merge-case validator probe prints one message for every way it fails](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6027b588-8db4-477d-a68d-27b772f6cf7d). The commit of the board files repeats whenever the app rewrites the guide.
