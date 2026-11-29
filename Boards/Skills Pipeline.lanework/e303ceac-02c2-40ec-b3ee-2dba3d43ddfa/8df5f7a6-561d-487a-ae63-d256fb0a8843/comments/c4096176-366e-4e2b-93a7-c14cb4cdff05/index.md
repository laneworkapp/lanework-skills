---
schema: 1
kind: comment
created:  {at: 2026-11-29T18:11:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T18:11:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the ask lint now reads options the way the app draws them, merged to `main` at `10eac6ed` and pushed.**

- **Result (measured)**: a bare-phrase ask fails with one line per unlabelled bullet; a single option line fails; a comma label with the Recap line last passes. The option check mirrors the app rule: `- Label: text`, a letter first, no colon, 24 characters or fewer, two or more.
- **Review**: three rounds. Round 1 was rejected because a failed python step read as clean. Round 2 was approved. Round 3 added a success marker and the zero-width space trim, and I checked that diff myself on scratch files.
- **Evidence**: the reviewer ran 29,955 generated asks against the app parsing code compiled from the app repo; every remaining disagreement is a case where the lint is stricter. Of 114 past asks in this repo history that passed before, 0 newly fail.
- **Gate (measured)**: full smoke on merged `main`, 32 sections in 6 groups, every group exit 0: 62, 115, 83, 131, 67 and 17 passed.
- **Accepted limitation**: label length is counted in code points, and joiner characters right after the first letter of a label are not checked.
- **Left for another card**: other bullet markers, the question reading of line 1 and CRLF, filed as [cc89f5ee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc89f5ee-67fa-4cea-8e3a-64a35ad88a3c).
- **Changelog**: Asks whose options the app would not show as buttons are now caught before they are posted.
