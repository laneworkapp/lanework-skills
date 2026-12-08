# Writes

The guide has the full rules, cited here by section name or `.agentguide/` file (`authority.md`). This page: what the guide leaves out, and what the scripts do for you. The lease: `lease.md`. Healing: `healing.md`.

## Every write

- **Stamp it**: shape = guide § Stamping your work. `by.name` = you or your role. Never sign a name the guide reserves, nor `tracker`: the scripts refuse them all.
- **Stamps come from the clock**, taken in the same command as the write: `date -u +%FT%TZ`. That is every stamp: `created`, `modified`, `waiting.since`. Never type one, copy one, or bump one past another to stay "later": typed stamps have run ahead and sorted threads wrong. The one deliberate offset: an ask 1 s after its record (`work/references/writing.md`).
- **Stage outside the board, then `mv` in** (guide § Hard rules: atomic writes). Nothing deletes a temp left beside a card's `index.md`: it is no part of the card, and the board's guide (§ Attachments) says whether its app leaves it there or moves it into `attachments/`. After an aborted write, check both places for your strays.
- **Double-quote every string value**, not only those guide § Frontmatter names. A bare `: ` makes a nested mapping and the app refuses the whole card. Also covers `#`, a leading `*&![{`, a bare `yes`/`no`/`null`.
- **Stamp lines: rewrite whole, never regex-patch.** Nested braces corrupt.
- **Validate before committing**: `python3 "$BOARD/.bin/lanework-validate.py" <file or board>` (no `.bin/`, an older app: `$BOARD/.schema/bin/`; the scripts look in that order) → exit 0 **and** no `DEPRECATED` line your write introduced. Exit 2 = nothing validated, never a pass. One on a key you did not touch: left as written, healed apart (`healing.md`). `move-card.sh` and `label-card.sh` fail only on a new one. No `.schema/` yet: `founding.md` § Validate. Then `work/scripts/lint-stamps.sh <board>` → silent (no stamp over 60 s ahead; restamp a named file from the clock).
- **Exit codes, every script**: 2 usage (unknown flag; missing positional, flag value or required flag; value outside its set; a name or model no stamp should carry); 1 refusal; 3 lost lease; 64 usage, the two heal scripts. Each script's header lists its own causes.
- **Guide floor**: board scripts refuse a board whose guide is below the floor, missing or unreadable: one stderr line, nothing written, the not-a-board exit code. Way up: open it once in the current app (installs the guide), then the `heal` skill, then `migrate`. Exempt: heal, migrate, merge, the founding scripts, `lint-stamps.sh` (heal's own check), `commit-board.sh`.

## Paths

- **Resolve a card's path fresh, in the same command as the write**: `ls "$BOARD"/*/<card-uuid>/index.md`. A stale path plants a **ghost card** (guide § Comments).
- **A new card = the whole folder staged outside, then one `mv` in.** Never `mkdir` into an existing card's path: a write that needs one has the wrong path.
- **The Write tool is a ghost machine**: it creates parent dirs, so a stale path mints a duplicate card, which the app remints under a fresh uuid. Prefer shell `mv`, guarded by the existence check.
- **Delete = `mv` to `<board>/.trash/`**, never `rm -r` (guide § Editing and deleting).

## Moving

Guide § Moving and reordering. Another lane: `work/scripts/move-card.sh`.

## Placing

- `order`: guide § Creating a card. Lanes use the same ladder; inserting changes no other file.
- **Lane `card-defaults`** (guide `.agentguide/lanes.md`): `work/scripts/file-card.sh`, `plan`'s `file-ticket.sh`, and `discovery`'s `file-question.sh` and `file-record.sh` union them in for you. A card you write by hand, you union yourself.

## Labels

- Shape, kinds and priority = guide `.agentguide/labels.md` and `.schema/card.json`. By hand, copy an entry's shape from the guide, never from another card.
- **Write with a script**: `work/scripts/label-card.sh` (existing card) or `work/scripts/file-card.sh --label` (new card), each entry `Text` or `Text:kind`.
- A labels write re-stamps that card's whole list from the board: values and order kept, layout not. Only that card; the heal's H13 reaches every card.
- An add matching only an unreadable entry (text and kind, case aside) → exit 1, nothing written: heal first (`healing.md`).

## Icons, colors

Guide § Colors and icons, tint rule included; the palettes: `.agentguide/colors.md`. The pipeline lane template carries the owner's palette as written; the tint rule binds icons an agent picks.

## Comments

- **Posting never restamps the card.**
- **Reactions**: never add or remove one, on any comment. This is the owner's ruling, and narrower than guide § Comments, which allows them. Never read one as an answer: an ask is answered by a reply comment.
- Thread order, `in-reply-to`, edits and retractions: guide § Comments. Prose (record vs ask, handles, links): `work/references/writing.md`.

## Citations

`cite-as` (a card's display name): guide `.agentguide/cards.md`. This skill adds:

- **Prefixes**: `Q`, `T`, `F`, `ADR`, `PDR`, a counter each; `Map` and `Topic` fixed. Pipeline boards: the board's sheet decides.
- **Mint**: the highest `n` plus one, counting `.trash/` flat and inside trashed lanes, and a legacy `<prefix><n>: ` title prefix too. As late as possible before staging. Scripts mint Q, T, ADR and PDR; a fact (F) by hand.
- Two sessions can still collide: the validator warns `duplicate-cite-as`; renumber by hand.
- Bare title when minted; never rewrite an existing title.

## Tracker keys

Left by builds that ran tracker sync; no build runs it now: the board's `remote` (incl. `cadence`), a card's or a comment's `remote`, a lane's `remote-state`, a `labels` entry of kind `state`, `.tracker.nosync/`. **Never write, edit or copy one.** Keys a board already carries stay byte for byte. Never stage `.tracker.nosync/`: the board's `.gitignore` no longer lists it.

## Signature

`<board>/.plugin.lanework-signature` tells the app which plugin version works the board. Every board-writing script refreshes it after its write lands (`scripts/sign-board.py`). **Agents never write, edit, stage or commit it.** A hand write leaves it as it is; the next script write brings it current.

## Git

- Guide § Git. The board body says how its board is committed. Commit your own board writes, with plain messages.
- **Stage exact paths**: the card's `index.md`, the `comments/<uuid>` you wrote. Never a lane dir, a whole card dir (it drags in the owner's unposted `comments/.draft/`), `-A` or `.`.
- Board writes and code changes: separate commits. Shared repo: `git commit --only -- <paths>`; never amend or stash.
- Script: `work/scripts/commit-board.sh` (named paths only, under a lock; pushes only with `--push`).
- **Merge conflicts on a board**: never hand-edit the markers. The `merge` skill resolves them (`merge/references/rules.md`).
