# Scripts

Every script the `lanework` plugin's skills ship, with what each one reads, writes and returns. There are 37, in nine skills. The agent runs them for you; this page is for when you want to know what one of them does to a board, or to run one yourself.

## Conventions

- **Where they live**: `skills/<skill>/scripts/`. Scripts load `skills/lanework/scripts/lib.sh` by relative path, so the skill folders must stay side by side.
- **Platform**: macOS bash and BSD tools. The Python scripts need Python 3 and use only the standard library. `watch-boards.sh` runs under zsh and needs `fswatch`.
- **The stamp**: a script that writes records who wrote, as a name and a model. Those scripts require `--model`; the shell scripts also accept the `CLAUDE_MODEL` environment variable in its place. `--name` defaults to `claude`, and `--session` adds an optional session label.
- **Staged writes**: a script that creates a card or a comment builds it outside the board and moves it in whole, so the app never sees a half-written one.
- **Git**: only `commit-board.sh` commits, and only the two merge scripts stage files. Every other script leaves git alone.
- **Exit codes**: `0` is success, `1` is a refusal and `2` is a usage error. The departures are few, and each script's own table lists them:
  - The four lints use `1` for "findings were printed".
  - The two Python heal scripts use `64` for a usage error, and `2` and `3` for other things.
  - Scripts that check a card's lease add `3` for a lost lease, and `lease.sh check` adds `4` for a card this session never held.
  - `ask-key.py check` adds `3` for a comment that carries no question and `4` for frontmatter it cannot read.
- **Guide floor**: every script that reads or writes a board refuses one whose guide is older than version 130, missing, or has no readable version, with one line on stderr and nothing written, using the exit code it gives a folder that is not a board. Open the board once in the current Lanework app, which installs the guide, then run the heal skill, then migrate. The heal and migrate scripts, the merge scripts, the founding scripts, `lint-stamps.sh` and `commit-board.sh` work on any board.
- **The written form**: every script that writes checks the files it writes, and the board and lane files it decides from, against `frontmatter.py`, the form the app and the scripts write. A file outside it is refused before anything is written: exit `1` and one line on standard error, `<script>: <path>:<line>: <rule>: <the written form>; nothing written`. It stays refused until that line is edited by hand. A byte-order mark or a carriage return keeps the older message where a script already refused one. Read through the shared readers, such a file is passed by and named `unread` in the same shape, and the rest is reported. `lint-stamps.sh`, `lint-leases.sh` and `lint-waiting-clears.sh` then exit `2`, and `lint-ask.sh` exits `1`. A file a script could not read at all, or one gone by the time it is read, is never taken for a missing key or a missing comment: a writer refuses with `<script>: <path>: cannot be read; nothing written`, and a lint names it `cannot be read; unread`. The lints give no finding for a card one of whose files they could not read. A file a writing script decides from beyond the card itself (a ticket's depends-on relations and its dependencies' lanes, which `file-ticket.sh` and `resolve-ticket.sh` read to choose Blocked or Frontier) refuses the write in the same shape. A sibling card a filing script only scans for the next `order` is passed by the same way. The next citation (`cite-as`) is refused, because a card it cannot read could hold the highest number. A title, label, body file or stamp value that is not UTF-8 is refused in the same shape (`not-utf8`); a stamp value exits `2`.
- **Scratch files**: scripts stage their work under `TMPDIR`, or `/tmp` when it is not set.
- **How each script is laid out**: a usage line, then three tables. Inputs lists every argument and flag, and any environment variable the script reads, with whether it is required and its default. Behavior says what the script reads, writes, does to git and prints. Exit codes gives each outcome and what it leaves on disk. Anything else a caller should know follows as a short list.

## Index

| Script | Skill | Changes |
|---|---|---|
| [`found-board.sh`](lanework.md#found-boardsh) | lanework | Creates a board |
| [`frontmatter.py`](lanework.md#frontmatterpy) | lanework | A file's frontmatter, with `set` or `drop` |
| [`heal-board.py`](lanework.md#heal-boardpy) | lanework | Board files, with `--apply` |
| [`lease.sh`](lanework.md#leasesh) | lanework | A card's lease and comments |
| [`lib.sh`](lanework.md#libsh) | lanework | Library, not run |
| [`read-board.sh`](lanework.md#read-boardsh) | lanework | Read-only |
| [`sign-board.py`](lanework.md#sign-boardpy) | lanework | The board's plugin signature file |
| [`ask-key.py`](work.md#ask-keypy) | work | Read-only |
| [`commit-board.sh`](work.md#commit-boardsh) | work | Git: one commit, optional push |
| [`file-card.sh`](work.md#file-cardsh) | work | Creates a card |
| [`label-card.sh`](work.md#label-cardsh) | work | A card's labels |
| [`lint-ask.sh`](work.md#lint-asksh) | work | Read-only |
| [`lint-leases.sh`](work.md#lint-leasessh) | work | Read-only |
| [`lint-stamps.sh`](work.md#lint-stampssh) | work | Read-only |
| [`lint-waiting-clears.sh`](work.md#lint-waiting-clearssh) | work | Read-only |
| [`move-card.sh`](work.md#move-cardsh) | work | Moves a card |
| [`post-ask.sh`](work.md#post-asksh) | work | A comment and the card |
| [`post-comment.sh`](work.md#post-commentsh) | work | A comment |
| [`start-card.sh`](work.md#start-cardsh) | work | Leases and moves a card |
| [`arm-pass.sh`](watch.md#arm-passsh) | watch | Read-only |
| [`watch-boards.sh`](watch.md#watch-boardssh) | watch | Its own state file only |
| [`file-question.sh`](discovery.md#file-questionsh) | discovery | Creates a card with two comments |
| [`file-record.sh`](discovery.md#file-recordsh) | discovery | Creates a card |
| [`found-discovery-board.sh`](discovery.md#found-discovery-boardsh) | discovery | Creates a board |
| [`settle-question.sh`](discovery.md#settle-questionsh) | discovery | Edits and moves a card |
| [`claim-ticket.sh`](plan.md#claim-ticketsh) | plan | Leases and moves a card |
| [`deps.sh`](plan.md#depssh) | plan | Library, not run |
| [`file-ticket.sh`](plan.md#file-ticketsh) | plan | Creates a card |
| [`found-plan-board.sh`](plan.md#found-plan-boardsh) | plan | Creates a board |
| [`frontier.sh`](plan.md#frontiersh) | plan | Read-only |
| [`resolve-ticket.sh`](plan.md#resolve-ticketsh) | plan | Edits and moves cards |
| [`lanework-merge.py`](merge.md#lanework-mergepy) | merge | Board files, the git index, git config |
| [`merge-board.sh`](merge.md#merge-boardsh) | merge | Board files and the git index |
| [`heal-descriptors.py`](heal.md#heal-descriptorspy) | heal | Lane and board text, with `--apply` |
| [`migrate-asks.py`](migrate.md#migrate-askspy) | migrate | Comments, with `--apply` |
| [`obsidian-kanban-to-lanework-csv.py`](import.md#obsidian-kanban-to-lanework-csvpy) | import | Writes a new CSV folder |
| [`trello-to-lanework-csv.py`](import.md#trello-to-lanework-csvpy) | import | Writes a new CSV folder |
