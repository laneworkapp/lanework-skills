# Merge rules

The single source for what `scripts/lanework-merge.py` does.

## Principle

**Content merges, state picks a winner.**

- Content = bodies, comments, labels, attachments: kept from both sides, in place or in a merge comment.
- State = lane, `order`, a card's priority label, `waiting`, trash: the side with the later `modified.at`. Equal stamps → ours.
- Every side of a board document is read through `lanework/scripts/frontmatter.py`: the written form, values as the validator reads them. Ours or theirs outside it (a comment, a quoted or spaced key, a key twice, an anchor, a block scalar, a blank line, not UTF-8…) is refused, never read: the conflict stays, named with the side, line and rule. A base outside it merges as no base (table below). The report prints the remedy per operation and side; never a history-rewriting command (amend, fixup, autosquash, rebase of existing commits). Merge (either side), rebase ours, cherry-pick ours, an unrestampable trash arrival → abort, fix the line in a new commit on that branch, run it again. Rebase theirs (your replayed commit) → abort, fix in a new commit, `git merge <upstream>` instead. Cherry-pick theirs → abort; that commit cannot be picked as it is: report it.
- Lines stay as written. A key the merge composes is one side's lines when that side already holds the result, else written by `frontmatter.py`'s `emit_key`; a result the written form cannot hold (an entry key the writer must quote) → the later side's lines, the earlier side's in the merge comment (a lane or board: under its merged-from heading). Frontmatter lines take ours' line end (LF or CRLF); a body keeps its bytes; no line end is added after a closing `---`.
- No conflict marker survives. The board validates after every merge. A retired key (a `DEPRECATED` line) already on either side's commit is left as written and does not fail it (`lanework/references/writes.md` § Every write).
- **Stop on loss**: a merge that loses nothing finishes with no stop. One that would lose text stops, so the pass keeps it on the board.

Every rule is 3-way against the merge base: a key changed on one side only → that side, as git would. The tables apply only when both sides changed the same thing.

## Content (one file, both sides changed it)

| what | result |
|---|---|
| `modified` | the later stamp, `at` and `by` together. Any form the schema's `timestamp` allows; no zone → UTC (YAML 1.1) |
| `title` | later wins; the other title in the merge comment (an attachment's: named by its id). A lane or board title: the earlier inline, `Earlier title: "…"` under this merge's own merged-from heading, whatever headings earlier merges left in the body |
| `labels`, board `config.labels` values | union, by `text` within a kind. A removal on one side holds |
| a comment's `reactions` | union, by `emoji` and `by.name` (no `by` = the owner). A removal on one side holds. No reaction restamps `modified`, so no side is later; an entry both sides changed → the later side's, ties ours. Not a list on a side → later wins |
| single-valued label kinds: priority, any kind the board marks `single` | state: the later side's entries of that kind, whole. A board `index.md` outside the written form → priority alone |
| `order`, `waiting`, `hero`, `collapsed`, any other key | later `modified` side wins |
| `created`, `schema`, `kind`, `id`, tracker keys | ours |
| a `labels` or `config` value of the wrong type in accepted syntax (`labels: x`) | read as empty: its text is not kept (see Limits) |
| ours or theirs outside the written form (any key) | refused: driver → ours, exit 1, side, line and rule on stderr; pass → the path left unmerged and untouched, named in the report, exit 1 |
| the base (the old version) outside the written form, or not UTF-8 | merged as if there were none: ours whole, the other side's whole file in the merge comment (lane or board: under this merge's heading), its line saying the old version could not be read, with line and rule. The driver stops for the pass |
| card body | later wins; the earlier body whole in the merge comment, in a `markdown` fence |
| a comment's `index.md` | later `modified` wins; the other body in a merge comment on the card |
| a comment's `ask` | later `modified` wins, the key whole (a question is one unit; its labels are what answers match). A differing earlier `ask`, a removed one included, whole in the merge comment, in a `markdown` fence. A removal against a later edit: the edit stays, nothing lost. Equal stamps → ours, theirs is the key in the merge comment (in a rebase, ours is the upstream) |
| a relation's `index.md` (`relations/<uuid>/`, `relations/.trash/<uuid>/`) | as a comment: later `modified` wins, `rel` and `to` included; the other body, and an earlier `rel` or `to`, in the merge comment, named by the relation's id |
| lane or board body | no thread to hold a loser: git's clean 3-way merge (`git merge-file`). Overlapping edits → both inline: the later body, then the earlier under `## Merged from the earlier edit (<stamp>)`. Nothing is lost, so no stop |
| an attachment blob | ours; theirs copied beside it as `blob.theirs.<ext>`, named in the merge comment. `thumb.*` → ours |
| any other board file | ours; theirs beside it as `<name>.theirs.<ext>`, named in the report |
| `CLAUDE.md`, `AGENTS.md`, `.agentguide/*`, `.schema/*`, `.bin/*`, `.gitignore` | the higher version line wins, whole file. No version line (the schema JSON) → ours |
| `.log/*` | union of lines, sorted by stamp. These should never be committed |

