# `lanework`

The base skill the others build on. It tells the agent what a Lanework board is, what to read before it touches one, the write rules every board shares, how a card is marked as in use by one session, how to repair a damaged board, and how to found a new board.

## When to use it

You rarely type anything for this skill. It comes in when you ask for a new board ("create a board", "set up a Lanework board for X", "a board for tracking X") or ask what a board is or how boards work. The [`work`](work.md), [`watch`](watch.md), [`discovery`](discovery.md) and [`plan`](plan.md) skills load it as their foundation, so its rules apply whenever any of them runs.

## What it does

### Knows what a board is

A board is a `<Name>.lanework` folder of plain directories and Markdown files that the Lanework app shows live. There is no API: the agent edits the files, and the app picks up every change. Folder depth decides the type, and folder names are permanent uuids.

### Reads before it writes

Before any write, the agent reads three things in order: the board's own guide (`CLAUDE.md` inside the board, which the app maintains), the board's instruction sheet (the part of the board's `index.md` below the first `##`), and the body of each lane it will file into or move out of. Lower layers refine the higher ones, and the skills sit below all three.

It reads a whole board in one pass, lanes left to right and cards top to bottom, with one script that lists every lane and card in order. Even a large board takes seconds. It reads a card's whole comment thread before acting on it. The listing shows each card's priority beside it. When several cards wait in a lane the agent acts on, it takes a red build first, then the lowest priority rank, then lane order, and cards with no priority come after every ranked card. It never assigns or changes a priority.

### Finds boards

Boards are looked for in `Boards/` first, then `Lanework/`, then the older `Pitlane/`, at the repo root and in your home folder. A new board goes in the first of these folders that exists, or `Boards/` if none does. A path you name wins. A link to a board outside the project is looked up in the app's list of boards it has opened. The agent does not scan the filesystem. If boards sit only under `Pitlane/`, it offers once to move them to `Boards/`, and a No stands for the session.

### Follows the write rules

Every write is signed with the agent's name and model, and every timestamp is read from the clock, never typed. Files are staged outside the board and moved in whole, string values are quoted, a card's path is resolved fresh at the moment of writing, and deletes go to `.trash/` rather than being removed. A posted comment is not rewritten, and posting never restamps the card. Before committing, the agent validates the board and checks for stamps that run ahead of the clock.

### Marks a card it is working (the lease)

A card can carry a `claimed` mark saying one session is working on it. A lease lasts 30 minutes and is renewed automatically while the session lives, and it is released when the agent finishes. Subagents never take one. Another session backs off from a live lease. A lapsed lease can be taken over, after a notice on the card and a two-minute wait. If a session finds its lease lost, it stops writing that card and leaves a record of the work it left in place. Only the owner can have a claim broken by force.

### Signs the boards it writes

Every script that writes to a board leaves a small signature file in it, `.plugin.lanework-signature`, naming this plugin and its version. The sandboxed app reads it to learn which plugin version works the board. The agent never writes, edits or commits that file by hand.

### Repairs a damaged board

When the validator fails on files the agent did not write, or a board was edited without the app, the agent runs the board repair. It first shows a dry run listing every repair. It applies the list only after that, then validates and commits the repair on its own. The repairs fix label stamps, retired spellings, bare values, unquoted titles and uneven layouts. Two repairs that re-apply the board's label definitions to existing cards are applied only if you ask. A repair that would drop a fact first posts a record on the card.

This repair covers data damage only. Bringing lane descriptions and the pipeline instruction sheet up to date is a separate command, [`heal`](heal.md), which you type yourself.

### Founds a new board

A new board is warranted only when it needs its own lane semantics, its own instruction sheet, or its own audience; otherwise a card on an existing board does the job, and the agent asks you in one sentence if it is unsure. To found one it picks a lane set, fills in the board's index, and offers label kinds from a catalog: priority, component, type, size, platform, round, release and epic. The script writes the board folder and its lanes only, in `Boards/` unless another folder already holds your boards. The agent commits the new board. The first time you open it in the app, the app adds its guide, schema and `.gitignore`, and the agent then commits what that open added.

## What it changes

Boards in your repo, and nothing else. Writes are cards, comments, lane and board files, `claimed` marks, and the files a repair or a founding creates. It never edits the app-owned files (`CLAUDE.md`, `AGENTS.md`, `.agentguide/`, `.schema/`, `.bin/`, `.gitignore`, `.log/`) or the signature file. It commits only its own board writes, staging exact paths and keeping board commits apart from code commits. It pushes only when asked.

## Good to know

- The board's own guide always wins over the skill.
- The default lane sets are the pipeline (Ideas, Shaping, Proposed, Approved, Active, Done, with Issues and Tasks), the design loop, and the datapoint board. They are defaults to copy and change; each lane's own body is what counts.
- Lane bodies name who acts and what starts the work. Humans hold the gates; agents act on lanes marked for them.
- A lease needs a session id; without one there is no lease.
- Merge conflicts on a board go to [`merge`](merge.md).

## Reference

- Scripts: [`lanework` scripts](../scripts/lanework.md)
- Install: [install](../install.md)

| File | What it covers |
|---|---|
| `skills/lanework/references/format.md` | Board layout and the app-owned files |
| `skills/lanework/references/authority.md` | The order of guidance read before any write |
| `skills/lanework/references/finding.md` | Where boards live, and the legacy folder offer |
| `skills/lanework/references/reading.md` | Reading order and the one-pass read |
| `skills/lanework/references/writes.md` | Write rules: stamps, paths, labels, comments, citations, the signature and git |
| `skills/lanework/references/lease.md` | The lease: how a session marks a card it is working |
| `skills/lanework/references/healing.md` | Repairing a damaged board |
| `skills/lanework/references/founding.md` | Founding a board |
| `skills/lanework/references/board-kinds.md` | Default lane sets and who acts in each lane |
| `skills/lanework/templates/label-kinds.md` | The label-kind catalog |
