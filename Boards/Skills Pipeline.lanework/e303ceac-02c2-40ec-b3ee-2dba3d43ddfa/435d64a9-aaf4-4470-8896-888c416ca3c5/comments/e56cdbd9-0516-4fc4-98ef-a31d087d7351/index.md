---
schema: 1
kind: comment
created:  {at: 2026-12-02T16:38:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T16:38:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. The strict question format is on `main`.

- **Built**: on a board whose guide is v130 or later, a question is a comment with the `ask` key, written only by `post-ask.sh` or `file-question.sh --ask`. Who is asked and the options live in the key, and the body is plain prose. `lint-ask.sh` checks the key by the app's rules with the same reason codes, and all 49 shared cases pass. A body that still opens with the asked handle or carries an options list is refused before anything is written.
- **Below v130**: every writer and lint behaves as v0.12.0 did. Compared against a v0.12.0 tree: `file-question.sh` 162 runs, `post-ask.sh` 300 runs, `lint-ask.sh` 282 runs, 0 differences.
- **Reviewed**: rejected in rounds 1 and 2, approved in round 3. The two notes from round 3 were fixed afterwards and read by the lead, not reviewed again.
- **One late fix by the lead**: the first full smoke failed in the `versions` section, because a lint mode was named in a way that reads as a guide version. It is now `--old-form`, with no change in behaviour.
- **Evidence**: full smoke on the rebased branch, six parallel groups, all exit 0, 499 passed (62, 119, 88, 137, 67, 26). `main` had 504: the cases for the handle-free reading are gone with that reading.
- **Not covered**: no app build that reads the key is installed here, so nothing was checked in the app. The repo's guide stamp stays at v128 and moves on its own card.

Changelog: Questions to the owner now carry their options in a checked `ask` key the app draws as buttons, so a malformed question can no longer be posted.
