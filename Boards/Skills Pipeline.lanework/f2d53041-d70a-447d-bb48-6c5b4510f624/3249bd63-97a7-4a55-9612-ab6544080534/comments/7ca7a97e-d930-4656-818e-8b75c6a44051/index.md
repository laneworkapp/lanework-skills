---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:54:54Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:54:54Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**COUNSEL: only part 1 builds, and not from `main`: it goes on top of `fix-heal-bom` as its own commit and lands with it; part 3 stays closed until this board's healer states a version above 11.**

Build stage, after [the shape record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/05877662-f6e9-4e87-9ce9-190bb5ada94a) and ruling A. One probe on a throwaway board with this board's validator: a file led by a byte-order mark fails as `byte-order-mark`, not `unparseable-yaml`.

- **Approach**: part 1 as the body words it, written against § Healing as [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) leaves it. That port edits the same section, the same docs section and the same three README numbers. The guard does not reach the file H21 repairs (the probe).
- **Not**:
  - A branch from `main` now: a certain conflict with the port, and no sooner at plugin users, who see it at release.
  - Any part 3 edit: `heal-board.py`, `HEAL_VERSION`, the `CLAUDE.md` stamp, `sec_heal_board`. This board's healer states v11 today.
- **Split and order**:
  1. The port's fixer hands back its skill and docs commits.
  2. Part 1: a new worker in that worktree, one commit, the four part 1 files only.
  3. One scoped run for the branch, one landing.
  - [The refused-start card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495) and [the lease card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) change the same README numbers (§ Lease): after this, recounted.
  - Landing part 1 does not close the card. The lease is released, and part 3 takes its own build consult.
- **Tier**: haiku
- **Review**: standard. Read for a sentence still sending an `unparseable-yaml` file to the heal first: the `When` line, the "Validate before committing" bullet of `writes.md`, and the repair paragraph of `docs/skills/lanework.md`.
- **Verify**: the guard names both copies, a bad title, and the borrowed validator. `tests/check-refs.sh` and `tests/check-sizes.sh` pass on the landing branch after the port's counts.
- **Open calls**: none
- **Back if**:
  - the port is sent back or held: part 1 then branches from `main` alone and the port rebases over it
  - [the skill-text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) splits § Healing into its own file first
  - this board's healer states a version above 11 before part 1 lands
