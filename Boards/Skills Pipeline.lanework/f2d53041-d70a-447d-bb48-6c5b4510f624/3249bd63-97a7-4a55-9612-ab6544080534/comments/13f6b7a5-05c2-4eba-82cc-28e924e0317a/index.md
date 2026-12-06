---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:39:03Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:39:03Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal written for A, recommending Build, and widened from lines not read to lines misread.**

- **Confirmed**: [the misread finding](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4/439ac116-9d90-4183-a647-ec8c658084fb), both healers, applied, no record, and the file validates after. H03 does it to an `icon` too. The heal never runs the validator, which fails these files beforehand.
- **Corrected**: the old body's "a board that validates": these files fail validation until the heal rewrites them. The first counsel record has H13 quoting the `labels` lines; H13 posts a record only when it drops a fact, and none posted here. Reading to the end is not enough: a column-0 or tab-indented `- ` is read as a second key.
- **For the check, 1**: a block scalar, anchor, alias or tag is valid YAML the app reads. Leaving the whole file would meet the first Back if, so the body leaves only that key.
- **For the check, 2**: a read that raises stays as today, so a stray `- b` in an unread map still lets other keys heal. That is narrower than "any key's value with an unread line". Treating it as unread would refuse a column-0 flow wrap the validator passes.
- **For the check, 3**: reads across files stay as today, so the third Back if is not met. Cards still follow a partly read `config`: one case lost a label's icon, with a record.
- **For the check, 4**: the title still says `labels` only. Suggested: `A heal drops or rewrites frontmatter it cannot read`.
- **Reproduced outside the heal**: `compact_fm` and the merge reader both lose unread lines. `lease.sh` runs no validator (by reading, not run), so a stake reaches boards that have one.
- **Not run**: no smoke, no `lease.sh`, no merge, nothing in the app.
- **Attached**: [measurements on throwaway boards](attachments/ae6223d0-eaf9-4e15-b5c1-bbe55ec47171/blob.txt), both healers and the prototypes.
