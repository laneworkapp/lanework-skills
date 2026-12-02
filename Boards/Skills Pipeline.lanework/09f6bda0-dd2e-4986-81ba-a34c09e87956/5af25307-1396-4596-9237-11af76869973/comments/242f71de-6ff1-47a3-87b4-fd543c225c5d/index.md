---
schema: 1
kind: comment
created:  {at: 2026-12-02T16:54:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T16:54:52Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. The last part is on branch `bom-readers`, now rebased onto `main` (eight commits, the newest `4eb967bd` and `d2ae9391`), not merged. As reported by the builder, not yet reviewed.

- **Rebase**: three conflicts, in `lint-waiting-clears.sh`, `tests/smoke.sh` and `README.md`. Each keeps what `main` does and adds the mark handling beside it.
- **`post-ask.sh`**: refuses a marked card before anything lands, since it writes `waiting` on the card. On `main` the comment landed and the card write then failed.
- **`lint-ask.sh --board`**: reads a marked comment through the mark. On `main` it took the frontmatter for body text.
- **`lint-waiting-clears.sh` and `settle-question.sh`**: read a marked question that carries the `ask` key like an unmarked one. On `main` under the C locale the card was not listed and the question settled past the gate.
- **Left as on `main`**: `lint-ask.sh <file>` still fails a file that opens with a mark at v130, the app's rule for a comment about to be written. The 49 shared cases still pass.
- **Evidence**: four new smoke cases in both locales, each failing on `main`'s scripts. Every touched section passes, 21 sections, no failures. check-refs 0 missing, check-sizes 0 wrong.
- **Not run**: the full smoke.

Next: an independent review of this part and the two earlier fixes, with the full smoke run alongside.
