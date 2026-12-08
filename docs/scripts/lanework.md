# `lanework` scripts

[All scripts](README.md)

The base scripts: founding a board, reading it, repairing it, holding a card, and signing a board with the plugin version. `lib.sh` is the library every other script loads.

## `found-board.sh`

Creates a new board folder from an index template and a table of lanes. You run it once, when you start a board from scratch.

```sh
found-board.sh <board> \
  --index <template> \
  --lanes <lanes.md> \
  --model <m> \
  [--title <T>] \
  [--var key=value]... \
  [--labels kind,...] \
  [--name <n>]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The path of the board folder to create, for example `Boards/Work.lanework`. It must come first. |
| `--index <template>` | Yes | | A readable template file for the board's `index.md`. Its `{{title}}`, `{{title_yaml}}`, `{{id}}`, `{{stamp}}`, `{{labels}}` and `{{label_entries}}` slots, and one slot per `--var`, are filled in. |
| `--lanes <lanes.md>` | Yes | | A readable Markdown table with one row per lane: order, title, collapsed (`yes` or empty), icon (a YAML mapping or empty) and body. |
| `--model <m>` | Yes, unless `CLAUDE_MODEL` is set | `CLAUDE_MODEL` | The model name recorded in the stamps. An empty model, or one holding a control character such as a tab or line break, is refused. |
| `--title <T>` | No | The folder name without `.lanework` | The board title. A title that is blank once line breaks are flattened is refused. |
| `--var key=value` | No | | Fills the template slot `{{key}}`. Repeatable. The names `labels`, `label_entries`, `title`, `title_yaml`, `id` and `stamp` are reserved and refused. |
| `--labels kind,...` | If the template contains `{{label_entries}}` | | Comma-separated label kinds from `templates/label-kinds.md`, written into the board's label definitions. Repeating the flag adds more kinds, and a kind repeated across flags is written once. When it is given, the template must contain `{{labels}}` or `{{label_entries}}`. |
| `--name <n>` | No | `claude` | The name recorded in the stamps. It is refused if it is empty, holds a control character, has a space at either end, or is one of the names the app reserves (`anyone`, `board`, `healer`, `shortcuts`, `tracker`, in any case). |

| Behavior | Detail |
|---|---|
| Reads | The template, the lanes table, and `templates/label-kinds.md` when `--labels` is used. |
| Writes | The new board folder, with its `index.md` and one folder per lane holding an `index.md`. Each file carries a creation stamp and a fresh id. It writes no card, no `CLAUDE.md`, no `.schema` and no `.gitignore`, because the app adds those the first time it opens the board. |
| Git | Not touched. |
| Output | Two lines, `founded <board path>` and `board id <uuid>`. Refusals go to standard error. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The board was founded. | The new board folder. |
| `1` | A refusal about the files: a non-empty target folder, a target folder that cannot be created, a missing `templates/label-kinds.md`, a brace in the `--model` or `--name` value that would break a stamp, or a lane that fails to be written (no uuid, no folder, no file, a brace in its stamp). | Nothing. |
| `2` | A usage error: no argument, an unknown argument, a flag with no value, no model, an empty or control-character model, an empty, control-character, padded or reserved name, an unreadable `--index` template or `--lanes` table, a blank title, a reserved `--var` name, an unknown, empty or repeated label kind, a template with `{{label_entries}}` but no `--labels`, `--labels` with no slot in the template, or a template that fails to render, for example because a `{{slot}}` has no value. | Nothing. |

- It refuses to run if the target folder exists and has anything in it.
- The folder is created only after the template renders, so a failed render leaves no folder.
- If a lane fails after the folder was started, the run is undone and exits `1`. The whole folder is removed when this run created it. When the folder was already there and empty, only what this run wrote is removed.
- The board's `index.md` is written in the compact layout, where `config` becomes a multi-line block once it passes 120 characters.

## `frontmatter.py`

Checks that a board file's frontmatter is in the form the app and the scripts write, reads it the way the app's validator does, and writes one top-level key without touching the rest. The readers and writers in `lib.sh` go through it, so every script that writes refuses a file outside the written form, and the shared readers name one `unread` (see Conventions in the index).

```sh
frontmatter.py check <file>...
frontmatter.py spans <file>
frontmatter.py values <file>
frontmatter.py rules
frontmatter.py set <file> <key> <json>
frontmatter.py drop <file> <key>
frontmatter.py quote [--plain] <text>...
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `check <file>...` | | | Checks each file. |
| `spans <file>` | | | Prints the first and last line of each top-level key. |
| `values <file>` | | | Prints the frontmatter as JSON, with each value read as the app's validator reads it. |
| `rules` | | | Prints each rule and the written form it asks for, tab-separated. |
| `set <file> <key> <json>` | | | Sets the top-level key to the JSON value, written in the compact layout. A key the file lacks goes in above `created` and `modified`, or last. |
| `drop <file> <key>` | | | Removes the key's lines. |
| `quote [--plain] <text>...` | | | Prints each text the way the scripts write a string. With `--plain`, a text stays bare where it reads back as itself. |

