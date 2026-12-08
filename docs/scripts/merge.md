# `merge` scripts

[All scripts](README.md)

Resolves git conflicts on board files without a person.

## `lanework-merge.py`

Resolves git merges of boards without a person. It is a git merge driver for single files, a pass that fixes up whatever git left unmerged on a board, and an installer for the driver. The rules for what wins are in `skills/merge/references/rules.md`.

```sh
lanework-merge.py driver [--quiet] \
  <base> <ours> <theirs> <path>

lanework-merge.py resolve <repo> \
  [--model M]

lanework-merge.py install <repo>
```

| Subcommand | What it does |
|---|---|
| `driver` | Git runs this itself, as the merge driver. You do not run it by hand. It merges a single file. |
| `resolve` | Runs the placement pass over the board paths that are unmerged in the repo, rebuilds each affected card from base, ours and theirs, then prints a one-paragraph report. |
| `install` | Sets up the driver for this clone and adds the rule to `.gitattributes`. |

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<base>` | For `driver` | | A temporary file git passes (`%O`). |
| `<ours>` | For `driver` | | A temporary file git passes (`%A`). The merged result is written over it. |
| `<theirs>` | For `driver` | | A temporary file git passes (`%B`). |
| `<path>` | For `driver` | | The file's path in the repo (`%P`). |
| `--quiet` | No | | Driver only. Exits `0` after writing the merged file even when one side's text would be lost. It still exits `1` for a file that is not on a board, a card git paired with another card, or an error. Used for git's inner merge of merge bases. |
| `<repo>` | For `resolve` and `install` | | Any path inside the repo; the repo root is found from it. |
| `--model M` | No | `LANEWORK_MERGE_MODEL` | `resolve` only. Signs merge comments as the agent `claude` with this model. Without it and without the environment variable, the comments are signed as the agent `merge`. A model name holding a control character is dropped, with a note on stderr, and the comment is signed without a model. |
| `LANEWORK_MERGE_MODEL` (environment) | No | | The default model for signing merge comments when `--model` is not given. |

| Behavior | Detail |
|---|---|
| Reads | The driver reads the three files git gives it and the board's `index.md` (for labels marked single-valued). `resolve` reads the repo's merge state (`MERGE_HEAD`, `REBASE_HEAD` or `CHERRY_PICK_HEAD`), the base, ours and theirs trees, the working files, and each board's validator. |
| Writes (driver) | Only the merged result, written over `<ours>`. On any error it writes ours back unchanged. |
| Writes (resolve) | Rewrites the affected cards in the working tree, writes at most one merge comment per card that lost text (every comment carries the session `merge`, so a lease check does not read it as work on the card), copies the other side's file beside a clashing attachment or file as `blob.theirs.*` or `<name>.theirs.*`, and moves files that a card move left behind into their card. If the driver is installed it also refreshes the copies of this script and `frontmatter.py` in the git dir. |
| Writes (install) | Copies this script and `lanework/scripts/frontmatter.py` side by side into `<git-common-dir>/lanework-merge/` (shared by every worktree of the clone; each is written to a temporary file there and renamed into place), writes `merge.lanework.*` and `merge.lanework-inner.*` settings to this clone's git config, and appends `**/*.lanework/** merge=lanework` to the repo's `.gitattributes` if it is not already there. |
| Git | The driver does not touch git. `resolve` runs `git add` on only what it touched and never commits. `install` changes this clone's git config and `.gitattributes`; you commit `.gitattributes` yourself so the rule travels. |
| Output | The driver prints nothing on success and a one-line reason on stderr when it stops. `resolve` prints one paragraph: how many paths were resolved, cards placed by the later stamp, merge comments written, files where ours was kept, cards re-homed or restored against a delete, uncommitted edits carried, anything left unmerged or left on disk, validation results per board, and what to do next. When a side's commit holds the board but it cannot be read for the retired-key count, `resolve` also writes one stderr line naming the board and that side (`HEAD` or the other side's short commit id), and counts that side's retired keys as none. `install` prints one line saying whether it added the `.gitattributes` rule. |
| Requires | `git`; the installed driver also needs `python3` on the PATH that git runs with. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | `driver`: merged with nothing lost, file written. | The merged file, over `<ours>`. |
| `1` | `driver`: stopped for the pass. The causes are text that would be lost, a card trashed against a possibly later edit, a file that is not on a board, two different cards paired by git, a side outside the written form, or an error. | For lost text and a trashed card, the merged file without conflict markers is written over `<ours>`. For a file not on a board or a paired card, `<ours>` is not written. For a side outside the written form or an error, `<ours>` is written back unchanged. |
| `0` | `resolve`: all board paths are resolved and every touched board validates. | The rebuilt cards, merge comments and staged paths. |
| `1` | `resolve`: some board path is still unmerged, or a board fails validation. A failure is a validator error, or more copies of a retired-key warning than the two sides' commits hold together (one on neither side included). A document whose ours side starts with a UTF-8 byte-order mark, or with a side outside the written form, is left unmerged and untouched, and named in the report; so is a card placed out of a deleted lane whose `index.md` cannot be restamped, and a path whose merged file would be outside the written form. | The cards resolved so far, and their staged paths. |
| `1` | Any subcommand: no usable `frontmatter.py` beside this copy (an install made before the shared reader, or a partial copy), with one line on stderr naming the folder. Nothing is done, so git keeps the conflict with ours in the file. Running `merge-board.sh` refreshes the install. | Nothing. |
| `0` | `install`: done. | The script copy, the git config settings and the `.gitattributes` rule. |
| `2` | Any subcommand: an unknown subcommand, fewer than two arguments, `--model` with no value (`resolve`), or a driver call with fewer than four arguments once `--quiet` is removed. The usage text goes to stderr. | Nothing. |
| `2` | `resolve` or `install`: `<repo>` is not a git repo, with `lanework-merge: not a git repo: <path>` on stderr. | Nothing. |

- The merge comment starts with `**Merged two edits to this card.**`, then one line per loss, then each losing body in a fenced block. When both sides changed a comment's question (its `ask` key), the later one stays whole, and the earlier one goes in the merge comment under `The earlier ask`, with both stamps named in the list line. A removed question is kept the same way. If one side removed the question and the other edited it later, the edit stays and nothing is lost.
- Every side of a board document is read through the shared frontmatter reader (`lanework/scripts/frontmatter.py`, see [`lanework` scripts](lanework.md)): values are read as the app's validator reads them. A side outside the form the app and the scripts write (a `#` comment, a quoted or spaced key, a key written twice, an anchor, tag or block scalar, a blank line in the frontmatter, a value over two lines, bytes that are not UTF-8, and the rest of that page's rules) is never read. The driver keeps ours and exits `1` with `lanework-merge: <path>: <side>, line <n>: <rule>: <the written form>; left as a conflict, ours kept` on stderr; `resolve` leaves the path unmerged and untouched and names it the same way. The report then prints what to do, as git commands, for the operation and the side:

| Operation, side | What the report says to do |
|---|---|
| merge, ours or theirs | `git merge --abort`, fix the line in a new commit on that branch (yours, or the one you merge), and merge again. |
| rebase, ours (the upstream) | `git rebase --abort`, fix the line in a new commit on the upstream, and rebase again. |
| rebase, theirs (your own commit being replayed) | `git rebase --abort`, fix the line in a new commit on your branch, then `git merge <upstream>` instead of rebasing. Rebasing again would replay the same bad commit as it is. |
| cherry-pick, ours | `git cherry-pick --abort`, fix the line in a new commit on your branch, and pick the commit again. |
| cherry-pick, theirs (the picked commit) | `git cherry-pick --abort`. That commit cannot be picked as it is; the report names it, the file and the line, and says to report it. |
| a card placed into the trash whose `index.md` cannot be restamped | `git <operation> --abort`, fix the line in a new commit on the branch that holds it, and run the operation again. In a rebase, if it came with your replayed commit, merge the upstream instead; in a cherry-pick, if it came with the picked commit, report it. |

The pass never prints a command that rewrites history: no amend, fixup, autosquash or rebase of existing commits.

The old version both sides started from (the base) is not refused. If it is outside the written form, or not UTF-8, the file is merged as if there were no old version. Ours is kept whole, and the other side's whole file goes in the merge comment (for a lane or board, under this merge's merged-from heading). The line says the old version could not be read and names its line and rule. The driver stops for the pass in that case. With no readable old version the other side's edits are kept but not applied: a label or reaction it removed is still there, and one it added is only in the merge comment. The same holds for a file added on both sides, whose other copy is now kept whole, keys included. A merge never writes an empty item into `labels`, `reactions` or `config`.
- The merged frontmatter takes ours' line ends, LF or CRLF; a body keeps its bytes as written, and a file that ends at its closing `---` gains no line end. A key the merge writes itself (a union of `labels`, `reactions` or `config`) keeps one side's lines when that side already holds the result, and is otherwise written in the compact form the shared reader writes, from its values: a bare `yes` comes back as `true`, `0x1F` as `31` and `1.10` as `1.1`, the same values spelled differently. When the union cannot be written in the form the scripts accept (an entry key that would need quotes, such as `my note`), the later side's lines are kept and the earlier side's go in the merge comment, or for a lane or board under its merged-from heading. A merged file the shared reader would still refuse is never written: the driver keeps ours, and `resolve` leaves that path unmerged, names it, and goes on with the rest. The report then says to abort the operation and report the path: no side is picked for you. A lane or board whose body already holds a `## Merged from the earlier edit` heading from an earlier merge still gets this merge's own dated section for what it keeps inline. Values are compared type-strictly, so `true`, `1` and `1.0` count as different.
- The validator is the board's own, `.bin/lanework-validate.py` else `.schema/bin/lanework-validate.py`. A conflict in an app-owned file (`CLAUDE.md`, `AGENTS.md`, `.agentguide/`, `.schema/`, `.bin/`, `.gitignore`) keeps the whole file with the higher version line, or ours when it has none; no `.theirs` copy is left beside it.
- A board with no validator of its own is reported as having none; that alone does not make `resolve` exit `1`. Retired-key warnings already on the two sides' commits are left as written and noted, and do not fail the board: the board fails only when it holds more copies of one than both sides' commits hold together.
- `resolve` with no merge, rebase or cherry-pick in progress only places, re-homes and restores left-behind files.
- A card deleted for good on one side and an existing file of it edited on the other (a comment alone counts) comes back as the surviving side's whole card: every file, with its own removals and additions held. A file removed inside a card both sides kept still follows the usual three-way rule. A comment or attachment added against the delete is not handled: git merges it without a conflict and it can sit in a folder with no `index.md`.
- `resolve` writes every final file of a card before it removes any path, so an interruption leaves at worst a second copy, and a rerun resolves it.
- Lines keep their spelling, except where the merge rewrites a key itself.
- A `modified` stamp may use any timestamp form the schema allows. One with no zone is read as UTC.
- A card placed into the trash out of a deleted lane has its `modified` restamped, and only those lines change. If its `index.md` is outside the written form it is never restamped: a conflicted card stays unmerged, and one the pass would move stays where it is. Either way the report names it and `resolve` exits `1`.
- A board whose own `index.md` is outside the written form gives the merge only the built-in single-valued kind, priority; its custom single kinds then merge as ordinary label sets.
- Conflicts in files outside any board are left for you and listed.
- A lane folder with no `index.md` that still holds files git does not track is named in the report as left on disk; the app skips that folder, so move the files into a card or delete it. This does not change the exit code.
- After a rebase, run `merge-board.sh` once more once it finishes.

## `merge-board.sh`

Runs the placement pass over a repo's unmerged board paths after a merge, rebase or cherry-pick leaves conflicts, then prints the one-paragraph report. This is the script to run when the merge driver stopped or was not installed. It never commits.

```sh
merge-board.sh <repo> \
  [--model <your model>]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<repo>` | Yes | | The git repo to resolve. It must be the first argument. |
| `--model <model>` | No | `LANEWORK_MERGE_MODEL` | The model name to sign merge comments with. |
| `LANEWORK_MERGE_MODEL` (environment) | No | | The default for `--model`. |

| Behavior | Detail |
|---|---|
| Reads | The repo's git config (to see whether the merge driver is installed) and everything `lanework-merge.py resolve` reads. |
| Writes | Whatever `lanework-merge.py resolve` writes: rebuilt cards, merge comments and staged paths. When the driver is installed, `resolve` refreshes the driver and `frontmatter.py` copies kept side by side in the git dir, so an install older than the shared reader works again after one run. On exit `0` it also leaves the plugin's signature file in each board whose staged entries the pass changed, but only on a board the app has already opened (one with the app's `.gitignore`); the file is kept out of git. Nothing is signed on exit `1`. |
| Git | Does not change git config and never commits. Staging is whatever `lanework-merge.py resolve` does; the script compares the index before and after to see which boards were written. |
| Output | A one-line note if the merge driver is not installed in this clone, then the paragraph report from `lanework-merge.py resolve`. The report asks you to commit the merge, or to run `git <rebase or cherry-pick> --continue`. |
| Requires | `python3` and `git`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Every board path is resolved and every touched board validates. | The rebuilt cards, merge comments and staged paths. |
| `1` | `<repo>` is not a git repo, with `merge-board.sh: not a git repo: <repo>` on stderr. | Nothing. |
| `1` | The pass left board paths unmerged or a board failing validation (the exit code of `lanework-merge.py resolve`, passed on). | The cards resolved so far, written and staged. |
| `2` | A usage problem: no argument, an unknown argument, a first argument that starts with `-`, or `--model` with no value. A message goes to stderr, and for an unknown argument the usage line follows it. | Nothing. |

- Standard input is closed for the pass, so it never waits for input.
- Install the driver with `lanework-merge.py install <repo>`; this script only reminds you when it is missing.
