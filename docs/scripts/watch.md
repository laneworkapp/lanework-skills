# `watch` scripts

[All scripts](README.md)

Used by a session that watches boards and reacts to what the owner does on them.

## `arm-pass.sh`

Classifies every card on a board from its files when a watch starts, so the watch knows which cards need an answer, which are ready to pick up, which are already leased, and which have a question posted without its waiting mark. It only prints; it changes nothing.

```sh
arm-pass.sh <board> [<agent lane title>...]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The board folder. It must contain an `index.md`. |
| `<agent lane title>...` | No | Every lane the board-kinds reference marks as `agent` | Lane titles that agents work. Give none to use the reference's list. |

| Behavior | Detail |
|---|---|
| Reads | The board's lane and card `index.md` files, every comment under each card (not `.draft` folders), a card's `waiting` key, the output of `lease.sh list` for the board, and the board's guide version. Board files are read through the shared frontmatter reader, in one `python3` start for the whole sweep besides `lease.sh list`'s own. It also reads `lanework/references/board-kinds.md`, for the agent lanes when no lane titles are given and, whenever the file exists, for the lanes marked `none`. Lanes are read in `order`, then cards in `order`. The cards of a `Done` lane are not opened. |
| Writes | Nothing. Read-only. It runs `lease.sh list`, which also writes nothing. |
| Git | Not touched. |
| Output | One tab-separated line per card and kind, in lane then card order, with seven fields: kind, board folder name, card uuid, lane title, card title, author, paths. A title is printed on one line. The kinds are described in the next table. |

| Kind | Printed when | Author and paths |
|---|---|---|
| `comment` | The newest owner comment has no agent reply. A comment signed by the board itself, such as a move receipt, is not counted as a reply. It takes the place of `arm` for the same card. | `owner`, and the path of that comment. |
| `arm` | The card is in an agent lane and has no valid lease. In `Approved` only the first card is armed: the one with the best priority rank, then the lowest `order`, where a card with no readable rank sorts after every ranked one. A card with an `unmarked` question is not armed. | `-` and `-`. |
| `unmarked` | The card's newest question from an agent has no owner comment after it or in reply to it (an Add Context click, the fixed body `Context: Add the context this record leaves out` in reply to an agent comment with no `ask` key, is no owner comment here, though it still prints a `comment` line), no ruling record in reply to it, and the card has no `waiting` key. In other words, the question was posted without its mark, so the card waits on the owner. It is not printed in a lane marked `none`. | `-`, and the path of the question. |
| `held` | The card has a valid lease. Report only. | `-`, and the minutes left, such as `12m`. |
| `stale` | The card has a lapsed lease. Report only; it is never worked or taken over. | `-`, and the minutes since it lapsed. |
| `unstaked` | The card is in a working lane (`Active` or `Working`), has no lease at all and no `waiting` key, and an agent comment that carries a session. The work was done without a lease. Report only. Comments signed by the app (`board`, `healer`, `shortcuts`) and merge comments do not count. | `-`, and the path of the latest such comment. |
| `unread` | A lane, card or comment file was not read: it is outside the written form (a byte-order mark, a repeated or quoted key, a comment, a block never closed and the like) or cannot be opened. Standard error names the rule and line. | `-`, and the file, relative to the board. The card uuid, lane title and card title are `-` where unknown. |

Nothing is decided from a file that was not read:

| Not read | Effect |
|---|---|
| A card's `index.md` | The `unread` line is all the card prints. |
| A comment | No `comment`, `arm`, `unmarked` or `unstaked` for its card. `held` and `stale` still print. |
| A lane's `index.md` | Its cards are not swept. |
| A card's `index.md` in `Approved` | No card in `Approved` is armed, since the first card by pick order is unknown. |

Unread cards and lanes come last in their order. They do not change the exit code.

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The listing was printed. | Nothing. Read-only. |
| `1` | `lease.sh list` failed or is missing, so only `comment` and `unmarked` lines are printed (no `arm`, `held`, `stale` or `unstaked`) and a message goes to stderr. | Nothing. |
| `2` | A usage or setup problem: no board argument, a path that is not a board, a board whose guide is older than version 130 or missing (the guide floor), or no lane titles given and the board-kinds file is missing. A message goes to stderr. Also `2`: the sweep could not run, or stopped part way (`python3`). | Nothing. A setup problem prints nothing to stdout; a sweep that stopped keeps the lines already printed. |

- Lease state comes only from `lease.sh list`. A card is armed only if a lease lookup succeeded, so this script cannot cause a second session to be handed a card another session holds.
- A question is a comment by an agent whose front matter has an `ask` key.
- A question answered by the owner counts only when the stamps can be read as UTC times ending in `Z`; a stamp with an offset cannot be compared.
- A comment's session and name are the entries of its `by` map, read by the same reader `lint-leases.sh` uses, so the two scripts always agree on which comments count as a session's work. A session or name outside the `by` map does not count.
- Owner comments are the ones with no `by`, or with a `by` of kind `human`.

## `watch-boards.sh`

Watches one or more boards for file changes and prints one line per changed file, so the watch session can react to owner comments and card moves. With `--skills` it also tells the session when the rule files it follows have changed. It runs until stopped, normally under a Monitor.

```sh
watch-boards.sh [--check] [--skills <skills-root>] \
  <state-file> \
  <board-path>...
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `--check` | No | Off | Makes the start refusals and stops: exit `0`, no output, no state file, no fingerprint file, no fswatch process. The watch session runs it before the arming pass, so a watch that would be refused writes nothing to a board. It must be the first argument. |
| `--skills <skills-root>` | No | Off | The folder holding the `watch`, `work` and `lanework` skill folders, each of which may be a symlink. It must come first, or right after `--check`, and must contain `watch/SKILL.md`. Turns on skill-change detection. |
| `<state-file>` | Yes | | Where the snapshot of board files is kept between changes. |
| `<board-path>...` | Yes | | One or more board folders. Each must contain an `index.md`. Two boards with the same folder name are refused. |

