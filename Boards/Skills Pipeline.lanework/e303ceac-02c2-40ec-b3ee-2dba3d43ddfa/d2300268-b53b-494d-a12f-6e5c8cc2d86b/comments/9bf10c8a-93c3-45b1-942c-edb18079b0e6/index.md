---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:17:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:17:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: `post-ask.sh` refuses a card with a CR, no frontmatter or an unusable closing fence before it posts, merged to main as `075cb02d` (reviewed as `f15b318f`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b/10f371aa-f980-4d96-82ae-cabb8703d2cd), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b/ef6e25cc-7500-47d9-b267-020cfb0dea6a).
- **Since the verdict**: one docs line from the review, then a rebase with no difference outside the boards. Full run at `fe13761e`: 616 passed, exit 0 ([log](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9)).
- **Follow-ups**: [the non-UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc).
- **Not verified**: nothing further. No changelog entry yet; it is written at release.
