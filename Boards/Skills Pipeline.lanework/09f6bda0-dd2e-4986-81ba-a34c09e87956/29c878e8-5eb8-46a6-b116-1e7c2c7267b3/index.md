---
schema: 1
kind: card
title: "Merge: a card added to a lane the other side removed stays hidden, and the report still says validates"
order: 1024
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-28T20:07:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T23:56:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T00:26:27Z
---
When one side deletes a lane and the other side adds a card to it, moves a card into it, or edits a card it moved there, git finishes the merge by itself and the card is left in a lane folder with no `index.md`. The app skips that folder and every card in it, and the merge pass says "nothing to resolve" or "validates" and exits 0. The fix: after git finishes, the pass finds any card sitting in a lane that git deleted and places it by the rule `gone_home` already uses for a conflicted card (its earlier live lane, else the trash, on top and saying why), and the report names any deleted lane's folder still kept on disk by a person's untracked file.

## What happens

Reproduced on throwaway repos from `mktemp`, never on a board in this repo, at code `0936f00e`. The harness is the first 136 lines of `tests/merge-case.sh` (the base board, clones A and B, the driver installed), with probe modes appended. In every row, A deletes the Approved lane with `git rm -r` and B keeps it, unless the row says otherwise. N is a new card, X a card that was in Ideas at the base.

