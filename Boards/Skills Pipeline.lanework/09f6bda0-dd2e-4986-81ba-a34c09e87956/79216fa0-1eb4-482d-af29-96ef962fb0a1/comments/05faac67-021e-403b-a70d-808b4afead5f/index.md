---
schema: 1
kind: comment
created:  {at: 2026-11-29T16:53:02Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T16:53:02Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Fixer round 3, branch `symlink-way` at cd8acf36: a card home behind a symlinked index.md is named and never duplicated; gates green; not merged.**

What changed in `lanework-merge.py` (8 lines added, 2 removed, no new code path):
- `disk_homes` counts a symlinked `index.md` again, live or dead.
- `rehome_card` stops at the first home whose `index.md` is a symlink. It records the card under "Not re-homed" when git tracks an index.md for it, and under "Not restored against a delete" when it doesn't. The reason is the usual one, with the link's board-relative path.

New phases, each failing at 45bc0718 (measured):
- `ebdone` and `ebtrash`: EB is not restored, and its added comment stays where it was.
  - `ebdone`: `Not restored against a delete: "<EB8>" (a symlink \`<Done>/<EB>/index.md\` stands where a card file goes).`
  - `ebtrash`: the same reason, naming `.trash/<EB>/index.md`.
- `xatrash`: XA's only home stays `<Approved>/<XA>`, and its index.md is unchanged: `Not re-homed: "XA base" (a symlink \`.trash/<XA>/index.md\` stands where a card file goes).`
- Every new phase also checks that the link and its target are unchanged, no second copy appears, and a second run changes nothing.
- 45bc0718 failed each phase because the report didn't name the symlink.
- The board still fails validation in these three phases. The person's linked folder is a second identity, as with the plain-file phases. The pass itself writes nothing.

`linkindex` and `deadindex` keep the card whole and name the same link. The bucket changed: their report now reads `Not re-homed: "N new" (a symlink \`.trash/<N>/index.md\` stands where a card file goes)`.

`xa_srclink` (the reviewer's harness, scratch copy) is covered by the same change (measured): `Not re-homed: "<XA8>" (a symlink \`<Approved>/<XA>/index.md\` stands where a card file goes)`. Nothing was written; a second run was unchanged.

Runs, all exit 0:
- All 15 `merge-case.sh` modes; `blocked` now has 22 phases.
- `smoke.sh --only merge,label_kinds`: `smoke: 43 passed (sections: merge, label_kinds)`.
- `smoke.sh --only static,headers,usage_guard,cite_as,plugin,release_gate,lint_symlinks`: `smoke: 35 passed (sections: static, lint_symlinks, headers, release_gate, cite_as, usage_guard, plugin)`.
- `check-sizes`: 59 rows, 0 wrong. `check-refs`: 270 references, 0 missing.
- Dual run against `main`'s script, 14 modes: 40 of 40 reports and exit codes byte-identical. The first `deleteadd` attempt broke in the harness itself (`cp` lost a `.git/objects` folder mid-copy, as the reviewer saw); the rerun gave 5 of 5 SAME.

`rules.md` is unchanged: the bullet already says a symlink in the way is named with its path.

Not checked: the full smoke.