| Behavior | Detail |
|---|---|
| Reads | The files named. |
| Writes | `set` and `drop`: the one key's lines of the file named, through a staged copy beside it renamed over it. Every other line stays byte for byte, and the new lines take the file's own line end. The other commands write nothing. |
| Git | Not touched. |
| Output | `check`: nothing for a file in the written form, and one line `<path>:<line>: <rule>: <the written form>` for each file outside it. `spans`: one line per top-level key, `<key>`, its first line and its last line, tab-separated, where line 1 is the opening `---`. `values`: one line of JSON. `set` and `drop`: nothing. `quote`: one line per text. For a file outside the written form, `spans`, `values`, `set` and `drop` print its `check` line instead. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Every file is in the written form; for `set` and `drop`, the key is written. | `set`, `drop`: the file with the one key changed. |
| `1` | One or more files are outside the written form, before the change or after it. For `quote`, a text that is not UTF-8. | Nothing. |
| `2` | A usage error, a file that cannot be read (named on standard error), or a `set` value that is not one JSON value. | Nothing. |

- The written form: UTF-8 with no byte-order mark, `---` on line 1 and a later `---` line to close the frontmatter, and all LF or all CRLF line ends from line 1 through the closing `---` (the body is not judged). Each key is bare, followed by a colon and a space, and appears once. A value is one plain, double-quoted or single-quoted scalar, or a flow `{...}` or `[...]`, or a block indented two spaces per level.
- A scalar may wrap onto following lines indented deeper than its key, which is how older versions of the app wrote long titles. A flow `{...}` or `[...]` must close on the line where it starts.
- Refused: a `#` comment anywhere, including ` #` inside a plain title; a blank line; a tab in the indent; a quoted key; a block scalar (`|` or `>`); an anchor, alias or tag; a `? ` key; a repeated key; an invalid escape in double quotes; single quotes inside a flow collection; and any value the validator cannot read.
- A refused file stays refused until the named line is edited by hand. The message gives the form to write it in.
- Strings are written one way everywhere: bare when the text reads back as itself (letters, digits, `.`, `_` and `-` with at least one letter, not `null`, `true`, `false`, `yes`, `no`, `on`, `off` or number-shaped, or a timestamp), otherwise in double quotes. Inside the quotes, every character the YAML reader would not read back as written is an escape such as `\u0001`: control characters, U+0085, U+2028, U+2029, U+FEFF, U+FFFE and U+FFFF. Text holding an unpaired surrogate is never written: the validator refuses its escape.
- A change the gate would refuse is never written: the new bytes are checked before the staged copy is renamed over the file.

## `heal-board.py`

Finds, and with `--apply` repairs, known kinds of damage on a board: retired spellings, bare values, uneven layouts and the like. You run it when the validator complains about files you did not write, or after a board was edited without the app. Run it as a dry run first.

