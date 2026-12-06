# `heal` scripts

[All scripts](README.md)

Brings a board's lane descriptions up to the current templates. The data repairs are `heal-board.py`, under `lanework`.

## `heal-descriptors.py`

Checks that each lane's description on a board says who acts on the lane and what starts the work, and that a pipeline board's instruction sheet is current. Run it as a dry run first to see the proposed changes, then run it again with `--apply` to write exactly those changes. A dry run also says where each added sentence will go.

```sh
heal-descriptors.py <board>... \
  [--skip LANE]... \
  [--apply --model M [--name N] [--session S] [--expect DIGEST]]

heal-descriptors.py -h | --help
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>...` | Yes | | One or more board folders. Each must contain an `index.md`. |
| `--skip LANE` | No | | Leave out the change for the lane with this title (case-insensitive). Use `board sheet` for the board's instruction sheet. Repeatable. A skipped change is also left out of the digest. |
| `--apply` | No | Dry run | Write the changes. Without it nothing is written. |
| `--model M` | With `--apply` | | The model name to sign the change with. |
| `--name N` | No | `claude` | The agent name to sign with. It must not be empty, must not start or end with a space, and must not be `anyone`, `board`, `healer`, `shortcuts` or `tracker`, which are reserved for the app (compared without regard to case). Only checked with `--apply`. |
| `--session S` | No | | A session id to include in the signature. |
| `--expect DIGEST` | No | | Only with `--apply`. Refuses to write unless the change list hashes to this digest, so only what the dry run showed gets applied. |
| `-h`, `--help` | No | | Print the usage text and exit. |

| Change code | Applies to |
|---|---|
| `fill-body` | A lane whose body is empty, which gets the current template body. |
| `replace-body` | A lane whose body is a known older template body, which gets the current one. |
| `insert-actor` | A lane with a customised body, which gets only the "who acts and what starts it" sentence added. The dry run line says where: after the body's first sentence, or, when the body opens with a heading, list, quote, code block, table or tag, above the body as its own paragraph. A body that already carries the sentence, or an earlier template's version of it, is left alone. |
| `drop-stale` | A pipeline board's instruction sheet, which loses a released sentence that is out of date ("A chore the owner files in Tasks has passed both."). Code blocks and quotes are left alone. |
| `replace-flow` | A pipeline board's instruction sheet, whose released Flow bullet becomes the current template's. A Flow bullet you have customised keeps its wording, and only the released Tasks clause becomes "and Tasks as a side entrance". |
| `insert-permission` | A pipeline board's instruction sheet, which gets the `Agent lanes` bullet added, naming only the lanes the board has, after the `Two human gates` bullet. Without that bullet it goes after the first bullet list under the first `##` heading. |

| Behavior | Detail |
|---|---|
| Reads | Each board's `index.md` and its lane `index.md` files (the folders named by a UUID), plus the lane tables and the pipeline index in the sibling `lanework` and `discovery` skill folders. Cards, comments and `.trash/` are not read. A lane whose title line ends in a `#` comment is still read, by its title without the comment. |
| Writes | Dry run: nothing. With `--apply`: only the lane and board-sheet files that have a change, with several changes to one file written together. Each file is built in a temporary folder outside the board and then moved into place, and its `modified` stamp is replaced with the running agent, however the key is spelled (`"modified":`, `'modified':`, `modified :`; a block value goes with it). A file that changed on disk since it was read is skipped with a message. After a write, the plugin's signature file is updated in the board, but only on a board the app has already opened (one with the app's `.gitignore`); it never fails the run. |
| Git | Not touched. Committing is up to you. |
| Output | Per board: a line `lane set: <name>` (or `no known lane set` and no changes), a line naming any lanes outside the set, a note for each lane whose title carries a `#` comment, then one line per change in the form `<where>: <code> <what>`, `skip <where>: <why>` lines for anything left for the owner, and a count line (`N changes in M files`, with `(dry run: --apply to write)` on a dry run that found changes). One `digest <16 hex characters>` line ends the whole run. With more than one board, each is headed by `== <folder name>`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The run finished. | Nothing in a dry run. With `--apply`, the changed lane and board-sheet files. |
| `2` | `--apply` was given without `--model`. | Nothing. |
| `3` | `--expect` does not match the recomputed digest. | Nothing. |
| `64` | A usage problem: unknown option, option missing its value, no board given, a path that is not a board, `--expect` without `--apply`, with `--apply` an empty, padded or reserved `--name`, or no lane templates found beside the script (the skills must be installed side by side). | Nothing. |

- The lane set is chosen by comparing the board's lane titles with the pipeline, design-loop, datapoint and discovery templates. At least 75 percent of a set's titles must be present and one set must be clearly best, otherwise nothing is changed.
- Lanes outside the matched set, and everything else on the board, are left alone.
- A lane folder, lane `index.md` or board sheet that is a symbolic link, or whose real path is outside the board, is never read or written, and gets a `skip` line. A file that starts with a UTF-8 byte-order mark is read but never written, and gets a `skip` line telling you to heal the board, or where the heal leaves the file, to save it as UTF-8 without the mark.
- A pipeline board's sheet with no `##` heading, or with no bullet list under its first heading, gets a `skip` line instead of the `Agent lanes` bullet.
- `--skip` takes a lane title, with or without the word `lane`, or `board sheet`.
- Running it twice makes no further changes.