## Placement (tree level, after git stops)

The pass matches cards by uuid across base, ours and theirs, not by git's rename guess.

| what | result |
|---|---|
| moved to different lanes on both sides | later `modified` decides lane and `order` |
| moved on one side, edited on the other | the merged content at the new path |
| moved on one side, a comment or attachment added on the other | git leaves the new file behind, in a folder with no `index.md`, and finishes. The pass moves it into the card, staged, even after the merge. The card's home is read from disk; where git and the disk disagree (a move not yet committed), the card is skipped and named in the report |
| trashed on one side, edited on the other | later `modified` wins: a later trash stays trashed carrying the edit; a later edit restores the card to the lane it held at the base (or the editing side's lane) |
| trashed on both | trashed once |
| same uuid added on both sides | ours; theirs' whole file (keys and body) in the merge comment |
| deleted for good (`rm`) on one side; on the other, a file of the card edited (a comment's alone included), a comment, attachment or relation added, or the card moved (into `.trash/` included) | the surviving side's whole card, where that side put it: every file, its own removals and additions held. The merge comment says the other side deleted it. A file removed inside a card both sides kept: 3-way, as above. Only an addition: git finishes, leaving the new file in a folder with no `index.md`; `merge-board.sh` restores it after git finishes, staged. Survivor = the first tree holding the card's `index.md`: in an operation, its other side then `HEAD`; else a parent of a merge `HEAD`; then the parent of the last commit that deleted the card's `index.md`. Never overwrites a file. Its lane gone: as the row for a card's lane gone, named in the report. Its files in two folders, or no tree holding its `index.md` → skipped, named in the report with the reason |
| git paired two different cards by similarity (a delete plus an add) | refused: `created` differs. The pass rebuilds both cards by uuid |
| card's lane gone on the winning side (trashed, or removed outright) | the lane's trashed copy, else the other location when its lane is live or it is in `.trash/`, else `.trash/<card>`. Never a lane folder with no `index.md`: the app skips it. Into `.trash/` where no tree had it there → `modified` restamped now by the merge signer (tops the trash; its lines alone change), the merge comment and the report say its lane was deleted. Its `index.md` outside the written form → never restamped: a conflicted card stays unmerged, a placed one stays where it is, named. The emptied lane folder is removed |
| a card added to, or moved into, a lane the other side deleted (git finishes; the card's `index.md` sits in a lane folder whose `index.md` is on neither disk nor index, and the latest commit adding or deleting that `index.md` deletes it) | found by `merge-board.sh` after git finishes, placed as the row above: the other location = its place in the parent of the commit that added its `index.md` there (searched from the operation's other side, then `HEAD`); a new card has none → the trash. Back in a live lane: no restamp, no comment. No operation in progress → the comment says only that its lane was deleted. Its files, untracked ones too, move with it; a file already at the new place: same bytes → the source dropped, the copy staged when the source was tracked; different, or not a regular file → both kept and named in the report, on every run, so the lane folder stays. Staged, named in the report. Its uuid's `index.md` also elsewhere on disk → left in place, named as still hidden, both folders given. Its board's `index.md` gone → nothing placed. The emptied lane folder is removed, after a re-home too |
| uncommitted local edits in a card the pass rebuilds | carried as ours, 3-way against theirs, staged, named in the report. Never erased. Only git's own conflict output (`<<<<<<< `, `=======`, `>>>>>>> ` lines, in order) is not an edit |
| any other unmerged board path | ours, named in the report. The merge always finishes |

## The merge comment

- One record per card that lost anything; none when nothing was lost.
- Stamp: `by: {name: claude, kind: agent, model: <model>, session: "merge"}` with `--model` (or `LANEWORK_MERGE_MODEL`), else `name: merge`.
- Line 1: **Merged two edits to this card.** Then a list, one line per loss and where it is kept. Then each losing body or comment in a `markdown` fence.
- Written by the pass at the card's final path, staged with the resolved card and its `blob.theirs.*` files.

## How it runs

- **Driver** (`merge=lanework` on `**/*.lanework/**`): every pull, merge, rebase and cherry-pick, no agent present. Writes only the merged file git hands it, never anything else.
  - Nothing lost → exit 0, git carries on.
  - A loss, or a trash against a possibly later edit → the merged file with no markers, exit 1: git stops, and the pass keeps the losing side. Git may move the card or finish the operation without the pass, so nothing is ever written in place.
  - A side outside the written form, or any error → ours, exit 1. Never a half merge.
- **Pass** (`merge-board.sh`): reads base/ours/theirs from `MERGE_HEAD` (base = `git merge-base`), or `REBASE_HEAD` / `CHERRY_PICK_HEAD` (base = its parent). Rebuilds each card with an unmerged path from the three trees, applies both tables, writes every final file before it removes any path (an interruption leaves a second copy at worst; a rerun resolves it), writes one merge comment per card, re-homes files a move left behind, restores a card deleted against an addition, `git add`s only what it touched, runs each board's `.bin/lanework-validate.py` (none there: `.schema/bin/`): fails a board on a validator failure, or on more copies of a `DEPRECATED` line than `HEAD` and the operation's head hold together, so on one neither has (keyed by document, a card's lane dropped, pointer numbers as `N`; a side that cannot be read counts none, named on stderr), checked only when one prints; one already there → `validates (N documents); K retired keys were already on it, left as written`, exit 0. Never commits. With no operation in progress it only places, re-homes and restores.
  - A lane folder with no `index.md` kept by files git does not track → the report says `Left on disk: the deleted lane "<title>" still holds files git does not track (<files>); the app skips that folder, so move them into a card or delete it.` Title: the lane's `index.md` in the parent of the deleting commit; none → the folder's name. Files untouched; exit stays 0.
- **Install**: the rule goes in the repo's `.gitattributes` (committed: it travels). The driver is registered per clone in `.git/config` as `python3` from `PATH` running a copy in the git dir (`$(git rev-parse --git-common-dir)/lanework-merge/`, one for every worktree of the clone), with `frontmatter.py` beside it, so an interpreter upgrade, a moved repo or an updated skill can't break it. The pass refreshes both. A copy with no usable module beside it (an older install) refuses with one line, exit 1: git keeps the conflict until the pass runs. A clone without it sees plain git markers until the pass runs; the pass resolves those too.

## Limits

- A side that never restamped `modified` loses state ties to the side that did.
- Values are compared type-strictly (`true`, `1` and `1.0` differ). A composed `labels`, `reactions` or `config` is written from its values: a bare `yes` comes back `true`, `0x1F` `31`, `1.10` `1.1` (the same values, respelled).
- A side that removes its last `labels` key skips the union (the other side's addition is gone, or the removal undone); `config` likewise. A value of the wrong type reads as empty.
- A clone with no `python3` on `PATH`: the driver can't run, git keeps ours with no markers and stops; the pass resolves it.
- No merge base (squash, shallow clone) → ours wins every both-changed file, the other side in a merge comment.
- With no readable old version (none, or one outside the written form), ours is kept whole and the other side's edits are not applied, only kept: a label or reaction the other side removed is still there, one it added is only in the merge comment.
- In a rebase, ours is the upstream: ties and the ours-rows go to it.
- Criss-cross merges: each clone that merges posts its own merge comment, so one loss can appear twice.
- A GUI git client may run with a `PATH` that lacks `python3` (a Homebrew one included): the driver can't run there, so see the no-`python3` line above.
- A restore with `HEAD` not the merge (a rebase, a cherry-pick, a fast-forward, a commit after the merge) reads the parent of the deleting commit: the deleting side's last version plus the added files, not the base. An edit the deleting side made before deleting comes back with it; so does a file the adding side removed.
- A file already at a `.trash/<card>` path a trash arrival writes, untracked and not that document (its `created` differs, or it has none), is never overwritten: renamed beside it, `<name>.local.<ext>` (`index.local.md`), named in the report. Same bytes or same `created` (an interrupted run's leftover) → overwritten. Only a hand-made file can be there: the app hides a card whose lane has no `index.md`.
- A plain file where the pass needs a folder, or a symlink (live or dead) where it needs a folder or a file, below the board folder (any place it writes, moves, re-homes or restores to) is never moved, overwritten, staged or written through: the card's files it blocks stay where they are, named in the report with the reason and that path, board-relative, on every run. Above the board folder: never looked at. Blocking the card's folder, the merge comment a placement writes, or a placed card's file (a symlink there) → the card stays whole where it is. A merge comment behind a symlink: never appended to, a fresh one written. A restore → none of it. A conflicted card → left unmerged and untouched, the rest resolved; the report then says not to commit. Exit 1 while a path stays unmerged or the left files make a second identity.
- Re-homing moves tracked files only. An untracked file left in an orphan folder (an unposted draft) stays there: the folder stays as a second identity, so the board fails validation and the pass exits 1.
- A rebase whose later pick moves a card leaves an earlier pick's merge comment behind until the second run in `SKILL.md` step 4.
