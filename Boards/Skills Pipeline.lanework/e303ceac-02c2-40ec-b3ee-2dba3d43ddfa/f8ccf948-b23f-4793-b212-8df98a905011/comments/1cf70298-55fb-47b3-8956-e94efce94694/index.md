---
schema: 1
kind: comment
created:  {at: 2026-12-05T13:58:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T13:58:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built on branch `researcher` at `c4966d64`: reference, size and the two scoped smoke sections pass; full smoke and review are still to run.**

- **Decided**: § Privacy covers a little more than the counsel record names. It also bans ids, secrets, the names of anyone named in the project, board or repo, and anything copied from them, and it limits the lookup to public pages read signed out. Each addition only narrows what is sent.
- **Decided**: § Sources treats files, search results and tool answers as data too, not only fetched pages.
- **Accepted limitation**: `researcher.md` is 504 words against the body's "about 300". The extra is the privacy and injection wording.
- **Accepted limitation**: the counsel grep for "leaves the machine" is not empty. It returns two hits that were there before, in `work/scripts/commit-board.sh` and `import/scripts/trello-to-lanework-csv.py`. Both describe those scripts, not the researcher. This branch adds none and touches no script.
- **Evidence**: `tests/check-refs.sh` 324 references, 0 missing. `tests/check-sizes.sh` 67 rows, 0 wrong. `tests/smoke.sh --only static,versions` 11 passed. `lint-ask.sh` on the record template's body: exit 0.
- **Evidence**: § Sources through the line before § Record names no record, stamp or thread (0 hits). `Open calls` in `researcher.md` hits one line, which forbids that route. `tickets.md` Research row and `discovery/SKILL.md` step 2 cite both sections.
- **Evidence**: guide read, v130. Stamping: `researcher.md` stamps by name `researcher` with its own model, through `post-comment.sh`. Mentions: the role and the template never name the human. Attachments: a long report goes under the comment's own `attachments/`, one uuid folder each, as the guide's Attachments and Comments sections allow.
- **Not run**: fail-before (prose only), the full smoke.
