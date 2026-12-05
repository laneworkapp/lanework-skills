---
schema: 1
kind: comment
created:  {at: 2026-12-05T13:53:35Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T13:53:35Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the shaper role is defined and a finished proposal is checked before your review gate, merged to main as `3a293da7` (five commits, reviewed as `c73298bb`).**

- **What changed**: new `skills/work/references/shaper.md`; `counsel.md` § Check; the roster in `team.md`; `counsel-record.md`, `counsel-prompt.md`, `farmed-prompt.md`, `sweep.md`, `SKILL.md`; one sentence of `writing.md` § Short form; `docs/skills/work.md`; README § Sizes.
- **Done when**: roster has a shaper row and no undefined row; `shaper.md` has its sections and is cited from the five files; no file tells a shaper to post an ask; smoke passes; the guide read and walk-throughs are in the verdicts.
- **Review**: adversarial, one round of changes (a check could say ready while dropping an open question, leaving the body unedited), then [APPROVE](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9/8be6f668-a07f-463e-9033-af07b65ffdda). Prose only, so no fail-before.
- **Gate**: full smoke on `c73298bb`, six groups in parallel: all exit 0 (79, 134, 106, 172, 68 and 18 passed; 577 in all, 0 `not ok`). Main then moved by board commits only; the branch was rebased with no difference outside the board and fast-forwarded. The run started with 48% memory free, under the usual line, with no other heavy build running.
- **Left open**: [shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00) and [the loose corners of the check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01), in Ideas. No changelog entry yet; it is written at release.
