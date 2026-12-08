---
schema: 1
kind: comment
created:  {at: 2026-12-08T16:01:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T16:01:12Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: read each input once into the stage and gate that copy; close the gate holes; settle the label and lease rows. Worktree off `dd14bb2e`, one commit per item.**

- **1, regression** (own commit): `settle-question.sh --ruling` and `--record`, `resolve-ticket.sh --resolution`, `post-comment.sh --ask` copy their input once, at the readable check, and every later reader (the `--record` greps, the gate, the append, `comment_file`) reads the copy. A refusal names the caller's argument (`input_free --as`).
- **Audit** of every file argument, by pipe and here-document: `found-board.sh --index` is read three times today (a piped template fails), so it and `--lanes` get the same copy. `file-question.sh --ask` gets one too. `lint-ask.sh` refuses a non-file cleanly (exit 2); `lint-stamps.sh`, the bodies of `file-card.sh`, `file-ticket.sh`, `file-record.sh`, `file-question.sh`, `post-comment.sh`, `start-card.sh` and `move-card.sh` already read once.
- **2, gate holes**: `input_free` on `file-ticket.sh --why`, `file-question.sh --why`, `--depends`, `--round`, its `--ask` copy, `found-board.sh` `--lanes` (before the folder is made), the title and each `--var` value; `post-comment.sh --ask` gated before any reader; `post-ask.sh --body` gated on its copy, named as given. Exit 1, nothing written, the gate's one line.
- **3, `label-card.sh`**: trace the `bad escape` to its reader and fix, or show the gate should refuse.
- **4, `lease.sh stake`** on the two nested `tags` rows: compare the validator's reading before and after; change nothing if equal.
- **Tests**: cases inside existing `sec_` functions only, so `tests/scope.sh main` stays below `full`. Content compared, not exit codes. `lib.sh` left alone: the parallel build edits it.
