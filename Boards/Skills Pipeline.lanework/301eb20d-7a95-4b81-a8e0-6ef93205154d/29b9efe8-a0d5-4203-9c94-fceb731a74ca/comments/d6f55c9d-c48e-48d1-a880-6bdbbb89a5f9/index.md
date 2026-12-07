---
schema: 1
kind: comment
created:  {at: 2026-12-07T13:00:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T13:00:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Stopped before any change: row 3 removed one of the three entries this card names.**

- **Condition**: body ▸ Risks, back to Shaping if row 3 moved or removed a named entry.
- **`team.md` § Bounding review**: "The lead files the ones worth keeping as cards at merge" is gone, removed at `4486cf7c` (row 3). The line now reads "NOTEs never block. Filing them: `lead.md` § Merge.", so it is already a one-line link, and `lead.md` § Merge owns the filing of NOTEs.
- **`sweep.md` § 5 Close**: "An unfiled finding is lost" is there as quoted.
- **`lead.md` § Merge**: "File the reviewer's NOTEs worth keeping as cards" is there; row 3 added a sentence linking back to `team.md` § Bounding review.
- **Owner file**: no `findings.md` exists, and no new file holds the filing rules.
- **Also seen**: `templates/review-verdict.md` § The comment already says "the lead may file it as a card". The body's Notes edit should replace it.
- **Reading, not a ruling**: the change to the proposal looks small. `team.md`'s link would point at `findings.md` instead of `lead.md`, and the rest of the plan would stand.
- **Not verified**: no scenario, script or smoke run; no file or commit on `findings-bar`.
