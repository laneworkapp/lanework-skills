---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:31:07Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:31:07Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the gate verdict stops depending on what `lib.sh` prints when sourced; an impossible "below" verdict is a `lib.sh` fault.**

- **Approach**: three parts, all in `below_gate()` of `skills/migrate/scripts/migrate-asks.py` and `sec_migrate` of `tests/smoke.sh`.
  - **Noise**: stdout written while `lib.sh` is sourced is discarded, so the verdict is the same with and without it. A noisy `lib.sh` on a board below the gate gets the below-the-gate line with both numbers; on a board at the gate it converts. This beats refusing it as a broken install: a board at the gate already passes with a noisy `lib.sh` today, stderr noise is already ignored, and a refusal would have to detect noise on the passing path too.
  - **Functions**: the `type` check names the two functions the snippet calls itself, `key_only_asks` and `guide_version`. One more test covers what they call: a "below" verdict whose number is one number and not below the gate is a `lib.sh` fault, not "guide line is 130, below 130". That test can never refuse a working install.
  - **`ok` line**: the one line of the gate-faults block names every shape the block asserts: no `lib.sh`, a `lib.sh` lacking a function, a noisy `lib.sh`, a guide with no number, a guide stamped twice. No new `ok` line; the section stays at 14.
- **Not**:
  - Not `type key_only_asks guide_gate guide_version`. `guide_gate` is `lib.sh`'s own wiring; the day `key_only_asks` stops calling it, migrate refuses a working install.
  - Not "any status but 0 or 1 from `key_only_asks` is a `lib.sh` fault". A guide stamped twice makes `guide_gate` return 2 (`[: integer expression expected`), and that case must keep the no-number refusal with the app remedy.
  - Not a noise refusal, and no chase of deeper hand damage (a `guide_version` that prints extra words, a missing `guide_absent`).
  - No change to the three refusal texts. The below-the-gate line stays byte-identical.
- **Split and order**: one worker; smoke cases first (red), then the fix.
  - Depends on none of the five fixes in flight: none touches `skills/migrate/`, the guide functions of `lib.sh` or `sec_migrate`. `tests/smoke.sh` is shared as a file only.
  - Batches with [The virama test in migrate's inexact() is dead code](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4) when both are approved together: one landing branch, one commit set per card, one `--only migrate` run for the pair. The hunks are far apart (`inexact()` and `below_gate()`), neither needs the other, and either lands alone in either order. This card adds no file under `tests/fixtures/migrate/`, so that card's "no fixture changed" check holds in the batch.
  - Docs: `below_gate()`'s docstring and the Refusals paragraph follow the code. `skills/migrate/references/rules.md`, `skills/migrate/SKILL.md`, `docs/skills/migrate.md` and `docs/scripts/migrate.md` are read against it and edited only where a sentence became false; README sizes only if `tests/check-sizes.sh` reports a row.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: `tests/smoke.sh --only migrate`, with these cases red on main and green after, each on a throwaway board, apply and `--dry-run`, digest unchanged:
  - The real `lib.sh` with a line that prints to stdout added at its top, v129 board: stderr equals the clean-`lib.sh` run's line byte for byte (today: "no readable version number"). Same `lib.sh`, v130 board: converts.
  - The real `lib.sh` without `guide_gate`, v130 board: the `lib.sh` refusal, no gate line, no app remedy (today: "guide line is 130, below 130").
  - The real `lib.sh` without `guide_version`, v130 board: the `lib.sh` refusal (today: the no-number refusal).
  - Unchanged: v129 refuses, v130 converts, a guide stamped twice still gets the no-number refusal, no `lib.sh` still gets the `lib.sh` refusal.
- **Open calls**: none
- **Back if**: the stamped-twice case or any existing migrate case changes outcome; a refusal text has to change; the fix needs an edit to `skills/lanework/scripts/lib.sh`; `below_gate()` or the guide functions of `lib.sh` have changed on main by build time.
