---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:31:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T15:31:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the researcher role is defined in `work`, and `plan` and `discovery` cite it for how a lookup runs, merged to main as `961110ad` (two commits, reviewed as `767a38ed`, the same change before rebases).**

- **What changed**: new `skills/work/references/researcher.md` and `templates/research-record.md`; `SKILL.md`, `team.md`, `companions.md`, `tiers.md`, `counsel.md`, `farmed-prompt.md`; the Research row in `plan` `tickets.md` and step 2 of `discovery` `SKILL.md`; three pages under `docs/skills/`; README.
- **Done when**: roster row, both files and the four citing files are in; `researcher.md` carries the privacy and no-tool rules; `plan` and `discovery` cite it; smoke passes and the guide read is on this thread.
- **Review**: adversarial, one round of changes (the privacy rule listed what not to send, so a paraphrase of a project could leave in a query; it now lists what may be sent), then [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011/96b32676-ff38-428a-85ea-51bf10295eff). Prose only, so no fail-before.
- **Gate**: full smoke on `767a38ed`, six groups in parallel, all exit 0 (577 passed, 0 `not ok`). Main then moved by a prose-only change to three Markdown files and by board commits. The rebase conflicted only in README word counts, which were recounted; on the rebased head `static,versions` passed 11, references 0 missing, sizes 0 wrong. No second full smoke.
- **Left open**: the privacy examples say never the project's name, while terms from public sources are allowed, which could include a public project's own name. No changelog entry yet; it is written at release.
