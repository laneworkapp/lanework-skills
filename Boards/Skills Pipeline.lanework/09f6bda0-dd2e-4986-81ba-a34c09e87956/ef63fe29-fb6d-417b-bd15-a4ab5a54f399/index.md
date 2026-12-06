---
schema: 1
kind: card
title: "migrate-asks refusal leftovers: stdout noise from lib.sh, a one-function check, an ok line"
order: 26624
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:52:37Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:59:44Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:29:44Z
---
`migrate-asks.py` gives the same guide-gate verdict whether or not `lib.sh` prints to stdout, and reports an incomplete `lib.sh` as a broken install.

## What is wrong

`below_gate()` in `skills/migrate/scripts/migrate-asks.py`, with a hand-broken `lib.sh`:

| `lib.sh` | board | today | wanted |
|---|---|---|---|
| prints to stdout when sourced | v129 | "no readable version number" | the below-the-gate line (129, 130) |
| lacks `guide_gate` | v130 | "guide line is 130, below 130" | the `lib.sh` refusal |
| lacks `guide_version` | v129, v130 | "no readable version number" | the `lib.sh` refusal |

- Noise alone is not refused: a v130 board converts with it today, and keeps doing so.
- The `type` check covers `key_only_asks` only. The snippet also calls `guide_version` itself.
- The `ok` line of the gate-faults block in `sec_migrate` (`tests/smoke.sh`) words only two of the shapes the block asserts.

## Proposal

- **Noise**: discard stdout while sourcing (`. "$1" >/dev/null || exit 3`).
- **Functions**: check `key_only_asks` and `guide_version` with one `type` call each. The system bash (3.2) returns 0 from `type a b` when only one of them exists, so a single call checks nothing more.
- **Impossible verdict**: "below" with one number that is not below the gate is the `lib` fault.
- **`ok` line**: name no `lib.sh`, a `lib.sh` lacking a function, a noisy `lib.sh`, a guide with no number and a guide stamped twice. The section keeps 14 `ok` lines.
- Refusal texts stay as they are. `guide_gate` is not added to the `type` check: it is `lib.sh`'s own wiring.

## Files

- `skills/migrate/scripts/migrate-asks.py`: `below_gate()` and its docstring; the module docstring's Refusals paragraph.
- `tests/smoke.sh` `sec_migrate`: new cases and the `ok` line.
- Read, and edit only a sentence that became false: `skills/migrate/references/rules.md`, `skills/migrate/SKILL.md`, `docs/skills/migrate.md`, `docs/scripts/migrate.md`. README sizes only if `tests/check-sizes.sh` reports a row.

## Verification

`tests/smoke.sh --only migrate`, smoke cases first. Each runs apply and `--dry-run` on a throwaway board; a refusal or dry run leaves the digest unchanged.

- Red before, green after:
  - `lib.sh` with a stdout line added at its top, v129: stderr equals the clean run's byte for byte.
  - `lib.sh` without `guide_gate`, v130: the `lib.sh` refusal, no gate line, no app remedy.
  - `lib.sh` without `guide_version`, v130: the `lib.sh` refusal.
- Green before and after: noisy `lib.sh` on v130 converts; clean v129 refuses and v130 converts; a guide stamped twice gets the no-number refusal; no `lib.sh` gets the `lib.sh` refusal.

## Done when

- The three rows above give the wanted verdict.
- The `ok` line names every shape its block asserts.
- The migrate section passes with no existing case changing outcome.

## Risks

- Accepted limit: a `lib.sh` lacking `guide_gate` still gets the no-number refusal on a board with no guide file or a guide stamped twice. Deeper hand damage is not chased.
- [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) (Approved), apply-order row 1, removes `guide_gate` and `ASK_KEY_ONLY_GUIDE` and replaces the version branches. Build this card first. If row 1 lands first, this card goes back to counsel.

## Overlap and order

- [The virama test in migrate's inexact() is dead code](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4): same script, other function. Approved together: one landing branch, a commit set per card, one `--only migrate` run. Either can land alone.
- [Move the skills to guide v131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad) rewords the migrate script elsewhere (the byte-order mark). The file is the only overlap.
- The five fixes in flight (fix-heal-bom, fix-label-read, fix-restamp, fix-side-note, fix-utf8) have no change under `skills/migrate/` or `lib.sh` so far. `tests/smoke.sh` is shared as a file.

## Open calls

None.

## Recommendation

Build: small, and it closes both review notes (sonnet tier, standard review).

## Source

Notes from the review of [migrate-asks refuses with a guide line of ? and the wrong remedy when lib.sh cannot be read](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07ce704e-002d-4c9d-8a35-750d72d94c12).
