# `merge`

Resolves git conflicts on Lanework boards without asking you. A merge driver handles most collisions as they happen, and a placement pass cleans up the rest. The rule is to keep both sides' edits.

## When to use it

When a merge, pull, rebase or cherry-pick leaves conflicts under a `.lanework` path, or when you say things like "merge the board", "resolve the board conflicts" or "install the board merge driver". It is invoked by those requests, not by a slash command. It also helps after a pull that git finished on its own, since a comment posted on a card the other side moved can be left behind.

## What it does

1. If the merge driver is not set up in this clone, the agent installs it. That adds a rule to `.gitattributes`, and you are told to commit that file so it travels. The driver itself is registered in this clone only, as a copy kept inside the git folder, so each clone needs the install once. If you installed it in an earlier version, install it again.
2. It runs the placement pass over every unmerged board path. The pass resolves each, writes merge comments, stages what it resolved, moves files a card move left behind into their card, and validates each board.
3. It relays a one-paragraph report. If a board path is still unmerged or a board fails validation, it says which.
4. It stops. The merge commit, `git rebase --continue`, and committing a re-home are yours.

After a rebase finishes, the agent runs the pass once more and you commit the re-home, because a later pick that moves a card can leave an earlier pick's merge comment behind.

### How things are decided

Content merges and state picks a winner. Where both sides changed the same thing:

| What | Result |
|---|---|
| Card body, titles | The later `modified` stamp wins (a stamp with no time zone counts as UTC). The other body or title is kept in a merge comment on the card |
| Labels | Both sides' labels are kept. A removal on one side holds |
| Priority and other single-valued label kinds | The later side's entries |
| Lane, `order`, `waiting`, trash | The side with the later `modified` stamp. Equal stamps go to your side |
| Comments and relations | The later wins; the other is kept in a merge comment |
| A question's options (its `ask`) | The later side's question stays whole, with its buttons. The losing version is kept in the merge comment, so nothing is lost |
| Lane or board body | Merged like text; overlapping edits keep both inline, under a heading |
| Attachments and other files | Yours stays; the other side's copy sits beside it, named in the comment or report |

A card moved to different lanes on both sides goes where the later stamp says. A card trashed on one side and edited on the other follows the later stamp. A card deleted for good on one side and edited on the other comes back whole from the side that kept it, with that side's own removals and additions, and the merge comment says the other side deleted it. Files added to a card that the other side moved are placed into it. Local uncommitted edits in a card the pass rebuilds are carried over, never erased. The app's guide, schema and `.gitignore` take the higher version. If the pass is interrupted, run it again and it finishes the job.

One merge comment is written per card that lost anything, opening with **Merged two edits to this card.** It lists each loss and where it is kept, with losing text in a fenced block. A merge that loses nothing writes none.

## What it changes

Board files in the working tree, and the staging area for what it resolved. It never commits, and never edits conflict markers by hand. Conflicts outside boards are left for you and listed. The driver writes only the merged file git hands it.

## Good to know

- The board's guide wins over these rules.
- A card carrying a merge comment is not treated as unleased work.
- A board file whose frontmatter is not in the form the app and the scripts write (a `#` comment, a quoted key, a key written twice, a blank line, and so on) is never read by the merge. Its conflict stays, and the report names the side, the line and the rule. The report prints what to do for the operation and side. Usually that is: abort, fix the line in a new commit on that branch, and run the operation again. When the bad line is in your own commit that a rebase is replaying, it says to fix it in a new commit and merge the upstream instead of rebasing. When it is in a commit being cherry-picked, that commit cannot be picked as it is, and the report says so. It never suggests rewriting history. This is the one case that waits for you.
- The driver keeps a copy of the shared frontmatter reader beside it in the git folder. An older install without it refuses with one line until the pass runs, which refreshes both.
- The driver needs `python3` on the `PATH` git runs with. A graphical git client may lack it. Without it, git stops with plain markers and the pass resolves them.
- With no merge base (a squash or shallow clone), your side wins every file both changed, with the other side in a merge comment.
- If the old version of a file both sides changed is not in the form the scripts accept, the file is merged as if there were none: your side is kept, the other side's whole file goes in the merge comment, and the comment says why. A label the other side removed is then still there.
- In a rebase, "ours" is the upstream, so ties go to it.
- A side that never restamped `modified` loses state ties to the side that did.
- Untracked files in an orphan folder, such as an unposted draft, stay where they are.

## Reference

- Scripts: [`merge` scripts](../scripts/merge.md)

| File | What it covers |
|---|---|
| `skills/merge/references/rules.md` | Content and placement rules, the merge comment, how it runs, limits |
