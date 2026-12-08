# `import`

Converts a board from another tool into Lanework CSV, the one format the Lanework app imports. It handles a Trello JSON export and an Obsidian Kanban plugin board. It writes a new folder and never touches an existing board.

## When to use it

When you ask to bring a Trello board or an Obsidian Kanban board into Lanework, with requests like "import my Trello board" or "convert this Kanban note". It is invoked by those requests, not by a slash command.

It handles two inputs:

| Your input | What the agent runs |
|---|---|
| A Trello JSON file (board menu, Print, export and share, Export as JSON) | `trello-to-lanework-csv.py` |
| An Obsidian Kanban plugin `.md` file, and its vault folder if you know it | `obsidian-kanban-to-lanework-csv.py` |

A Trello CSV, or a board from any other tool, has no script. The agent tells you so and does not improvise a converter.

## What it does

1. It picks the script that matches your file.
2. It picks a fresh output folder. The folder must not exist yet, or must be empty. If it holds anything, the script stops and writes nothing.
3. It runs the script. It adds a flag only when you want the behavior behind it, as the table below shows.
4. It relays the summary: what was carried over, what was left out and why, and what could not be fetched.
5. It tells you the next step. Open the Lanework app, choose **File > Import Board...**, and pick the folder. If the summary reports a fault, it is fixed in the CSV or by a rerun, never silently by hand.

### Options you can ask for

| Flag | When the agent adds it |
|---|---|
| `--include-archived` (Trello), `--include-archive` (Obsidian) | You want archived lists and cards, or the Archive section. |
| `--attachments` (Trello) | You want uploaded files fetched. Only public addresses are fetched and no login is sent. Files that need a login stay as links in the card body and are listed. The agent asks first, because this makes network requests. |
| `--vault` (Obsidian) | Linked notes become card bodies and embedded pictures become attachments. The agent gives it whenever the vault is known. Nothing outside the vault is read. |

### What comes across

Trello lists become lanes and cards keep their order. Descriptions become card bodies, labels become text labels, due and start dates carry over as plain days (in your machine's time zone), comments become comments, checklists become a task list at the end of the body, and link attachments become a Links list in the body. With `--attachments`, uploaded files become attachments.

For Obsidian, each `##` heading becomes a lane and each task item becomes a card. Tags become labels, the first `@{date}` becomes the due date, and with `--vault` a card that is only a `[[Note]]` link takes that note's text as its body.

Trello members, votes, stickers, covers, custom fields, Power-Up data and activity other than comments are always left out. Obsidian frontmatter and the plugin's settings block are left out, and a checked card keeps its place but not its checked state. The full field mapping is in the reference below.

## What it changes

Only the new output folder: a `board.csv`, plus an `assets/` folder when files were fetched or copied. If a write fails partway, what was written is removed.

## What it never does

- It never writes into a `.lanework` board or any existing folder with contents.
- It never imports into the app for you. You run **File > Import Board...** yourself.
- It never sends credentials. The only network use is the optional `--attachments` fetch for Trello.
- It never reads outside the vault you name. A link that leaves the vault is refused and counted.

## Good to know

- Each script exits `0` on success, `2` on bad input or usage (an unreadable file, or an output folder that is not empty), and `1` on any other failure.
- The app mints real ids when it imports, so the ids in the CSV are only for linking rows together.

## Reference

- Scripts: [`import` scripts](../scripts/import.md)

| File | What it covers |
|---|---|
| `skills/import/references/mapping.md` | Field mapping, what is carried, what is left out, ids, limits |
