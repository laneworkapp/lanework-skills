---
schema: 1
kind: comment
created:  {at: 2026-11-29T16:21:00Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T16:21:00Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Fixer round 2, branch `symlink-way` at 45bc0718: all three findings and the rules bullet are done; gates green; not merged.**

Script changes against 34fc0431: 25 lines added, 21 removed, in `lanework-merge.py`. No new code path.

- **Blocking 1, merge comment behind a symlink (measured).** `post_losses` no longer picks a comment whose folder or file `in_way` flags, and writes a fresh merge comment instead. New phase `linkmc` reproduces the reviewer's case: an outside merge comment linked at `.trash/<N>/comments/<id>`. Results:
  - N is placed whole in the trash and restamped. One merge comment in the board carries the lane-gone line.
  - The outside tree is byte-identical (checksummed), and no error text appears.
  - A second run leaves both the board and the outside tree unchanged.
  - Fail-before at 34fc0431: `an Errno, a traceback or a git error`.
- **Should fix 1, the m3 test gap (measured).** New phases `linkid` (link at `.trash/<N>/comments/<NC>`) and `linkattid` (link at `<Ideas>/<XA>/attachments/<XAT>`):
  - Each file is blocked and named, e.g. `"N new" \`comments/<NC>/index.md\` (a symlink \`.trash/<N>/comments/<NC>\` stands where a folder goes)`, with exit 1.
  - Both pass at 34fc0431. Both fail under the reviewer's literal m3 (`range(b + 2, len(segs) - 1)`) and under a skip-only-the-file's-folder variant, on a scratch copy: `written through the symlink, outside the repo`.
- **Should fix 2, symlink at a file (measured).** Changes:
  - `in_way` now also returns the path itself when it is a symlink, live or dead.
  - `place_gone` checks every file of the card first: a symlink at any of them keeps the card whole.
  - `disk_homes` no longer counts a symlinked `index.md` as a card home.
  - `why_way` says "where a card file goes".
  - New phases `linksame` (same-bytes link at `.trash/<N>/comments/<NC>/index.md`), `linkindex` (live, other bytes, `.trash/<N>/index.md`) and `deadindex`. In each, the card stays whole in Approved, nothing is staged as `120000`, the link and the outside file are unchanged, the report says `(the whole card: a symlink \`<that path>\` stands where a card file goes)`, and a second run changes nothing.
  - Fail-before at 34fc0431: linksame `a symlink staged: 120000 …`; linkindex and deadindex fail because the report doesn't name the symlink.
- **Notes 1 and 2 are covered by the same change.** This was measured with the reviewer's harness on a scratch copy, 12 variants. Every one left the target and outside trees unchanged, staged 0 entries as `120000`, and changed nothing on a second run.
  - Note 1: a live link at `<Ideas>/<EB>/index.md` now reads `Not restored against a delete: "EB base" (a symlink \`<Ideas>/<EB>/index.md\` stands where a card file goes)`.
  - Note 2: a link at a conflicted card's own `index.md` (Y) is now left unmerged: `Left unmerged, untouched: "Y base" (a symlink \`<Ideas>/<Y>/index.md\` stands where a card file goes)`.
- **`rules.md` § Limits:** the bullet now covers a plain file where a folder is needed, and a symlink where a folder or a file is needed. Text added: "…or a placed card's file (a symlink there) → the card stays whole. A merge comment behind a symlink: never appended to, a fresh one written." README Sizes: rules.md 2,117, total 2,496.

Runs, all exit 0:
- All 15 `merge-case.sh` modes; `blocked` now has 19 phases.
- `smoke.sh --only merge,label_kinds`: `smoke: 43 passed (sections: merge, label_kinds)`.
- `smoke.sh --only static,headers,usage_guard,cite_as,plugin,release_gate,lint_symlinks`: `smoke: 35 passed (sections: static, lint_symlinks, headers, release_gate, cite_as, usage_guard, plugin)`.
- `check-sizes`: 59 rows, 0 wrong. `check-refs`: 270 references, 0 missing.
- Ordinary merges against `main`: each pass's repo was copied and `main`'s script run on the copy, across 14 modes. 40 of 40 reports and exit codes were byte-identical.

Left out or not checked:
- The full smoke.
- The validator's stderr summary still prints an absolute schema path when validation fails (Note 3, unchanged from before).
- `rehome_card` still skips, unnamed, a link sitting at an orphan's destination file.
