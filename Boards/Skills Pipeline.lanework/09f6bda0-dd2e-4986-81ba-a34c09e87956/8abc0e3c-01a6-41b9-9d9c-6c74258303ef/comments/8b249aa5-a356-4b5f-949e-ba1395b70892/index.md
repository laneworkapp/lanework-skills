---
schema: 1
kind: comment
created:  {at: 2026-12-06T05:59:55Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T05:59:55Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** Both sentences land word for word with the body, scoped to the listed identifiers, and no added line names a real user, path, host or email; one note. The branch still waits on [the stranded card's two blocking findings](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/a0f5b805-f211-4394-b2cc-1f03d3a9b280).

- **Stance**: adversarial: the diff edits the rule on what is sent to outside services
- **Round**: 1
- **Card**: [Say that a public project's own name still never goes into a researcher's query](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8abc0e3c-01a6-41b9-9d9c-6c74258303ef)
- **Branch**: `build-sweep-rules` at `74a8b137` (this card: `74a8b137`)

**Blocking**: none.

**Notes**

1. `docs/skills/work.md:56 @ 74a8b137` "Those names": the docs list it points at names you, your project, board and repo, but not "any person named in them", which `researcher.md` § Privacy protects. Pre-existing; the user page says less than the rule.

**Checked**: all nine items walked, all clean for this commit. The walk is [the one attached to the stranded card's verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/a0f5b805-f211-4394-b2cc-1f03d3a9b280), shared by the three cards (§ Privacy and hypothesis 7 for this one).

- **Own run**: `tests/check-sizes.sh` and `tests/check-refs.sh` at the head; a grep of every added line for user names, local paths, hosts, emails, card links and ids: nothing. Reproduced [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8abc0e3c-01a6-41b9-9d9c-6c74258303ef/1567f210-c43e-4faf-83db-bec33b02b961).
- **Fail-before**: REASONED, prose. Smoke not run (the lead's).
- **Hypotheses**: 1 of 1 on this card refuted (the sentence does not reach card text or the question's subject).
