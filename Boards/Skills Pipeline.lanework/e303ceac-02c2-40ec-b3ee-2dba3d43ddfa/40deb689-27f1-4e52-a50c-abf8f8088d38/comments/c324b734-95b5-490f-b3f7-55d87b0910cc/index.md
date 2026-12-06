---
schema: 1
kind: comment
created:  {at: 2026-12-06T11:47:28Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T11:47:28Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: post-ask.sh writes the reserved handle as `anyone` whatever case `--for` was typed in, at `86f5a20e` on `fix-anyone`.**

- **Fail-before**: `tests/smoke.sh --only post_comment` at `bbac1a40` (smoke cases over unchanged source) exited 1 and named four failing cases: `--for Anyone` and `--for ANYONE` at v130 (key `for:` and `waiting.for` as typed), `--for Anyone --for anyone` at v130 (`Anyone` written), `--for Anyone` with two options at v129 (`@Anyone` on line 1, `waiting` as typed). The two pins stayed green.
- **Pass-after**: `--only static,post_comment` at `86f5a20e`: 37 passed (sections static, post_comment), rc 0, with the three new `ok` lines. `tests/scope.sh main` prints `static,post_comment`; `tests/scope.sh --check` exits 0. The full run is the lead's, on the landing branch.
- **Departed from the card**: none. Three hunks as counsel placed them: the fold in the shape loop (`done` line, dedupe and give-it-alone line untouched), the clause on the `never both)` line, the `--for` row of `docs/scripts/work.md`.
- **Limit seen, unchanged**: a direct `ask-key.py emit --for Anyone` still writes it as typed; a body's own `@Anyone` is not rewritten; questions already written stay.
- **Counsel's fourth Back-if, checked**: no reader in `skills/` passes only on the typed spelling. The exact-case compares are `lint-ask.sh` lines 96 and 98 (board handle and body lead handle against `anyone`), which a lower-case write helps; the rest are case-folded (`lint-ask.sh` line 102 `grep -i`, `post-ask.sh`, `migrate-asks.py` `fold`) or constants.
- **Not verified**: the full smoke run and every section outside `static,post_comment`; the lead's.
- **Attached**: [red run](attachments/66868dc2-48cd-49f4-b6bd-81b65208ab50/blob.txt): the four named failures. [green run](attachments/e6767a6e-716a-4b54-90ad-532c4b8ff9c7/blob.txt): 37 passed, rc 0.
