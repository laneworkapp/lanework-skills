---
schema: 1
kind: card
title: "Guide moved to v125: read the skills against it and move the stamp"
order: 4096
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T02:35:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T04:11:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T04:41:14Z
---
The board guide moved from v122 to v125. The read is done: one skill line contradicts the new guide. This card fixes that line, refreshes the app-written fixtures and moves the guide stamp.

## What the guide changed, v122 to v125

Read as a diff of a v122 guide (app repo history) against this board's v125 guide: four hunks.

| change | skill text it contradicts |
|---|---|
| date filter clauses: `days: N` (whole number) replaces the duration `value: Nd`; the old form is deprecated until heal H18 rewrites it | `skills/lanework/references/board-kinds.md` line 28: "newer than 2d" |
| `due` clauses gain `op: within` and `op: overdue` | none |
| attachments clause: `{by: attachments, value: true}` with no `op` | none |
| List lane `title-lines: 2` or `3` | none |
| Filter submenu wording | none |

Everything else in the guide is byte-identical. No script writes a filter, `title-lines` or `stack`. This also answers [079b8def](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/079b8def-d033-416a-92fa-24c7c02cfd68), which is folded into this card.

## What it touches

- `skills/lanework/references/board-kinds.md` line 28: the busy Done filter reads "newer than 2 days (`days: 2`)", so nobody writes the retired `value: 2d`.
- `tests/fixtures/app-writes/` and its `README.md`: re-copy from app writes committed since the v120 copy (owner comments and card moves exist), and update the ids in the `appside` case of `tests/merge-case.sh` if a file changes. A fixture whose newer source has the same shape keeps its bytes, and the README says so.
- Repo `CLAUDE.md`: `lanework-agent-guide v122` to `v125`.
- `README.md` Sizes rows, if the word count of `board-kinds.md` moves.

## Not in this card

- The healer port and the heal stamp: [f1b8aab3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1b8aab3-6633-480b-98d3-92d7bf5d4ebc), which also adds H18 to H20 to `writes.md`. This card builds after it merges.
- A lane-rewrite fixture with the new `stack` and `presentation` keys: the app has written such lane files on this board, but they are uncommitted owner layout, so there is no committed source yet.
- This board's `.schema/*.json` files are older than the guide (they accept `value: 2d` and the old attachments spelling, which the app's current schema marks deprecated or fails). That is the app's file set; reported to the owner in chat, not fixed here.

## Verified by

- `bash tests/check-refs.sh` and `bash tests/check-sizes.sh`: 0 wrong.
- `tests/smoke.sh --only merge` passes with the re-copied fixtures; each fixture `cmp`s equal to `git show <sha>:<path>` for the id the README names.
- Full `tests/smoke.sh` passes, and `release_gate` prints no "board is ahead of the stamp" note for the guide.
- A read of `board-kinds.md` against the v125 guide § Frontmatter, lanes.

## Done when

- `grep -rnE "[0-9]+[mhdw]\)" skills/lanework/references/board-kinds.md` finds no duration form, and the line names `days`.
- Repo `CLAUDE.md` says `lanework-agent-guide v125`.
- The fixtures README names the commit each file came from and the guide version of this re-copy.
- Full smoke exits 0 with no guide drift note.