```sh
heal-board.py <board> \
  [--apply --model <M> [--name <N>] [--session <S>]] \
  [--ignore-board-copy]

heal-board.py -h
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The board folder, which must contain an `index.md`. |
| `--apply` | No | Dry run | Write the repairs. Without it nothing is written and the script only lists what it would do. |
| `--model <M>` | With `--apply` | | The model recorded as the agent that healed. |
| `--name <N>` | No | `claude` | The name recorded as the agent. An empty name or one of the reserved names `anyone`, `board`, `healer`, `shortcuts` and `tracker` is refused with `--apply`. |
| `--session <S>` | No | | A session id added to the recorded agent. |
| `--ignore-board-copy` | No | Stops at a newer or equal board copy | Run even when the board ships its own `.schema/bin/lanework-heal.py` at this script's version or later. Without this the script stops and points you to the board's copy. A board copy that is older, has no version line or cannot be read does not stop it: the script heals with its own rules and says so in one line on standard error. |
| `-h`, `--help` | No | | Print the built-in documentation and exit `0`. |

| Rule | Code | What it repairs |
|---|---|---|
| `H01` | `title-quote` | A `title` that YAML cannot read as one line of text, or that contains a line break. A title that reads fine, however it is quoted, is left alone. |
| `H02` | `bare-stamp` | `created` or `modified` written as a bare timestamp, or `by` as a bare name, rewritten as mappings. |
| `H03` | `bare-icon` | `icon: <glyph>` and `iconColor:` folded into one `icon` mapping. |
| `H04` | `retired-key` | The retired `modified-by` key folded into `modified.by`, or dropped. |
| `H05` | `definition` | A label definition in `config.labels` written in a retired spelling. |
| `H06` | `added-definition` | Adds the suggested `priority` kind to `config.labels` when the board's cards use it and the board does not define it. |
| `H07` | `bare-labels` | A `labels:` value that is a single bare scalar, a bare string entry in the list, or an entry using `value:` for its text. |
| `H08` | `string-kind` | An entry whose `kind: <name>` should be a kind object. |
| `H09` | `text-kind` | A free label with no kind, or one using the retired `default` kind, given the `text` kind. |
| `H10` | `bare-glyph` | A bare `glyph:` on a label or its kind, moved to `icon`. |
| `H11` | `root-key` | The reserved root-level `priority:` key moved into `labels`. |
| `H12` | `root-key-dropped` | The same root key dropped because `labels` already has an entry of that kind. |
| `H13` | `stale-label` | A recognised label whose stamps differ from the current definition, re-stamped from it. |
| `H14` | `single-kind` | Several labels of a kind marked `single`, reduced to the one a reader would show (lowest `rank`, ranked before unranked, otherwise the first). |
| `H15` | `config-priorities` | The retired `config.priorities` list converted into a `priority` definition, or removed when `config.labels` already defines one. |
| `H16` | `config-collapse-empty` | The retired `config.collapse-empty` setting removed when it holds no value. |
| `H17` | `compact-collection` | A list or mapping in another layout than the compact form (one line up to 120 characters, else a block). A key written twice, a value with a comment line inside, a block scalar, an anchor, an alias or a tag is left alone. |
| `H18` | `filter-days` | A lane filter's date clause that still uses the retired `value` duration, rewritten as whole `days`. |
| `H19` | `filter-attachments` | A lane filter's attachments clause that still uses the retired `op` and `any` or `none`, rewritten as `value: true` or `value: false`. |
| `H20` | `stack-weights` | A stack of lanes with a weight above 12, every weight rewritten to the stack's fit. This is the one rule that reads several files, and it runs after the others. |
| `H21` | `bom-strip` | A byte-order mark at the start of an `index.md`, removed. It runs before the other rules, and the rest of the file heals as usual. A file that cannot be read or parsed is skipped and keeps its mark. Attachment files are never changed. |

| Behavior | Detail |
|---|---|
| Reads | The board's `index.md`, lanes, cards, comments, attachment and relation entries, and `templates/label-kinds.md` for the suggested `priority` definition (a built-in copy is used if that file is missing). It also reads, for the label settings, a board file that starts with a byte-order mark. |
| Writes | A dry run writes nothing. With `--apply` it rewrites each repaired `index.md`, staged outside the board and then moved in, without restamping `modified`. Where a repair discards information (`single-kind`, `root-key-dropped`, `retired-key`), it first adds a comment to the card quoting what was dropped, signed with `--name` and `--model`. A repair that drops a value where no card can hold the record (on the board or a lane, or in the board's own settings) is left as written and listed as a skip. It posts each record only once, even if an interrupted run is repeated. After writing it signs the board, as `sign-board.py` describes. It never touches `.trash/` folders, comment drafts, comment or relation trash, unknown keys or foreign label entries, and it never follows a lane, card, comment, attachment or relation folder that is a symbolic link. |
| Git | Not touched. |
| Output | One line per repair, `<file>: <rule> <code> <what>`; then `skip <file>: <reason>` lines for files it left alone (unreadable or unparseable, reached through a symbolic link, a title that reads as empty, contains ` #` or is not a scalar, or a repair that has nowhere to leave a record); then a summary, `N repairs in M files`, with `(dry run: --apply to write)` appended on a dry run that found repairs. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Finished, including a dry run that found repairs and runs with skips. | The repairs, with `--apply`. Nothing on a dry run. |
| `2` | The board ships its own heal copy at this script's version or later and `--ignore-board-copy` was not given. | Nothing. |
| `64` | Bad usage: an unknown flag, a missing board or a folder with no `index.md`, or `--apply` without `--model` or with a reserved or empty `--name`. Heal does not use exit `2` for usage errors. | Nothing. |
| `1` | A card moved away while the heal was posting its records, a record would have been written through a symbolic link, or, at the start, `templates/label-kinds.md` is present but has no row for the reserved `priority` kind or a row that does not parse. The script prints a message. | Nothing is rewritten, but records already posted to other cards stay. |

- A second run finds nothing to do. A heal does not restamp `modified`, because it is upkeep and not an edit.
- A missing `by` is left alone, because it means the owner wrote the file.
- `-h` prints the full rule list, including the cases each rule leaves alone.
- Commit the heal on its own.
- Symbolic links: a lane, card, comment, attachment or relation folder, an `index.md`, or an `attachments`, `comments` or `relations` folder that is a link (wherever it points) or resolves outside the board is never read or written, one `skip` line each, and the rest of the board heals. A repair that would drop a value on a card whose `comments` folder is a link is left as written, since no record can be posted. A board opened through a link heals as usual. A board-root `index.md` that is a link is never written, though its settings are still read.

## `lease.sh`

Manages a card's lease, which is the `claimed` key that marks a card as held by one agent session until a stated time. You run it to take a card before working it, to check or renew your hold, to release it, or to see which cards are held.

```sh
lease.sh stake <board> <card-uuid> \
  --model <m> \
  [--name <n>]

lease.sh renew <board> <card-uuid> \
  --model <m> \
  [--name <n>]

lease.sh check <board> <card-uuid> \
  --model <m> \
  [--name <n>]

lease.sh release <board> <card-uuid> \
  --model <m> \
  [--name <n>] \
  [--force]

lease.sh list <board>
```