| Behavior | Detail |
|---|---|
| Reads | All `*.md` files in the boards (names, sizes and modification times to the sub-second, not content), skipping `.trash/` and `comments/.draft/`. This includes a board's own `index.md` (its instruction sheet), the lane descriptions and the guide. With `--skills`, the rule files the watch uses: `watch/**/*.md`, `work/SKILL.md`, `work/references/*.md` and `lanework/references/authority.md` and `board-kinds.md`. fswatch also watches the resolved `watch`, `work` and `lanework` folders, which may be symlinks. |
| Writes | `<state-file>` and a temporary `<state-file>.new`, and with `--skills`, `<state-file>.skills` holding a fingerprint of the rule files. The state file is overwritten at start. |
| Git | Not touched. The boards are not touched either. |
| Output | After each burst of changes, one `CHANGED <Board>.lanework/<path>` line per changed file, or a single `BULK: <n> files changed in <Board>.lanework` when more than 20 files changed in one board. With `--skills`, `SKILLS CHANGED` once when the rule files differ from the stored fingerprint; the first run, with no stored fingerprint yet, stores it and prints nothing. The fingerprint is also checked at start, so a change made while no watcher ran is reported when it starts. |
| Requires | `fswatch` (`brew install fswatch`) and zsh. There is no polling fallback: without fswatch the script prints `watch-boards.sh: needs fswatch (brew install fswatch)` and exits `2`, before the first snapshot is taken. fswatch only triggers the check, in bursts of half a second; the paths shown come from comparing snapshots, so renamed comment and card folders are still reported, and two quick edits to one file are both seen. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | `--check` only: no start refusal. Nothing is printed. | Nothing. |
| `2` | A usage problem (no state file or board, or `--skills` with no value), a `--skills` folder without `watch/SKILL.md`, a path that is not a board, duplicate board folder names, or `fswatch` not installed. A message goes to stderr. This happens before anything is watched. | Nothing. |
| None | Without `--check` it runs until it is stopped or fswatch ends, so it has no success exit code. | The state file, and with `--skills` the fingerprint file. |

- Watch boards with the same folder name in separate Monitors.
- Paths are printed from the board folder down, for example `<Board>.lanework/<lane uuid>/index.md`.
