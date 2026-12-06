---
schema: 1
kind: comment
created:  {at: 2026-12-06T11:50:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T11:50:01Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** The guard leaves every shape the card and the heal card's tables name byte for byte with the write landing, hides nothing the base compacts, and restores the reader; 4 notes.

- **Stance**: adversarial, set by counsel's plan and the card body (deletion of persisted text)
- **Round**: 1
- **Card**: [A script write drops frontmatter lines it cannot read](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7)
- **Branch**: `fix-hidden-keys` at `a6f1b998`

**Blocking**: none.

**Notes**

1. `lib.sh:559 @ a6f1b998` "2 the lines yield a second key (a tab-indented line": a tab after spaces on the first line under a key is still read as a mapping: `tags:` then `  <TAB>- "k: v"` is written `tags: {"- \"k": "v\""}`, `labels:` then `  <TAB>- {text: a}` is written `labels: {"- {text": "a}"}`. libyaml refuses both. This is the heal card's "a tab before a `- `" at the one position the guard misses; nothing is dropped, `labels` still fails the validator after, an unknown key does not. Not blocking: the docs row discloses it and the body's Risks accept unnamed shapes. Follow-up: hide a key whose block line has a tab in its indent (libyaml refuses every such line).
2. A nested `- - x` is written `["- x", ...]` (libyaml `[['x'], ...]`), and the validator passes before and after: a silent change of meaning, the worst of the four limits. Same follow-up card as note 1. On the fixer's decision: the card body requires none of the four (its five tests and the heal card's tables name none, except note 1's variant, which reads wrongly rather than drops), so a sixth test is a scope change for a follow-up card, not a finding here.
3. `docs/scripts/lanework.md:218 @ a6f1b998` "holds `: `": the code fires on `:` before a tab as well (`PAIR_MARK`, `:(?:\s|$)`). libyaml refuses `a: x:<TAB>y`, so the departure is right; the row could say "`:` before a blank". The test-5-only attribution of a flow-list `a: b` changes only the reported number.
4. Seen, unchanged (base code, the comment card's `hide_commented`): a quoted item with a bad escape directly under a key (`- "\uZZZZ"`) raises `ValueError` before the guard runs, so `compact_fm` exits 1 and the lease write is refused. The same escape one level deeper is hidden by this guard as 0 and the write lands.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/53d896f0-be1b-4461-93a9-fb4f104b100a/blob.md).

- **Own run**: the fixer's [population and control result](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/fade01ff-c388-4c12-986a-7720bb9572dd) reproduced over the working tree in LF and CRLF (3257 files, 0 hidden, 0 differ, seeded control hidden), plus the app-writes fixtures and hostile stamp identities; every attack shape counsel listed run against base and branch `compact_fm`.
- **Fail-before**: own run at the function level, not `tests/smoke.sh` (the lead's instruction): the 19 smoke shapes, base rewrote 19, branch left 19.
- **Population**: history blobs not re-run; the fixer's run 1 holds them.
- **Seen, unchanged**: main moved to `e0139ecd` outside counsel's `lib.sh` range; the merge is clean, the full run on the landing branch is owed.
- **Hypotheses**: 8 written, 6 refuted, 2 confirmed as the limits in notes 1 and 2.
