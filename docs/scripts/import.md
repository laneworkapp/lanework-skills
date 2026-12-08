# `import` scripts

[All scripts](README.md)

Convert another tool's board into Lanework CSV, to import with **File > Import Board...** in the app.

## `trello-to-lanework-csv.py`

Turns a Trello board JSON export into a new folder holding `board.csv`, and `assets/` when attachments were fetched. It never prompts. With no arguments it prints usage and exits `2`.

```sh
python3 trello-to-lanework-csv.py <export.json> \
  --out <folder> [--include-archived] \
  [--attachments] [--max-attachment-bytes N]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<export.json>` | Yes | | The JSON file from Trello's Export as JSON. A leading byte-order mark is accepted. It must hold `lists` and `cards`. |
| `--out <folder>` | Yes | | Where to write. It must not exist, or must be an empty folder. |
| `--include-archived` | No | Off | Carry archived lists, with their cards, and archived cards. |
| `--attachments` | No | Off | Fetch uploaded attachments into `assets/`. One HTTPS GET per uploaded attachment address already in the export, with no credentials. |
| `--max-attachment-bytes N` | No | 25 MiB | The size cap for one fetched attachment. It must be positive. |

| Behavior | Detail |
|---|---|
| Reads | The export file. With `--attachments`, the address of each uploaded attachment. |
| Writes | `<folder>/board.csv`, and with `--attachments` the fetched files under `<folder>/assets/`. The folder is created if it is missing. If a write fails, the files written so far, the `assets` folder and a folder the script created are removed. |
| Git | Not touched. |
| Network | Only with `--attachments`. The address must be `https`, redirects must stay `https`, each request times out after 20 seconds, and a file over the cap is refused. File names are reduced to one safe name inside `assets/`. A fetch that fails is reported and its file stays a link in the card body; it does not stop the run. |
| Output | A summary on stdout: the board name and the path of `board.csv`, a `carried` count for each kind (board, lanes, cards, comments, checklist items, attachments, links kept in the body), a `left out` count for each kind of thing skipped, a fixed line naming what is always left out, and a list of attachments that could not be fetched. |
| Requires | Python 3, standard library only. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The CSV was written. | `board.csv`, and `assets/` if any file was fetched. |
| `2` | A usage or input problem: no arguments or an unknown flag (usage goes to stderr), a file that cannot be read as JSON, a JSON file with no `lists` and `cards`, `--max-attachment-bytes` below 1, or an `--out` that exists and is not an empty folder. | Nothing. |
| `1` | Any other failure. A message goes to stderr. | Nothing from this run. |

- Lists and cards keep Trello's order. `due` and `start` are written as plain days (`YYYY-MM-DD`): a Trello timestamp becomes the day it falls on in the time zone of the machine running the script, and a bare date stays. A value that is not a real date is left out and counted. Comment stamps are UTC timestamps in whole seconds; a comment with a date but no time is written without a stamp.
- Trello's own upload addresses usually need a login, so expect them in the list of attachments that could not be fetched.
- Always left out: members, votes, stickers, covers, custom fields, Power-Up data, and activity other than comments.
- The field-by-field mapping is in `skills/import/references/mapping.md`.

## `obsidian-kanban-to-lanework-csv.py`

Turns an Obsidian Kanban plugin Markdown board into a new folder holding `board.csv`, and `assets/` when embedded files were copied. It makes no network calls and never prompts. With no arguments it prints usage and exits `2`.

```sh
python3 obsidian-kanban-to-lanework-csv.py <board.md> \
  --out <folder> [--vault <vault folder>] \
  [--include-archive] [--max-asset-bytes N]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board.md>` | Yes | | The Kanban plugin's Markdown file. Its name, without `.md`, becomes the board title. It needs at least one `## ` heading. |
| `--out <folder>` | Yes | | Where to write. It must not exist, or must be an empty folder. |
| `--vault <folder>` | No | None | The vault folder. A card that is only a `[[Note]]` link takes that note's text as its body, and `![[file]]` embeds are copied to `assets/` as attachments. It must be an existing folder. |
| `--include-archive` | No | Off | Carry the cards after the `***` line, the plugin's Archive section. |
| `--max-asset-bytes N` | No | 25 MiB | The size cap for one embedded file. It must be positive. |

| Behavior | Detail |
|---|---|
| Reads | The board file. With `--vault`, the vault's visible files (folders and files that start with a dot are not searched), the notes and embedded files the cards name, and nothing else. Every path is resolved with `realpath` and must stay inside the vault; a symlink that leaves it, a `..` or an absolute target is refused, counted and never read. A note over 2 MiB is not taken. |
| Writes | `<folder>/board.csv`, and the copied files under `<folder>/assets/`. The folder is created if it is missing. If a write fails, the files written so far and a folder the script created are removed. |
| Git | Not touched. |
| Output | A summary on stdout: the board name and the path of `board.csv`, a `carried` count for each kind (board, lanes, cards, notes taken as bodies, attachments, cards with tags, cards with a due date, checked cards), a `left out` count for each kind of thing skipped, and a fixed line naming what is always left out. |
| Requires | Python 3, standard library only. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The CSV was written. | `board.csv`, and `assets/` if any file was copied. |
| `2` | A usage or input problem: no arguments or an unknown flag (usage goes to stderr), a board file that cannot be read as text, a board with no `## ` lanes, a `--vault` that is not a folder, `--max-asset-bytes` below 1, or an `--out` that exists and is not an empty folder. | Nothing. |
| `1` | Any other failure. A message goes to stderr. | Nothing from this run. |

- Each `## ` heading is a lane. Each `- ` or `* ` item is a card; its first line is the title and its indented lines are the body.
- `#tags` become labels and are removed from the title. The first `@{YYYY-MM-DD}` becomes the due date, written as that plain day. `@{...}` dates and `@@{...}` times are removed from the title.
- Without `--vault`, note links and embeds stay as text and are counted.
- A note link is matched by file name in the vault, exact case first. No match or several matches leaves the link as text and counts it. A note embed (`![[Note.md]]`) is dropped from the text, not attached.
- Checked cards keep their place, but the checked state is not carried. The plugin's settings block and the frontmatter are ignored. Items before the first lane are left out and counted.
- Other plugins' syntax stays as written in the card text.
- The field-by-field mapping is in `skills/import/references/mapping.md`.
