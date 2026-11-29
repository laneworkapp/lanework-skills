---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:40:12Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T15:40:12Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Fixer, branch `symlink-way` at 34fc0431: fix items 1 to 3 built; gates green; not merged.**

Changed: `skills/merge/scripts/lanework-merge.py` (`in_way`, `why_way`, the "Nothing was lost" line), `skills/merge/references/rules.md` § Limits, `tests/merge-case.sh` (`blocked` mode), `tests/smoke.sh` (the blocked line's text only), `README.md` Sizes (merge rows: rules.md 2,088, total 2,467).

- `in_way` walks the folders of the path from just below the board folder down: a symlink (live or dead) or a plain file there blocks; the first missing one ends the walk. The board folder and above are never looked at, so a realpath difference above it can't matter.
- `why_way` names the blocking path board-relative, `a symlink` or `a plain file`. The `.trash`-as-plain-file case now names `.trash`.
- "Nothing was lost, so no merge comment." is left out when cards were blocked and no path resolved (`left == paths`).

Done when:
- No file outside the repo with a live symlink in the way, and no raw git error: **measured**. Phases linkcomments, linkcard, linkattach and linkstopped check that the outside folder is empty, the symlink is unchanged, and the report has no `beyond a symbolic link`, `fatal:`, Errno or traceback. Each check is repeated on a second run, which leaves the board unchanged.
- Every blocked report line names the blocking path board-relative: **measured** for every phase in `blocked` mode (13 phases: plain file at `.trash/<N>/comments`, `.trash/<N>`, `.trash`, `<lane>/<XA>/attachments`, a restore's `<lane>/<EB>/attachments` and a stopped `<lane>/<K>/comments`; a symlink at the four link places; a dead symlink at `.trash/<N>/comments`).
- A board under a symlinked parent merges as before: **measured**. In vialink, the repo is reached through a symlinked parent folder and exits 0 with N placed in the trash, restamped, with one merge comment. Its report is byte-identical to the same merge run through the real path. This one also passes on the old script: it guards against a regression and can't fail before (see below).

Fail-before on the unchanged script, one run per phase:
- linkcomments, linkcard, linkstopped: `an Errno, a traceback or a git error`. The report held `fatal: pathspec '…md' is beyond a symbolic link`, and the outside folder got a comment folder (linkcard: `comments/` and `index.md`).
- linkattach: `written through the symlink, outside the repo: ./<attachment id>`
- deadlink: the report didn't name `a symlink \`.trash/<N>/comments\``. The old text said "a plain file `comments`".
- comments, card, trash, attach, restore, stopped: the old reason text has no board-relative path (`a plain file stands where its card folder goes`; `a plain file \`<lane>/<card>/attachments\`` was `\`attachments\``).
- rerun: it fails first on the path text. Run directly on the old script, the rerun with only K left printed `Board merge (merge): 0 of 1 unmerged board path resolved. Nothing was lost, so no merge comment. Left unmerged, untouched: "K base" (a plain file \`comments\` stands where a folder goes)`.
- vialink: passes on the old script, as expected.

What the report says now (ids shortened):
- live symlink at the merge comment's folder: `Left in a deleted lane, a different file already at its new place: "N new" (the whole card: a symlink \`.trash/<N>/comments\` stands where its merge comment goes); both are kept, …`
- symlink at the card folder: `… (the whole card: a symlink \`.trash/<N>\` stands where its card folder goes) …`
- `.trash` a plain file: `… (the whole card: a plain file \`.trash\` stands where its card folder goes) …`
- symlink at attachments: `"XA base" \`attachments/<a>/blob.png\` (a symlink \`<lane>/<XA>/attachments\` stands where a folder goes); …`
- stopped: `Left unmerged, untouched: "K base" (a symlink \`<lane>/<K>/comments\` stands where a folder goes); remove that file, then run merge-board.sh again.`
- stopped rerun, only K left: `Board merge (merge): 0 of 1 unmerged board path resolved. Left unmerged, untouched: "K base" (…); remove that file, … do not commit yet.` The "Nothing was lost" sentence is gone. Control in the same phase: after the file is removed and K merges, a further rerun prints `Nothing was lost, so no merge comment.` again.

Runs: all 15 `merge-case.sh` modes exit 0 (merge, rebase, nodriver, clean, rebasemove, dirty, appside, delete, deleteadd, stamps, interrupt, reactions, lanegone, laneadd, blocked). Gates: `smoke.sh --only merge,label_kinds` exit 0, `smoke: 43 passed (sections: merge, label_kinds)`; `smoke.sh --only static,headers,usage_guard,cite_as,plugin,release_gate,lint_symlinks` exit 0, `smoke: 35 passed (sections: static, lint_symlinks, headers, release_gate, cite_as, usage_guard, plugin)`.

Different from the card:
- The vialink phase can't fail on the old script: git resolves `--show-toplevel` to the real path, so nothing above the board was ever looked at through a link. It guards the new walk and isn't a fail-before.
- Kept from before, not new: with a symlink or plain file in the way, the board still FAILS validation (duplicate identity) wherever the plain-file case did, and exits 1. The phases still pass.
- I posted no separate plan record. The lead asked for this one record only.

Not checked:
- The full smoke: not run, the lead asked for the two gates above only.
- A symlink at the written file itself (`index.md`), rather than at a folder: unchanged and untested.
- A rebase or cherry-pick stopped with only blocked cards left.

Changelog draft: Resolving board conflicts no longer writes through a symlink where a card folder belongs; the card is kept and the report names the path.
