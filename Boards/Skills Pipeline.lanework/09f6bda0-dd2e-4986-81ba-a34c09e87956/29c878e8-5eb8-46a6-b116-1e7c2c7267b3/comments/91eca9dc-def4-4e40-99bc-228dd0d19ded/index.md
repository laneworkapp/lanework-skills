---
schema: 1
kind: comment
created:  {at: 2026-11-28T23:57:03Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-28T23:57:03Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Built and green on branch `lane-added` at `d2d75c63`: a card git finished into a deleted lane is now placed by the `gone_home` rule, a lane folder kept by untracked files is named in the report, and a hand-made file at a trash path is kept beside. Both gates exit 0.**

## What changed

- `skills/merge/scripts/lanework-merge.py`
  - New `place_gone`: the one helper that moves a card out of a deleted lane. `gone_home`, `git mv` for tracked files, untracked files carried along (never over a file), restamp plus `LANE_GONE` on a trash arrival, the merge comment, the lane prune, the "Placed out of a deleted lane" note. `restore_deleted`'s lane-gone block now calls it, passing its writes in as `fill`.
  - `rehome_card`: a card whose one `index.md` home is in a lane that is on neither disk nor index and that a commit deleted (`lane_deleted`) is placed through the helper. The other location is `earlier_place`: the parent of the commit that added its `index.md` there, searched from the other side, then `HEAD`. Its orphans then follow it. If the uuid has a second `index.md` on disk, the card is left alone and listed under "Not re-homed". After a re-home, the emptied deleted lane's folder is pruned.
  - `keep_beside` (decision 3): on a trash arrival, an untracked file at a path the pass writes that is not this document is renamed to `<name>.local.<ext>` and named in the report. Called from `process_card`, `place_gone` and the restore `fill`.
  - `cmd_resolve`: the no-operation report now carries "Placed out of a deleted lane: … Staged, not committed: commit it.", the new "Left on disk: the deleted lane "<title>" …" sentence (exit stays 0), and the "kept beside" sentence.
- `skills/merge/references/rules.md`: a new Placement row for the case git finishes on its own; the "Left on disk" sentence under How it runs › Pass; the keep-beside rule in Limits.
- `skills/merge/SKILL.md` step 2: the reason to run the pass after git finishes now also names a card left hidden in a deleted lane.
- `README.md` § Sizes: merge 379 / 1,889 / 2,268.
- `tests/merge-case.sh`: new mode `laneadd`. `tests/smoke.sh`: its `ok` line, beside `lanegone`.

## Fail-before

`laneadd` run against the unchanged script at `2e5855a0` (the same `skills/` and `tests/` as `0936f00e`; `git diff --stat 0936f00e 2e5855a0 -- skills tests` is empty):

    merge-case (laneadd): merge: N is not in .trash/ (./<Approved>/<N>)

That is the card's observable: N is still in the Approved folder, which has no `index.md`. It passes after the fix.

## Gates (run from the worktree at the same time, in the background)

- `smoke.sh --only merge,label_kinds`: `smoke: 42 passed (sections: merge, label_kinds)`, exit 0. Item 11 is the `laneadd` line.
- `smoke.sh --only static,headers,usage_guard,plugin,versions,cite_as,release_gate`: `smoke: 28 passed (sections: static, versions, headers, release_gate, cite_as, usage_guard, plugin)`, exit 0.
- Before that, all 14 `merge-case.sh` modes run one by one (merge, rebase, nodriver, clean, rebasemove, dirty, appside, delete, deleteadd, stamps, interrupt, reactions, lanegone, laneadd): 14 ok, exit 0.
- `check-sizes.sh`: 59 rows, 0 wrong. No `__pycache__` in the worktree.

## Done when, and how each was shown (all measured by `laneadd`)

The test runs five phases: a merge git finishes, a merge stopped on K and G1, a rebase, a cherry-pick, and a merge with an untracked file.

- **Added card → `.trash/<card>`, restamped, with the comment.** N was added to Approved, which the other side removed. In every phase it is whole in `.trash/N` with its body, restamped later than every side and signed `session: "merge"`, with one merge comment carrying the lane-deleted line.
- **Moved card → back to its live lane, no restamp.** XM (a bare move), XE (moved; the other side edited it in Ideas) and XB (moved and edited) are back in Ideas. None has a merge signer or a merge comment. XE keeps A's edit and XB keeps B's.
- **Card added to a lane trashed whole → that trashed lane.** NT lands in `.trash/<Active>/NT`.
- **No-operation report names each placement as staged.** Checked: "Placed out of a deleted lane: …" plus "Staged, not committed: commit it.", and `HEAD` is unmoved. Each card is named with its destination ("to Ideas" / "to the trash").
- **No empty folder for a deleted lane.** No Approved or Active folder is left, including after C4's comment was re-homed out of Approved.
- **A lane folder kept by an untracked file is named.** In the untracked phase the report has the exact sentence naming "Done" and `draft.txt`. The file is unchanged and the only one there, and the exit is 0.
- **Validator.** It reports `index-less identity folders 0` in phases 1 to 4, and 1 in the untracked phase.
- **A second run changes nothing.** In every phase, a second run leaves the hash of every board file plus `git ls-files -s` the same, and prints no new placement.
- **A hand-made `index.md` at `.trash/<card>` survives as `index.local.md`.** In the stopped phase, a `PERSONS-OWN` file at `.trash/G1/index.md` ends up in `index.local.md`, the card is in `index.md`, and the report names it. `rules.md` states the rule once, in Limits.
- **One shared helper.** `restore_deleted` and the new placement both call `place_gone`. `deleteadd` (E6 to the trash) still passes.
- **Mode listed and smoke passing.** `laneadd` is in `merge-case.sh`, and the smoke line is above.

## Different from the card

- **Hand-made `index.md` at the trash path of a card the helper moves.** That file is a second `index.md` for the uuid on disk. So decision 1's "two homes" rule applies: nothing is moved, the card is listed under "Not re-homed", and the file is untouched. Decision 3's rename covers it only when the pass writes there: `process_card` (G1, tested), and the helper's or restore's writes of other files. I first tested it on N and hit this; the test now covers G1 only.
- **The keep-beside rule is in Limits, the "Left on disk" sentence under How it runs › Pass.** `rules.md` had no overwrite entry in Limits and no Report section, so nothing was replaced.
- **A card carried into a trashed lane copy (NT) counts as a trash arrival.** It is restamped and gets a comment, as `process_card` already does for `.trash/<lane>/<card>`.
- **Untracked files inside the card folder move with it.** `restore_deleted` used to move only the orphan's tracked files.
- **When no commit deleted the lane folder,** the report names it as "the lane folder `<name>`", not "the deleted lane".

## Not checked

- The helper's keep-beside path for a non-`index.md` file (for example, a hand-made comment file in `.trash/<card>`).
- The "Not re-homed" case for two homes, beyond reasoning.
- A rebase stopped partway with a placement in it; the second-run note covers it.
- The rebase of B onto A, and a cherry-pick of A's delete onto B.
- The `.local2` counter.
- The full smoke (`braces` included) is left to the lead.

## Changelog draft

Cards added to or moved into a lane someone deleted no longer vanish after a merge: they return to their old lane or the trash.