| Subcommand | What it does |
|---|---|
| `stake` | Take the card. Prints `held <uuid> until <time>`. A live lease held by another session refuses (exit `1`). A lapsed lease is taken over: the script posts a "Takeover notice" comment, waits two minutes for the holder to answer, then takes the card, and backs off (exit `1`) if the holder answered. Before waiting it prints one `prior:` line quoting the card's latest earlier "Lease lost" or `START` record, if there is one. A lease whose `until` cannot be read, or is more than 35 minutes ahead, is staked over at once, with a "Lease ignored" comment. If the card is already yours, it is renewed instead. If this session staked the card earlier and has since lost it, the script exits `3`. |
| `renew` | Extend your own lease by 30 minutes, even if it has lapsed. Prints `held <uuid> until <time>`. Exit `1` if the card has no lease, and exit `3` if another session holds it. |
| `check` | Prints `held`, `lost` or `never-held`. A lease that has lapsed but is still yours is renewed. |
| `release` | Clear your lease, or silently succeed if there is none. Without `--force`, a lease held by another session is refused, and the message points you to `list` to see whether it has lapsed. `--force` clears another session's lease and posts a comment saying so; use it only on the owner's word. If the lease was already cleared meanwhile, `--force` says so and exits `0`. A session that has lost the card cannot release it (exit `3`). |
| `list` | Print one tab-separated line per leased card, in folder-name order: card id, `name (session)`, time left as `N min left` or `N min lapsed` (or `-` when the `until` time cannot be read), `live`, `lapsed` or `voided`, title on one line. Prints nothing when no card is leased. It needs only the board and never writes. |
| `_timer` | Internal. `stake`, `check` and `renew` start it detached, and you do not run it by hand. It takes `<board> <card-uuid> <session> <claude-pid>`, and any other number of arguments exits `2`. |

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The board folder. |
| `<card-uuid>` | For all but `list` | | A lowercase card id that matches exactly one card on the board. |
| `--model <m>` | For all but `list`, unless `CLAUDE_MODEL` is set | `CLAUDE_MODEL` | The model name recorded in the lease. An empty value or one holding a control character is refused. |
| `--name <n>` | No | `claude` | The name recorded in the lease. An empty value, one holding a control character, one with a space at either end, or a name the app reserves (`anyone`, `board`, `healer`, `shortcuts`, `tracker`, in any case) is refused. |
| `--force` | No | | Only valid with `release`; with any other subcommand it is a usage error. |
| `CLAUDE_CODE_SESSION_ID` (environment) | For all but `list` | | Identifies the holder. It is never given as a flag. It may not contain a slash, backslash, quote, space, comma or closing brace. |
| `CLAUDE_PID` (environment) | For `stake` | | The session's process. The timer stops when that process ends, at most one poll later. `renew` and `check` use it, or the value saved at `stake`, when they need to start a timer. |
| `LEASE_TEST_STAKE_WAIT`, `LEASE_TEST_NOTICE_WAIT`, `LEASE_TEST_POLL`, `LEASE_TEST_RENEW_EVERY`, `LEASE_TEST_WRITE_PAUSE` (environment) | No | `1`, `120`, `60`, `15`, `0` | Test-only timing settings, read by `tests/smoke.sh`. `LEASE_TEST_PIDLOG` is a test-only file that each started timer's process id is added to. |

| Behavior | Detail |
|---|---|
| Reads | The card's `index.md` and its comments, through `frontmatter.py`, so a claim is read as the validator reads it, CRLF line ends included. A card outside the written form is never decided from: `stake`, `renew`, `check` and `release` refuse it, `list` names it `unread`, the timer reads it again on the next poll, and a refused comment is skipped and named `unread`. A card moved while it is read is found and read again; one that still cannot be read is exit 2 with no loss record. Also read, for the loss record, the git branch and `git status` of the directory where the lease was taken. |
| Writes | The card's `claimed` and `modified` lines (the lease lasts 30 minutes). Comments on the card (takeover notice, "Lease ignored", "Lease lost", "Lease released by force"); a small memory file under `$TMPDIR/lanework-lease/<session>/<board key>/<card-uuid>` (the board key is a hash of the board's resolved path), and a `<card-uuid>.lost` marker folder beside it once a loss record is posted. When a write has to cross volumes it briefly holds a `.lease-write.<card>.<pid>.lanework-tmp` file at the board root, removed on every failure path and on TERM, INT or HUP. `stake`, `check` and `renew` also start a detached background timer, unless one is already running, that renews the lease every 15 minutes while the Claude process is alive. `release` stops the timer. When it lands a write on a board the app has opened, `stake` and `release` also refresh the board's plugin signature (see `sign-board.py`); `renew`, `check` and the timer never do. |
| Git | Reads only. It never writes to git. |
| Output | As listed in the subcommand table. Refusals and errors go to stderr. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Succeeded. For `check`, the card is held. | What the subcommand writes, as listed under Writes. |
| `1` | Refused: held by another session (including `release` without `--force`), someone else staked first, the holder answered the takeover notice, no lease to renew, a card that starts with a byte-order mark (read, never written, for `stake`, `renew`, `release` and a `check` that has to renew), the same for a card with CRLF line ends, or a write that failed or kept changing under it; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions). | Nothing, except that a `stake` that backs off after the takeover wait leaves its "Takeover notice" comment. |
| `2` | Bad usage: a board whose guide is older than version 130 or missing (the guide floor), an unknown subcommand or flag, a flag with no value, `--force` on anything but `release`, a missing model, session id or (for `stake`) `CLAUDE_PID`, an empty, control-character, padded or reserved name, an empty or control-character model, a session id containing a slash, backslash, quote, space, comma or closing brace, a card id that is not a lowercase uuid or does not match exactly one card, a folder that is not a board, or a wrong number of arguments. | Nothing. |
| `3` | The lease is lost: another session holds the card, or this session already lost it (including `stake` and `release` on a card it lost). `renew` also exits `3` on another session's lease that this session never staked. | A "Lease lost" record, posted once. If posting it failed, the script says so on standard error, still exits `3`, and the next call tries again. |
| `4` | `check` only: this session never held the card. | Nothing. |

