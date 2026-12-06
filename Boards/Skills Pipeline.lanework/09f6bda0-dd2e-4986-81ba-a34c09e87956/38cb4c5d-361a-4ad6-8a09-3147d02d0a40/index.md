---
schema: 1
kind: card
title: "Leftovers from the waiting and guide-gate reviews: a word, a dead branch, a missing smoke case"
order: 23552
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T18:18:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:58:28Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:28:28Z
---
Three leftovers from two reviews are cleared: one word matches the scripts' wording, one unreachable message branch is gone, and smoke pins two more guide-file states.

## What is wrong

- `skills/work/references/writing.md` § Rulings given off the board says "`discovery/scripts/settle-question.sh` drops it". The section calls the act clearing everywhere else. `post-ask.sh` also drops the key before writing a new one, so "clears" is the exact word.
- `guide_words` in `skills/lanework/scripts/lib.sh` has a `has no guide file` branch that cannot be reached. Its only callers are the refusals in `post-comment.sh` (after `key_only_asks` fails) and `post-ask.sh` (after `waiting_lists_ok` fails). Both go through `guide_gate`, which succeeds when there is no number and no guide file. Only a guide file removed between the two calls would get there.
- No smoke case holds a guide file that is a dangling symlink or a directory. On throwaway boards both read as not current today (`false false`, no handle). With `guide_absent` simplified to `-e`, the symlink reads as current; with `-f`, both do.

## Proposal

- Change "drops it" to "clears it" in that one line.
- Remove the branch: `guide_words` prints `guide line is N`, else `guide has no readable version number`. Its comment says it words a board its gate refused. Removed rather than given a case: no caller can reach it.
- Add the smoke case beside the other guide gates: one board whose only guide file is a dangling `CLAUDE.md` symlink, one where `CLAUDE.md` is a directory. Each must give `false false ` from `gg3`.

## Files

- `skills/work/references/writing.md`: the one word. The word count does not change.
- `skills/lanework/scripts/lib.sh`: `guide_words` and its comment.
- `docs/scripts/lanework.md`: the `guide_words` row loses `has no guide file`.
- `tests/smoke.sh`, `sec_lint_ask`: the case, with stderr silenced.

## Verification

- The new case pins current behavior, so it passes on `main`. Fail-before is by mutation on a scratch copy of `skills/`: `guide_absent` with `-e` alone fails on the symlink, with `-f` alone on both.
- Pass-after: the sections `tests/scope.sh main` names, including `lint_ask`, and `post_comment` for both refusal messages.

## Done when

- `writing.md` says `settle-question.sh` clears the mark.
- No `has no guide file` is left under `skills/` or `docs/`.
- Smoke fails if either guide shape starts reading as current.

## Risks

- A directory guide also makes `head` print `Error reading <path>` to stderr, so a refusal on such a board runs past one line. Left as is: the shape is contrived and the verdict is right.
- Other work in flight edits `lib.sh`, `docs/scripts/lanework.md`, `writing.md` and `tests/smoke.sh` in other places: [label-card traceback](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), [stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50), [non-UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) and [shorter card writing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11). None changes `guide_words` or that line, so nothing here waits on them.

## Open calls

None.

## Recommendation

Build (sonnet): three small edits, each cheap to undo.

## Source

Notes from the reviews of [move-card --clear-waiting still works though writing.md says nothing clears it](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/acf5e31b-a1bf-4be2-bde6-58dd77e32c1f) and [A guide with no readable number, or unreadable guide files, reads as current](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866).
