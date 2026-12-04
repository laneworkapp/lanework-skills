---
schema: 1
kind: comment
created:  {at: 2026-12-04T13:04:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T13:04:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan (fixer)**: second of three commits on `card/migrate-labels`, after [the cat usage card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d99fb092-42ec-4197-8957-ed592984a027) lands its commit, so the fail-before prints a diff.

- **Test first**: fixtures `label_tag` (A + U+E0041), `label_halfwidth` (A + U+FF9E), `label_sara_am` (A + U+0E33), written with python so the code points land exactly; `after.md` converts with B and C, the extended line stays in the body.
- **Fail-before**: `--only migrate` at the unchanged script; expected: the first of the three in glob order stops at `not its after.md` with a diff. Each of the three also checked one by one against main on a scratch board, as the section stops at the first mismatch.
- **Fix**: `extends(c)` per the body; `joins_first()` and `label_len()` use it; `rules.md` bullet; `label_zwj/skip` only if its reason really moves to `ask-label-invalid` (measured, not assumed); README sizes re-measured.