- A card that is being moved between lanes can briefly look missing or doubled. The script looks again, up to 10 times, 0.05 seconds apart, before it decides there is not exactly one card.
- The background timer stops on its own when the card has been missing on 3 polls in a row, which is what a deleted card looks like.
- The timer also stops when its memory file is gone or unreadable, which counts as released. It saves only over a file that is still its own, so a release is never undone. A save that cannot be written is tried again on the next poll.
- A holder name is read as the validator reads it, quoted or not, escapes decoded.
- A temporary file left at the board root by a killed lease write is removed by the next lease write on that board, once the process named in the file name is no longer running.
- A lease whose `until` cannot be read, or is more than 35 minutes ahead, counts as `voided`. `list` shows it as `voided`, and `stake` takes it over with a "Lease ignored" comment.
- There is no lock shared with the app or other scripts, so the check-and-write narrows the race with another writer but cannot close it.
- The lease is remembered per board folder path, so a renamed or moved board forgets it.
- The timer counts its 15 minutes by the time it has waited, never from `until`, and reads the card once a minute.
- `claimed` is written in the compact form; with a real session id, `by` runs past 120 characters, so the key is a three-line block.
- Do not run it against a board you are not working.

## `lib.sh`

A library of shell helpers that the other scripts load with `. lib.sh`. It is sourced, never run. Calling a function that fails on bad input may exit the calling script.

