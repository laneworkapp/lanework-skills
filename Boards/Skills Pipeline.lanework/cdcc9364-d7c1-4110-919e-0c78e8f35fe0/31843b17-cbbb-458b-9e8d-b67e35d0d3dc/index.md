---
schema: 1
kind: card
title: "Bring docs/ up to 0.15.0 and commit it"
order: 9216
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T10:57:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "docs"}}
modified: {at: 2026-12-05T10:57:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "docs"}}
---
## What this is

`docs/` is a user-facing documentation folder that was written on 22 and 23 November and never committed: a landing page, an install page, one page per skill and a reference page per skill's scripts, about 25,000 words. The owner asked in chat on 5 December for it to be committed.

It has fallen behind the skills. Found on a first read:

- it covers seven skills and 29 scripts; there are nine skills (`import` and `migrate` are missing) and 36 scripts
- it describes questions by their old form (a handle on the first line); questions now carry the `ask` key
- it names `Lanework/` as the default board folder; `Boards/` is now listed first
- about 125 commits have touched `skills/` since it was written

## The work

- Bring every page in line with the skills as released in 0.15.0: each script page against the script's header and code, each skill page against its `SKILL.md` and references.
- Add pages for `import` and `migrate`, and the scripts added since.
- Check the folder holds nothing private (home paths, names, addresses).
- Commit it, link it from `README.md`, and name it in the repo `CLAUDE.md` layout table.

## Open calls

- How the docs stay current after this. Nothing checks them today; `tests/check-refs.sh` and `tests/check-sizes.sh` do not read `docs/`. A check that every script under `skills/*/scripts/` has a heading in `docs/scripts/` would catch the commonest drift.

## Done when

- Every script under `skills/*/scripts/` has an entry, and every skill a page.
- `docs/` is committed and pushed, and linked from `README.md`.
