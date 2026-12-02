---
schema: 1
kind: card
title: "Move the skills to guide v130"
order: 1024
created:  {at: 2026-12-02T21:04:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T22:22:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-02T22:52:27Z
---
## Problem

The app rewrote this board's guide to v130 on 2026-12-02. The repo is stamped for guide v128, so the release script warns and smoke prints "the board is ahead of the stamp".

## What changed between v128 and v130

Read from the app's guide source, which has no edits after v130. This board's guide on disk matches it.

| # | version | change | the skills |
|---|---|---|---|
| 1 | v129 | A link to a board outside the project is looked up in the app's `boards.json`, by id or a prefix of 8 or more hex digits. The path can be stale, so check the folder's `index.md` id first. Never edit the file. | not mentioned |
| 2 | v130 | Only the `ask` key makes a comment a question. The body is never parsed. | followed since 0.13.0 |
| 3 | v130 | Who is asked lives in `ask.for`. A handle in the body asks nobody. | followed |
| 4 | v130 | `anyone` is the reserved handle, and the default for `for`. | followed |
| 5 | v130 | `waiting` lists the people in the ask's `for`. | followed |
| 6 | v130 | The question template is a whole comment file with the `ask` block. | followed |
| 7 | v130 | The key's exact form and the label rules. A click's answer carries `in-reply-to`. | followed, except that `work/references/writing.md` does not say the answer carries `in-reply-to` |
| 8 | v130 | Handles go only in an ask's `for`. | followed |

Two more changes are wording only.

Beside the guide:

- **Healer**: the board's healer and `HEAL.md` are still v9, the version `heal-board.py` is ported from. Nothing to do.
- **Validator**: the board's validator moved from v5 to v6 and now checks the `ask` key. `ask-key.py` gives the same verdicts. The JSON schemas and the schema version are unchanged.
- **Fixtures**: the board's history since the v128 note holds one app write, an owner card move of the shape already kept. The app's new lane layout writes are uncommitted, so they are not a source yet.

## Proposal

1. Add the `boards.json` rule to `lanework/references/finding.md`, as one short entry. No script follows a link to another board today, and none is changed here.
2. Add the `in-reply-to` on a clicked answer to `work/references/writing.md`.
3. Add a v130 note to `tests/fixtures/app-writes/README.md`: nothing replaced.
4. Bump the guide stamp in the repo `CLAUDE.md` to v130.
5. Changelog line: "Skills now follow guide v130."

Files touched: `skills/lanework/references/finding.md`, `skills/work/references/writing.md`, `tests/fixtures/app-writes/README.md`, `CLAUDE.md`, `CHANGELOG.md`, and `README.md` if a word count moves.

## Risks

Small: wording in two reference files and a stamp. No script changes, so no behaviour changes on any board.

## Done when

- Full smoke green, with no "ahead of the stamp" note.
- `check-refs.sh` and `check-sizes.sh` report nothing wrong.

## Not in scope

- Teaching any script to follow a link to another board through `boards.json`.
- Replacing the lane fixture with the app's new lane layout write. That waits until such a write is committed.
- Running the migrate script on any live board.

## Recommendation

Approve as written. The change is small, and would ship as 0.14.0: the repo counts a guide-version move as a minor bump.
