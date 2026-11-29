---
schema: 1
kind: comment
created:  {at: 2026-11-29T03:47:53Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T03:47:53Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Fixer: built on `blocked-folder` at `b4fd3408`. A plain file where the pass needs a folder no longer half-places a card: the card is named with the reason and left whole, or placed with only the named files left behind.**

Shape: one helper, `in_way(repo, p)`, returns the nearest existing ancestor of `p` when it is not a folder. It is checked before every write in `place_gone`, `rehome_card`, `restore_deleted` and `process_card`. The reason text comes from `why_way`, and the entries reuse `blocked()`, which now takes a reason and a report key. Also changed: `merge/references/rules.md` gets one Limits bullet, and README Sizes is updated for it (rules.md 2,065, merge total 2,444).

**Fail-before (measured).** New mode `tests/merge-case.sh <dir> blocked [phase]`, run one phase at a time against the unchanged script. Each phase failed with `merge-case (blocked): <phase>: an Errno or a traceback`:
- comments: `Not re-homed: <card8> ([Errno 20] Not a directory: '…/.trash/<card>/comments/<id>')`
- card: `Not re-homed: <card8> ([Errno 17] File exists: '…/.trash/<card>')`
- attach: `Not re-homed: <card8> ([Errno 20] Not a directory: '…/<lane>/<card>/attachments/<id>')`
- restore: `Not re-homed: <card8> ([Errno 20] Not a directory: '…/<lane>/<card>/attachments/<id>')`
- stopped: `Traceback (most recent call last):` … `FileExistsError: [Errno 17] File exists: '…/<lane>/<card>/comments'`

After the fix, all five phases pass. Each one asserts: no `Errno` and no `Traceback`; the plain file `cmp`-equal to what was placed; where the card's `index.md` is; the report names the card's title and the reason; a second run leaves the files and the index unchanged.

**Done when**
- No variant prints `Errno` or a traceback. **Measured** for the 5 harness phases, plus 2 ad-hoc runs: a re-home into a moved card in a live lane, and a restore whose trash folder is a plain file. The other variants in the card's table were **not run**.
- Stopped merge with one blocked card: every other card is placed and the report does not say the merge is ready to commit. **Measured**: Y merged with its merge comment, K still unmerged, exit 1. The phase asserts the report does not contain `Nothing is committed: commit the merge.` K is resolved first, so the run also shows the pass carries on past it.
- Blocked card: whole in its old folder, or placed with only the named files left behind, and the report says which. **Measured**:
  - comments and card: `index.md` only in `<Approved>/N`.
  - attach: `index.md` only in `<Ideas>/XA`; its attachment files are left in Approved, byte for byte, and named one by one.
  - restore: no `index.md` written; the added comment is left where it was.

**Report text each variant now prints** (ids shortened)
- comments: `Left in a deleted lane, a different file already at its new place: "N new" (the whole card: a plain file `comments` stands where its merge comment goes); both are kept, so that lane folder stays until you remove one.`
- card: the same sentence with `(the whole card: a plain file stands where its card folder goes)`
- attach: `"XA base" to Ideas: its lane was deleted` in the Placed sentence, then `Left in a deleted lane, a different file already at its new place: "XA base" `attachments/<id>/blob.png` (a plain file `attachments` stands where a folder goes); "XA base" `attachments/<id>/index.md` (…); both are kept, …` Exit 1, as Accepted: the left files are a second identity.
- restore: `Not restored against a delete: "EB base" (a plain file `attachments` stands where a folder goes).` This uses the real title.
- stopped: `Board merge (merge): 1 of 2 unmerged board paths resolved. … Left unmerged, untouched: "K base" (a plain file `comments` stands where a folder goes); remove that file, then run merge-board.sh again. … Nothing is committed, and 1 board path is still unmerged: do not commit yet.` Exit 1.
- re-home in a live lane (ad hoc): `Not re-homed: "Moved card" `comments/<id>/index.md` (a plain file `comments` stands where a folder goes).`
- restore into the trash (ad hoc): `Not restored against a delete: "Gone card" (a plain file stands where its card folder goes).`

**Gates** (worktree root, both exit 0)
- `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only merge,label_kinds` → `smoke: 43 passed (sections: merge, label_kinds)`
- `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only static,headers,usage_guard,cite_as,plugin,release_gate` → `smoke: 23 passed (sections: static, headers, release_gate, cite_as, usage_guard, plugin)`
- No `__pycache__` was left in the tree.

**Different from the card**
- A blocked restore restores nothing, rather than skipping only the blocked files. The card is either whole or absent, and it is named under the existing `Not restored against a delete` sentence. A partial restore would have contradicted "Restored whole".
- Each case gets its own sentence, all reusing existing phrases: the deleted-lane `Left in a deleted lane…`, a live-lane re-home `Not re-homed`, a restore `Not restored against a delete`. A stopped merge gets a new sentence, `Left unmerged, untouched`.
- With a path still unmerged, the opening line reads `N of M … resolved` and the closing line says not to commit.
- I added no per-card catch around `process_card`. The pre-check is the seam.
- I added one Limits bullet to `merge/references/rules.md`. The blocked-file line there did not cover a plain file in a parent folder.

**Not checked**
- The full smoke.
- The other table variants: `.trash/<card>/attachments`, `<lane>/<card>/comments` on a trash arrival, `<lane>/<card>` itself, and the same under the card's old lane.
- A rebase or a cherry-pick with a blocked card.
- A symlink in the way (Accepted as out of scope).

**Changelog draft**: The merge no longer stops halfway when a stray file sits where a card's folder belongs; it names the file and keeps the card whole.
