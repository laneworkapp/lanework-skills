---
schema: 1
kind: comment
in-reply-to: e7570771-d6f5-4ebb-8a89-a34769ca1fa6
created:  {at: 2026-11-29T04:22:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T04:22:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: APPROVE.** The one contradicting line is fixed, the other hunks touch no skill text, the kept fixtures are still the newest of their shapes, and the gates pass; two notes.

- **Stance**: standard
- **Round**: 1
- **Card**: [Guide moved to v125: read the skills against it and move the stamp](lanework://09f6bda0-dd2e-4986-81ba-a34c09e87956/b227253e-6d2e-4401-b00e-b05c30eac331)
- **Branch**: `guide-v125` at `afa0dfe5`

**Blocking**: none.

**Notes**

1. `skills/lanework/references/board-kinds.md:28 @ afa0dfe5` "(newer, `days: 2`)": correct against the v125 guide (`op: newer`, `days` a whole number), but it names `op` only by its value. Writing `(`op: newer`, `days: 2`)` would show both keys. Never blocks.
2. `tests/fixtures/app-writes/README.md @ afa0dfe5` "a quoted human stamp": true of the comment, not of card moves, whose `created` is an agent stamp. The sentence lists the shared shape per kind loosely. Never blocks.

**Checked**

- **Line 28**: read against the guide's lane `filter` section. Keys `by: modified`, `op: newer`, `days: 2` are all valid. It still reads with `group` by `modified` and the cited section. Telegraphic and unambiguous.
- **Retired forms**: grepped `skills/` and `tests/` for duration `value: Nd`, `[0-9]+[mhdw])`, `op: equal|not-equal` with `any|none`, "four date presets", `title-lines`, "newer than". None left outside `heal-board.py`, which names them as the H18 and H19 rewrite inputs, and its heal fixtures.
- **Guide v122 to v125**: v122 taken from an app-repo history blob via `git show` only; diff against the on-disk v125 guide has 6 hunks.
  - Line 1: version stamp. Affects the repo `CLAUDE.md` stamp only. Done.
  - After line 176: new `title-lines` paragraph. No skill text mentions it, and no script writes it. Unaffected.
  - Line 266: filter example `value: 1d` to `days: 1`. No skill restates it. Unaffected.
  - Lines 269 to 278: date clauses move to `days`, plus `due` `within` and `overdue`. Only `board-kinds.md:28` restated this. Fixed.
  - After line 293: attachments clause `{by: attachments, value: true}`, retired `op` forms. Only `heal-board.py` (H19, already ported) and its fixtures. Consistent.
  - Lines 305 to 306: Filter submenu wording. No skill restates it. Unaffected.
- **Fixtures**: each of the 4 fixture kinds `cmp`s equal to `git show <sha>:<path>` for the commits its README row names, `before` and `after` (old board path before the rename for lane, title edit and comment). Scan of 158 commits touching the board since the v120 copy found 20 card writes and 29 comment writes with an unstamped `modified`, and no lane-level app write. The `stack`, `presentation` and `width` lane keys appear once, in an agent-stamped lane file, so not an app write. Card writes carry `schema, kind, title, order, labels, created, modified` in the title-edit fixture's order (the card-move fixture has no `labels`, the title-edit fixture has them in the same place). Comments carry `schema, created, modified, kind, [in-reply-to]` with no final newline. No newer write of a different shape. The new README sentence is true.
- **Stamps**: repo `CLAUDE.md` has guide v125, heal v9, schema v1. No guide version string under `skills/` (grep).
- **Gates** (worktree root): `bash tests/smoke.sh --only merge,label_kinds,versions,release_gate` last line `smoke: 49 passed (sections: merge, label_kinds, versions, release_gate)`; `bash tests/check-refs.sh` last line `check-refs: 270 references, 0 missing`, exit 0 on a separate rerun. The smoke exit code was not captured on its own (the capturing shell printed it empty); the whole background command exited 0.
- **Not checked**: full smoke; `release_gate` against the on-disk v125 guide (the worktree's committed board is v114).