| case | what git does | where the card or file ends up | the pass's report, exit code | validator |
|---|---|---|---|---|
| B adds N to Approved; merge, either direction | finishes and commits, exit 0 | N in the Approved folder, which has no `index.md` | "No merge, rebase or cherry-pick in progress, and no file left behind by a move: nothing to resolve.", exit 0 | `index-less identity folders 1`, `failures 0`, exit 0 |
| the same, `merge --no-commit` | stops before the commit, nothing unmerged | N stays in Approved | "Board merge (merge): 0 unmerged board paths resolved. Nothing was lost, so no merge comment. Acme Pipeline.lanework validates (30 documents). Nothing is committed: commit the merge.", exit 0 | as above |
| the same, plus a card in Ideas both sides edited | stops on that card only | that card resolved; N stays in Approved | "... Merge comments on 1 card: "K base" (...). Acme Pipeline.lanework validates (31 documents) ...", exit 0 | as above |
| the same, as a rebase either way, or a cherry-pick either way | finishes, exit 0 | N stays in Approved | "nothing to resolve", exit 0 | as above |
| B moves X from Ideas into Approved | finishes, exit 0, in a merge and a rebase | X in Approved, hidden | "nothing to resolve", exit 0 | as above |
| B moves X into Approved; A edits X in Ideas | the driver merges the two, nothing lost, so git finishes, exit 0 | X, with A's edit, in Approved, hidden | "nothing to resolve", exit 0 | as above |
| A moves X into Done; B moves X into Approved | stops (`CONFLICT (rename/rename)`) | Done: the shipped fix handles it | "Placed out of a deleted lane: "X2 base" to Done: its lane was deleted.", exit 0 | `index-less identity folders 0` |
| A moves X out of Approved into Ideas, then deletes Approved; B comments on X in Approved | finishes, exit 0 | the comment is re-homed into X in Ideas; an empty Approved folder is left on disk | "Re-homed into their moved cards: 1 file of "X4 base". Staged, not committed: commit it. Acme Pipeline.lanework validates (31 documents).", exit 0 | `index-less identity folders 1` |
| A moves Approved into `.trash/` (the guide's delete); B adds N to Approved | finishes, exit 0 | N in an Approved folder with no `index.md`, next to the trashed lane | "nothing to resolve", exit 0 | as in row 1 |
| B deletes Approved; the clone that merges has an untracked `draft.txt` directly in Approved | finishes, exit 0 | the folder is kept, holding only `draft.txt` | "nothing to resolve", exit 0; with a conflict elsewhere, "validates (29 documents)", exit 0 | `index-less identity folders 1` |
| the same, plus a card in Approved that A edited | stops (`CONFLICT (modify/delete)`) | the card goes whole to `.trash/<card>`; the folder stays with `draft.txt` | "Placed out of a deleted lane: "G1 base" to the trash: its lane was deleted. ... validates (30 documents)", exit 0. The folder is not named | `index-less identity folders 1` |
| a card the pass sends to `.trash/<card>`, where an untracked `index.md` reading `PERSONS-OWN` already sits; merge and rebase | stops (`CONFLICT (modify/delete)`) | the person's `index.md` is overwritten by the merged card; an untracked `note.txt` beside it survives | "... to the trash: its lane was deleted ... validates (29 documents)", exit 0 | `failures 0` |

The app skips a lane folder with no `index.md`, and every card in it, with a load warning naming the folder (`BoardLoader`'s `.missingIndex` rule in the app). So in every row with `index-less identity folders 1`, the owner sees no card, only a warning naming a uuid.

### Why it falls through

- The shipped fix lives in `process_card`, which only sees a card with an unmerged path. Every case above that git finished on its own never reaches it.
- When git has finished, the pass runs only `rehome`. `rehome_card` acts on a card folder that has no `index.md` (an orphaned comment or attachment). A card in a deleted lane has its own `index.md`, so it is never an orphan and is skipped.
- The report validates a board only when the pass staged something in it. When nothing is staged, no board is validated and the report says "nothing to resolve".
- After a re-home, `prune` removes the emptied card folder but not the lane folder above it.

## Decided here, not asked

**1. A card git finished into a deleted lane is placed by `gone_home`.**

| option | code | what the owner sees |
|---|---|---|
| (a) leave it, as now | none | no card; a load warning naming a uuid |
| (b) the pass finds the card after git finishes and places it by `gone_home`: the lane's trashed copy, else the card's earlier place when that lane is live, else `.trash/<card>`, restamped, with a merge comment | about 40 lines in `lanework-merge.py`: a branch in `rehome_card` and one helper shared with `restore_deleted`'s lane-gone block | the card in the lane it was in before it was moved into the deleted lane, or at the top of the trash with a comment saying its lane was deleted |
| (c) as (b), but always to the trash | about 10 lines fewer: no lookup of the earlier place | as (b), except a card one side edited in a live lane also goes to the trash |
| (d) restore the deleted lane's `index.md` | already turned down on [0a7eecc5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0a7eecc5-0441-4ab5-b379-5cb971c592c3) | a half-empty lane comes back; an agent lane can start work nobody asked for |

Decided: (b). It is the same rule a conflicted card follows, so a card ends up in the same place whether or not git happened to stop, and it lands in the same place in a merge, a rebase and a cherry-pick. The details:
- **Which cards.** A tracked card with its `index.md` on disk, in a lane whose `index.md` is neither on disk nor in git's index, and which a commit in history deleted. The last condition keeps the pass away from a lane folder that never had an `index.md` (an interrupted create) and from a lane a person is deleting by hand and has not committed.
- **The earlier place.** The card's location in the parent of the commit that added its `index.md` at the deleted lane's path, searched from the operation's other side and then `HEAD`. For a moved card that is the lane it came from; a new card has none, so it goes to the trash. Measured as the right answer for the row where one side edited X in Ideas: that edit stays visible.
- **Restamp, comment, report.** As the shipped rule: a trash arrival no tree had in `.trash/` gets `modified` now by the merge signer and the merge comment line "Its lane was deleted on the other side, so the card is in the trash."; a card returned to a live lane is not restamped and gets no comment, as G3 in `lanegone`. The report carries the "Placed out of a deleted lane" sentence in the no-operation report too, and stages the move: "Staged, not committed: commit it."
- **Untracked files in the card's folder** (an unposted comment draft) move with the card, never overwriting, as `process_card` moves them.
- **Two homes.** If the card's uuid also has an `index.md` somewhere else on disk, nothing is moved and the card is named under "Not re-homed", as `rehome_card` already does when git and the disk disagree. No clean merge produced this in the runs above; a double move stops git (the rename/rename row).
- **The emptied lane folder is removed**, and only when empty, after a placement or a re-home. That closes the empty-folder row.

**2. The report names a deleted lane's folder still on disk; the exit code stays 0.**

| option | code | what the owner sees |
|---|---|---|
| (a) say nothing, as now | none | a load warning naming a uuid; the report says the board validates |
| (b) one report sentence, exit 0 | about 15 lines: after the placement, list every lane-depth uuid folder with no `index.md` on each board the repo tracks, with its files | the same warning, and a report sentence naming the lane and its files |
| (c) the same sentence, exit 1 | as (b), one more condition in the exit | as (b), and a merge that looks failed |

Decided: (b). After decision 1, only a person's untracked files can keep such a folder, and the pass must not move or delete those. Exit 1 means "a board path is still unmerged, or a board fails validation" (`SKILL.md` step 3), and neither is true here: the board validates and the merge is finished. The sentence: `Left on disk: the deleted lane "<title>" still holds files git does not track (<files>); the app skips that folder, so move them into a card or delete it.` The title is read from the lane's `index.md` in the parent of the commit that deleted it, so no lane is named by a uuid prefix; with no such commit, the folder's path relative to the board.

**3. A file already sitting at a `.trash/<card>` path the pass writes is kept beside, never overwritten.**

Today `process_card` overwrites it (the last row of the table). Only a hand-made file can be there: the app hides the card while its lane has no `index.md`, so nobody can trash it from the app.

| option | cost | result |
|---|---|---|
| (a) document it in `rules.md` Limits | no code | a person's text is lost, in a case that needs a hand-made file at a uuid path |
| (b) keep it beside | about 12 lines and one smoke row | the file is renamed to `<name>.local.<ext>` in the same folder and named in the report |
| (c) skip the card, leave its path unmerged, exit 1 | a few lines | breaks "the merge always finishes" |

Decided: (b). It follows the skill's "never lose text" principle and its existing "theirs beside it" pattern. The rename applies before writing into a `.trash/<card>` that no tree holds, to a file that is not this card's own document (its `created` differs, or it has none). A leftover from an interrupted run of the pass has the card's own `created`, so a rerun still overwrites it, as now.

## Scope

| file | change |
|---|---|
| `skills/merge/scripts/lanework-merge.py` | One helper that moves a card out of a deleted lane: `gone_home`, a `git mv` of its tracked files, untracked files carried along without overwriting, the restamp and loss line on a trash arrival, the merge comment, the lane prune, and the `lanegone` note. `restore_deleted`'s lane-gone block calls it. `rehome_card`: before re-homing orphans, a card whose one `index.md` home is in a lane git deleted goes through the helper, with its earlier place as the other location; orphans then follow it to the new home. `rehome`: prune an emptied deleted lane's folder. `cmd_resolve`: print the "Placed out of a deleted lane" sentence in the no-operation report too; the new "Left on disk" sentence; validate every board the pass wrote to, as now. The keep-beside rule of decision 3 |
| `skills/merge/references/rules.md` | Placement row "card's lane gone": add the case git finishes on its own (a card added to, or moved into, a deleted lane), found by the pass after git finishes; the earlier place as the other location; the empty folder removed. Report: the "Left on disk" sentence, exit 0. Limits: the keep-beside rule replaces the overwrite entry |
| `skills/merge/SKILL.md` | Flow step 2: the reason to run the pass after git finished also names a card added to a lane the other side deleted |
| `README.md` | the word counts for `SKILL.md` and `rules.md` in § Sizes, so `check-sizes.sh` passes |
| `tests/merge-case.sh` | New mode `laneadd`: N added, X moved, and X moved and edited, against a lane deleted outright; a lane trashed into `.trash/` against an added card; a comment re-homed out of a deleted lane (no empty folder left); an untracked `draft.txt` in a deleted lane (named in the report, exit 0, the file untouched); a hand-made `.trash/<card>/index.md` kept beside (decision 3). Run as a merge that git finishes, a merge with a conflict elsewhere, a rebase and a cherry-pick |
| `tests/smoke.sh` | one `ok "merge case: ..."` line for `laneadd`, beside the `lanegone` line |

## Risks

- **The pass now changes boards git finished cleanly, on any run.** A board that already carries a card in a deleted lane from an older merge gets that card moved on the next run. That is the intent (the card is hidden), and it is staged, not committed, and named in the report. The rule that a commit must have deleted the lane's `index.md` keeps it off folders that never had one.
- **A rebase stopped partway.** Moving a card during a stop puts the move into the commit being replayed, as a re-home does today. The second run after the rebase (`SKILL.md` step 4) catches anything a later pick adds.
- **The earlier place may be a lane the person no longer wants the card in.** It is the lane the card was in before it was moved into the deleted lane, which is the rule G3 already follows; the trash is the fallback only when there is no live earlier place.
- **Idempotence.** A second run must find nothing: the card is out of the deleted lane, so it no longer matches, and no second restamp or comment is written. The test checks file hashes across two runs.
- **Overlap with other merge work.** Any card in Active that edits `tests/merge-case.sh`'s mode list or `rehome_card` conflicts textually with this one; check the Active lane before the build starts.

## Verified by

- The probe runs above, repeated by the fixer on throwaway repos.
- The new `laneadd` mode fails first against `0936f00e` (N is still in the Approved folder), then passes.
- `tests/merge-case.sh <dir> <mode>` passes for every existing mode, `lanegone`, `deleteadd` and `clean` included.
- `tests/smoke.sh` passing in full: `bash -n`, the schema validator, `check-refs.sh` and `check-sizes.sh`.

## Done when

- After a merge, a rebase or a cherry-pick that git finished on its own, a card added to a lane the other side deleted lands whole in `.trash/<card>`, restamped by the merge signer, with the merge comment saying its lane was deleted.
- A card moved into a deleted lane, edited or not, goes back to the lane it came from when that lane is live, with no restamp.
- A card added to a lane the other side moved into `.trash/` lands in that trashed lane.
- The no-operation report names each card it placed and says the move is staged, not committed.
- No empty folder is left for a deleted lane after a placement or a re-home.
- A deleted lane's folder kept by an untracked file is named in the report by the lane's title, with its files; the file is untouched, and the exit is 0.
- After every case in `laneadd` except the untracked-file one, the validator reports `index-less identity folders 0`.
- A second run of the pass changes nothing.
- A hand-made `index.md` at a `.trash/<card>` path the pass writes survives as `index.local.md`, named in the report, and `rules.md` says so in one place.
- `restore_deleted` and the new placement share one helper.
- `tests/merge-case.sh` has a `laneadd` mode, listed in `tests/smoke.sh`, and smoke passes.
- The closing record carries the changelog sentence.
