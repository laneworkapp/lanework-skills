---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:51:14Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:51:14Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan (fixer): smoke cases first, then the `row()` read, on `card/merge-session` at base `9aa2ed25`**

- **Cases**, appended inside the existing merge-comment blocks (after the three cards already there), same cards in both sections:
  - flow: session `merged`, session `Merge` (each must still flag, naming its comment); a real session then a later merge comment (names the real one)
  - block-form `created.by`, no work: bare `session: merge` before `model`; quoted `"merge"` before `model`; `name: healer` before `kind`, `session: app`
  - block-form controls, real session `S1`: the same three shapes, each must flag naming its comment
  - a block-form writer beside `acom` (`acomb`) and beside `llby` (`llblk`)
- **Pre-registered**: on the base, `arm_pass` red on the first block-form no-work card (prints `unstaked`); `lint_leases` green (it already reads a block map line by line); every flow case green in both.
- **Fix**: `row()` reads `session` and `name` through one awk function: quoted -> up to its closing quote, decided first; bare -> cut at `,` `}` (and `|` for the session, as now), then at whitespace followed by another `key:` (`[A-Za-z0-9_-]`, the `by_kind` key class). The key cut runs before leading blanks are dropped, so an empty block `session:` reads empty, as `lint-leases.sh` reads it. The session's span is removed before the name and kind reads, as now. `by_kind`, the `LC_ALL=C` awk and the bytewise sort and cut unchanged.
- **Decision**: no ` #` comment cut on the session or name. Flow form must read exactly as now (the body), and `lint-leases.sh` keeps a `#` in the value: cutting it in `arm-pass.sh` alone would make `merge #x` a new disagreement.
- **Mutants**: prefix and case-fold, on a scratch copy in a temp dir, after the fix; each must turn both sections red on its own card.
