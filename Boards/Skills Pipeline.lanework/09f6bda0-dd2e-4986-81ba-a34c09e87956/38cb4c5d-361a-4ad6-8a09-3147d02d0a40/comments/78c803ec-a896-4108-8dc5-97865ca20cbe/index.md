---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:41:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:41:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build now, in its own worktree from main; it waits on nothing and rebases at landing**

- **Approach**: the body as written. Read at `8197922a`: `guide_words` has two callers, both behind `guide_gate`; the line in `writing.md` is line 112 as committed.
- **Not**: on a branch with the fixes that share its files. Four of them edit `lib.sh`, three edit `docs/scripts/lanework.md`, all edit `tests/smoke.sh`, each in other places: [label-card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), [stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50), [non-UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc). None touches `guide_words`, its docs row or `sec_lint_ask`.
- **Split and order**: one worker, one commit. It lands whenever it is green and rebases over what merged first. The main checkout holds uncommitted edits to `writing.md` and `README.md` that are not this card's: the worktree does not carry them, and the landing keeps them.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: the new case passes on main. On a scratch copy of `skills/`, `guide_absent` cut to `-e` fails it on the symlink, and cut to `-f` fails it on both. A grep for `has no guide file` under `skills/` and `docs/` finds nothing.
- **Open calls**: none
- **Back if**: a third caller of `guide_words` exists at build time; a fix that merged first changed `guide_words`, `guide_absent` or line 112; `tests/check-sizes.sh` reports a row.