| Function | Arguments | What it returns or does |
|---|---|---|
| `flat_str` | `<s>` | The text on one line, with each line break (CRLF, CR or LF) turned into one space. |
| `title_str` | `<s>` | The flattened text as `frontmatter.py quote` writes it, without the outer quotes, for use inside double quotes: backslashes and double quotes escaped, a control character an escape. Returns 1 for text that is not UTF-8. |
| `fm_value` | `<file> <key>` | The value of a top-level frontmatter key as written on its line, or nothing. A scalar wrapped onto the lines below comes back as the validator reads it, in double quotes, for `scalar_text`. A file outside the written form prints nothing and is named `unread` on standard error. |
| `fm_text` | `<file> <key>` | The value of a top-level key as the validator reads it, on one line: quotes and escapes decoded. The scripts read board ids, citations and relation targets with it. |
| `fm_last` | `<file> <key>` | The same, always printing a line. A key written twice is refused, so its first line is also its last. |
| `fm_title` | `<file>` | A card's or lane's title as one line, read as the validator reads it, with every run of whitespace turned into one space. A file outside the written form prints nothing and is named `unread`. |
| `scalar_text` | `<raw>` | The text of a scalar as `fm_value` returns it, decoded by the validator's reader: quotes removed, escapes decoded, a wrapped quoted scalar joined as YAML joins it, line breaks and tabs turned into spaces. |
| `frontmatter_of` | `<file>` | The frontmatter block, both `---` lines included. |
| `nobom` | `<file>` | The file with a leading byte-order mark dropped. |
| `has_bom` | `<file>` | Succeeds when the file starts with a byte-order mark. |
| `bom_note` | `<file>` | Prints the one refusal message about a byte-order mark on standard error. |
| `bom_free` | `<file>...` | The guard ahead of a script's first write: prints the refusal and returns 1 for the first file that starts with a byte-order mark, else returns 0. |
| `has_cr` | `<file>` | Succeeds when the file holds a carriage return. |
| `cr_note` | `<file>` | Prints the one refusal message about a carriage return on standard error. |
| `cr_free` | `<file>...` | The same guard for a carriage return, used by `resolve-ticket.sh` and `settle-question.sh`, which would otherwise mix line ends, and by `post-ask.sh`, which could not restamp the card after posting. |
| `has_non_utf8` | `<file>` | Succeeds only when the file can be read and is not valid UTF-8, by the strict decode the validator makes (a Latin-1 byte, a cut-off sequence, an encoded surrogate, an overlong form or a code point above U+10FFFF all count). |
| `utf8_note` | `<file>` | Prints the one refusal message about a byte that is not UTF-8 on standard error. |
| `utf8_free` | `<file>...` | The same guard for a file that is not valid UTF-8, the body included, used by `post-ask.sh`: prints the refusal and returns 1 for the first such file, else returns 0. |
| `fm_free` | `<file>...` | The writers' frontmatter guard, called after `bom_free` and a script's other refusals, before anything is written: prints `<script>: <path>:<line>: <rule>: <the written form>; nothing written` and returns 1 for the first file outside the written form, else returns 0. |
| `input_free` | `--file <path> [--as <name>]...` or `<label> <value>...` | The input gate: prints `<script>: <path>:<line>: not-utf8: every byte UTF-8; nothing written` (for a value, `<script>: <label>: not-utf8: ...`) and returns 1 for the first body file or value that is not UTF-8. `--as` names a staged copy by the caller's path. |
| `uuid` | none | A new lowercase UUID. |
| `now_utc` | `[seconds-ahead]` | The current UTC time as `YYYY-MM-DDTHH:MM:SSZ`, optionally shifted forward. |
| `yaml_quote` | `<v>` | The value in double quotes, as `frontmatter.py quote` writes it. |
| `yaml_scalar` | `<v>` | The value as a stamp writes it, by `frontmatter.py quote --plain`: bare when it reads back as the same string (letters, digits, `.`, `_` and `-`, with at least one letter, and not `null`, `true`, `false`, `yes`, `no`, `on`, `off` or number-shaped, or a timestamp), otherwise double-quoted. |
| `by_of` | `<name> <model> [session]` | The `by` mapping for a stamp. Name and model go through `yaml_scalar`, and the session, when given, is always double-quoted. |
| `stamp_args_ok` | `<name> <model> [session]` | Call it right after `require_model`. Exits 2 with a message if any value is not UTF-8 (the `input_free` line), if the name or model is empty, if any value holds a control character, if the name has a space at either end, or if the name is one the app reserves (`anyone`, `board`, `healer`, `shortcuts`, `tracker`, in any case). |
| `stamp_lines_ok` | `<file> <key>...` | Returns 1 if the named top-level frontmatter keys, with their indented continuation lines, hold `}}}` or unequal counts of `{` and `}`. Text inside double quotes is not counted. |
| `render` | `<template> key value ...` | Prints the template with each `{{key}}` filled. Fails if a slot has no value. |
| `comment_file` | `<path> <created-at> <by> [in-reply-to] [ask-file]`, body on stdin | Writes a comment `index.md` with created and modified stamps. When an ask file is given, its lines (the comment's `ask` key) are written whole after `modified`. |
| `fm_gate` | `<file>...` | Runs `frontmatter.py check` on the files: nothing and `0` when every file is in the written form, one line per refused file and `1`, `2` when a file cannot be read. |
| `fm_spans` | `<file>` | Runs `frontmatter.py spans` on the file. |
| `fm_json` | `<file>` | Runs `frontmatter.py values` on the file. |
| `compact_fm` | `<file>` | Rewrites the file's frontmatter lists and mappings into the compact layout, using `heal-board.py`'s layout and `frontmatter.py quote` for every string. A file outside the written form is refused: one line `<script>: <path>:<line>: <rule>: <the written form>; nothing written` and 1. A key whose new lines the validator would read differently from its old ones is left as written. Every other line stays byte for byte, and the result is checked against the written form before it replaces the file. |
| `union_labels` | `[--strict] [--json] [--card <path>] <staged-fm> <board> <entry>...` | Adds labels to a staged file's `labels`, after the entries it already has, stamped from the board's label settings. An entry is `Text` for a free label or `Text:kind` for a kinded one, split at the last colon, so a free label whose text holds a colon is written `Text:text`. With `--json`, each entry is one JSON value instead. An entry the card already has, or a second value of a `single` kind, is skipped. In the `Text:kind` form, a kind the board does not define always prints a message and returns 1; with `--json`, such an entry is kept as written. With `--strict`, a value a closed kind does not list, a conflicting value of a `single` kind, or an entry the card holds only in a spelling the app cannot read also prints a message and returns 1, with nothing written. Without `--strict` that last match is skipped silently. When it writes, existing entries are stamped again from the board; an entry it cannot read goes to the end with its values and order kept, not byte for byte. A card or board file outside the written form prints its refusal line, ending `nothing written`, and returns 1. Strings are written by `frontmatter.py quote`, and only the `labels` lines change; the result is checked against the written form before it replaces the staged file. `--card` is the name its messages give the card in place of the staged file; with it, a card that cannot be read or written prints one line naming that path and the reason and returns 1, where without it Python prints a traceback. |
| `union_lane_defaults` | `<lane> <board> <staged-fm>` | Adds the lane's default labels to a new card's staged frontmatter, by passing them to `union_labels` without `--strict`. A lane file outside the written form, or a malformed default, prints a message and returns 1. |
| `lane_by_title` | `<board> <title>` | Prints the path of the lane with that title, read as the validator reads it; returns 1 if none. A lane file outside the written form is passed by and named `unread`. |
| `working_lane` | `<board>` | Prints the path of the board's working lane (`Active` on a pipeline board, otherwise `Working`); returns 1 if it has none. |
| `is_working_lane` | `<title>` | Succeeds when the title is `Active` or `Working`. |
| `next_order` | `<lane>` | The `order` for a card at the bottom of the lane: highest plus 1024, or 1024 if empty. A card outside the written form is passed by and named `unread`. |
| `owner_handle` | `<board>` | The handle the board's guide says the human answers to; returns 1 and prints nothing if none. |
| `guide_version` | `<board>` | The number from the `lanework-agent-guide vN` stamp on line 1 of the board's guide (`CLAUDE.md`, else `AGENTS.md`); returns 1 if none. |
| `guide_absent` | `<board>` | Succeeds when the board has neither guide file. |
| `guide_floor` | `<board>` | Succeeds when the guide's version is `GUIDE_FLOOR` or later. Otherwise prints one line on stderr, naming the guide's version, or that it is missing or has no readable number, and the way up (open the board in the current app, then heal, then migrate), and returns 1. Every board script calls it after its not-a-board check. |
| `relation_file` | `<card-dir> <rel> <to> <at> <by>` | Writes a relation under the card's `relations/` folder and prints its new id. |
| `relation_canon` | `<rel>` | A relation name in the form the app compares: lower case, with each `_` or space turned into `-`. |
| `relation_targets` | `<card-dir> <rel>` | The `to` of each live relation of that kind on the card, one per line, as the validator reads it. |
| `cite_of` | `<index.md>` | The card's `cite-as` as the validator reads it, or nothing. |
| `card_ref` | `<index.md>` | The citation, or else the title, escaped for use as link text. |
| `next_cite` | `<board> <prefix>` | The next citation for a prefix such as `Q` or `ADR` (highest number seen, counting each card's `cite-as`, including trashed cards and old title prefixes, plus one). A card outside the written form anywhere it looks makes it print that card's refusal line, ending `nothing written`, and return 1. |
| `stamp_cite` | `<staged-fm> <board> <prefix>` | Replaces `cite-as: CITEPENDING` in a staged file with the next citation and prints it; returns 1 on failure, including a card `next_cite` refuses. |
| `merge_kinds` | `<list> <have> <new>` | Merges a repeated `--labels` list, skipping kinds already named. |
| `require_model` | `<script> <usage>` | Sets `MODEL` from `--model` or `CLAUDE_MODEL`; exits 2 with the usage line if neither. |
| `need_value` | `"$@"` | Call it first in a flag's case arm. Exits 2 with a usage message, using the calling script's `USAGE` variable, if the flag has no value or an empty one. |
| `show_name` | `<text>` | Prints a name for a one-line finding with tab, newline, carriage return, byte 001 and backslash escaped (`\t`, `\n`, `\r`, `\001`, `\\`). Any other name prints as it is. |
| `unreadable_files` | paths on stdin | Prints the readable paths; reports unreadable ones on stderr and returns 2. |
| `board_index_files` | `<dir> <outfile> [<named>]` | Writes every readable `index.md` under the board (skipping dot and `attachments` folders, following symlinks), NUL-separated, to the file. A card reachable under two spellings, such as through a lane that is a symlink to another lane, is listed once, including when a folder name holds a line break. A file outside the written form is left out and named `unread`. With `<named>`, the files it left out and named are written there, so a later read names only a file that is new since. Returns 2 if any file could not be read or was left out. |
| `thread_of_card` | `<board> <card-uuid>` | A writer's read of a card's comments, finding the card again when it moved to another lane while they were read (up to 10 more tries). Sets `TH_CARD` and `TH_ROWS`. Returns 1 for a comment outside the written form or one that stays unreadable (named on stderr), and 2 when the card is gone from the board or on it more than once, as `lease.sh` does. |
| `priorities_of` | `<card index.md>...` | Starts Python once for any number of cards. For each card with a `priority` label it prints `<path>`, `<text>` and `<rank>` separated by tabs, using the entry of the lowest rank, or `-` as the rank when no priority entry has a readable rank. A card with no priority, or with unreadable labels, prints nothing; a card outside the written form prints nothing and is named `unread`. Read-only. |
| `priority_of` | `<card index.md>` | The `<text>` and `<rank>` of one card's priority, tab-separated, or nothing when it has none. For a whole board, call `priorities_of` once instead. |
| `deprecated_new` | `<before> <after>` | The `DEPRECATED` lines in the validator output `<after>` that `<before>` lacks, so a write script fails only on what it added. |
| `sign_board` | `<board>` | Runs `sign-board.py` on the board. Call it once, after the write has landed. It never fails its caller and prints nothing. It returns at once on a board with no `.gitignore`. |
| `side_note` | `<text>` | Prints one line on standard error. A line that cannot be written is dropped and changes neither the output nor the exit. |

- `LEASE_LOST_PREFIX` holds the fixed opening text of the "Lease lost" record.
- `SHOW_NAME_AWK` holds `show_name` as an awk function, for splicing in front of an awk program.
- `FM_KEY_FN` holds `fm_key`, a rule that names a frontmatter line's key, as an awk function, and `FM_KEY_AWK` the same with its line rule. The scripts that still read or restamp keys by hand splice them; the `lib.sh` readers read through `frontmatter.py`.
- `BOM_AWK` is an awk rule that drops a leading byte-order mark, and `BY_KIND_AWK` an awk function that reads the `kind` of a `created` stamp the way the app does.
- `BY_READ_AWK` holds `by_read`, the one reader of a comment's `created.by.session` and `created.by.name`, used by `arm-pass.sh` and `lint-leases.sh`. It reads them as YAML does, from the entries of the `by` map only, in flow or block form, with quotes and their escapes, comments and values over two lines handled. A map that YAML could not read (a value holding `: `, a quote never closed, a key written twice, or text after a closing quote) is marked garbled, judged on every entry of `created` and `by`, as is a bare value followed by a deeper line that starts with a key. A garbled stamp is judged from its text as written: its values are kept as written, and such a comment is never taken for the app's or the merge skill's. It also gives the stamp with `session` and `name` removed, for `by_kind`; `by_app` says whether the comment is the app's or the merge skill's, and `by_work` is the one verdict both scripts use for "a session's work": an agent comment with a session that is neither the app's nor the merge skill's, or a garbled stamp that writes a `session` key and is not a human's. An anchor or tag before a map, and a block scalar (`|`, `>`), are not read as YAML reads them.
- `KEY_TOK` and `KEY_END` hold the one key rule both readers use: a key is a quoted string or a run of non-blank characters, followed by a colon and then a blank or the end of the line.
- `WORKING_LANES`, `START_ERE`, `SHAPE_ERE` and `RESERVED_NAMES` hold the working lane titles, the patterns that recognise a START record, and the reserved stamp names.
- `GUIDE_FLOOR` (130) is the oldest guide version the scripts work, the first with the `ask` key.
- `CLAUDE_MODEL` is used by `require_model`.
- A file that starts with a byte-order mark is outside the written form: the shared readers name it `unread`, and no script writes to it except `heal-board.py`, which removes the mark. The writers keep their own byte-order-mark message.
- The readers and writers built on `frontmatter.py` (`fm_value`, `fm_last`, `fm_title`, `scalar_text`, `lane_by_title`, `next_order`, `next_cite`, `fm_free`, `input_free`, `board_index_files`, `title_str`, `yaml_quote`, `yaml_scalar`, `by_of`), `compact_fm`, `union_labels`, `union_lane_defaults`, `priorities_of` and `sign_board` need `python3`. `compact_fm`, `union_labels`, `union_lane_defaults` and `priorities_of` also load `heal-board.py` from the same folder.
- `render`, `nobom`, `card_ref` and `stamp_cite` need `perl`.

## `read-board.sh`

Prints a board's lanes and cards as an outline, in the order the app shows them. You run it to see what is on a board before reading any bodies.

```sh
read-board.sh <board>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The board folder, which must contain an `index.md`. |

| Behavior | Detail |
|---|---|
| Reads | The board, lane and card `index.md` files (title, `order`, id, `cite-as` and `priority` labels only; not bodies or comments). When a key is written twice in one file, the last one is used, as the app does. CRLF line ends, blanks before a key's colon and a key in quotes are read. A folded or escaped title is read whole and shown on one line. Folders starting with a dot, such as `.schema`, `.log` and `.trash`, are skipped. |
| Writes | Nothing. Read-only. |
| Git | Not touched. |
| Output | The board title and id on the first line, as `<title>  [<id>]`; then, for each lane in `order`, a heading `== <lane title> (order <n>)` followed by one line per card in `order`: the order, `<citation>: <title>` (or just the title when the card has no citation) and the first 8 characters of the card id in brackets. A card with a `priority` label ends its line with `  priority: <text> (<rank>)`, using its lowest rank, or `(-)` when no priority entry has a readable rank. A card with no priority prints as before. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The outline was printed. | Nothing. Read-only. |
| `1` | The folder has no `index.md`, so it is not a board, or it is a board whose guide is older than version 130 or missing (the guide floor). Nothing is printed to standard output. | Nothing. |
| `2` | A usage or setup error: no argument, more than one argument, an argument that starts with `-`, `python3` not found, or `heal-board.py` missing from the folder beside the script. One line goes to standard error. | Nothing. |

- A lane or card with no `order`, or a non-numeric one, sorts last and is shown as written, or as `999999999` when missing. Ties go by folder name.
- Cards are never re-sorted by priority. Read the ranks from the line to decide which card to take first.
- It needs `python3`, started once for the whole board, and `heal-board.py` from the same folder, to read titles and priorities.
- Read the card bodies in a second step.

## `sign-board.py`

Leaves the plugin's signature in a board: a small file that tells the sandboxed Lanework app which plugin version works the board. Every script that writes to a board calls it after its write has landed, so you do not normally run it yourself.

```sh
sign-board.py <board>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The board folder, which must contain an `index.md`. It takes exactly one argument. |
| `LANEWORK_SIGNATURE_DEBUG` (environment) | No | | Set to `1` to print on standard error the reason nothing was written. |
| `LANEWORK_PLUGINS_FILE` (environment) | No | `$CLAUDE_CONFIG_DIR/plugins/installed_plugins.json`, else `~/.claude/plugins/installed_plugins.json` | The record of installed plugins that the install facts are read from. |

| Behavior | Detail |
|---|---|
| Reads | The board's `.gitignore`, the plugin's `.claude-plugin/plugin.json` (found by walking up from the script, through any symbolic link), and Claude Code's record of installed plugins. Only regular files are read. |
| Writes | `<board>/.plugin.lanework-signature`, through a temporary file in the board that is moved into place and removed on any failure. It is rewritten only when something other than its `written` time would change. A symbolic link at that path is replaced, never followed. |
| Git | Not touched. The app's seeded `.gitignore` keeps the file out of git. |
| Output | Nothing on standard output. With `LANEWORK_SIGNATURE_DEBUG=1`, the reason on standard error. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Always, when given one argument, whether or not a signature was written. A signature never fails or blocks the write it follows. | The signature, if one was written. |
| `2` | A usage error: no argument or more than one. The usage line goes to standard error. | Nothing. |

- The file holds only frontmatter: `schema`, `kind`, `name`, `version` and `written` always, and `installed`, `updated`, `commit`, `scope` and `agent` when they can be found.
- It writes nothing on a board that has no seeded `.gitignore` with a `.*.lanework-*` line, which means a board the app has never opened. It also writes nothing when the folder is not a board or the plugin's `name` and `version` cannot be read.
- The install facts come from the entry of the installed-plugins record whose install path is this plugin. `commit` is the first 7 characters of the commit id, and `agent` is `claude-code` when the session is Claude Code.
- Every value must pass a strict check, such as a plain word, a version, a UTC time or hex digits. A value that fails is left out alone, so the file never holds a path, a user name or a host name.
- Anything else at the signature's path, such as a pipe, a socket or a device, is left as it is and the board stays unsigned.
