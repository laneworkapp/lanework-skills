# `work` scripts

[All scripts](README.md)

Day-to-day work on a pipeline board: filing, starting and moving cards, posting comments and asks, committing board changes, and four read-only checks.

A question to the owner is a comment with an `ask` key in its frontmatter. The key says who the question is for and lists its options, which the app draws as buttons. The comment body is plain prose, with no handle and no option lines. `post-ask.sh` writes the key, `ask-key.py` builds and reads it, and `lint-ask.sh` checks it. Boards whose guide is older than version 130 do not read the key, so on those boards the scripts fall back to the old form: an `@handle` on the first line and `- Label: text` option lines in the body.

## `ask-key.py`

Builds, checks and reads the `ask` key of a comment. `post-ask.sh` and `lint-ask.sh` call it for you; run it by hand only to see what the key would look like or why one is refused. It is a Python script with no dependencies beyond the standard library, and it applies the same rules as the app's own validator, including those for a multi-part question (`parts`: at most four, never beside `options`). `emit` writes `options` only.

```sh
ask-key.py emit \
  [--for <handle>]... \
  [--option "<Label>: <text>"]... \
  [--recap]

ask-key.py check <comment file>
ask-key.py for <comment file>
ask-key.py recap <comment file>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `emit` | One of the four | | Print the `ask:` block for the options given. Nothing else is printed. |
| `--for <handle>` | No | `anyone` | Who the question is for. Repeatable. With none, the key is for `anyone`. A single handle is written as a plain value and several as a list. |
| `--option "<Label>: <text>"` | No | | One option, in order. It is split at the first colon: the label is everything before it, and the text is the rest with its leading spaces and tabs dropped. Repeatable. An option with no colon has no text and is refused. |
| `--recap` | No | | Add the standing last option, `Recap: Explain this in plain terms first`, when there are two or more options and the last one is not already it. |
| `check <comment file>` | One of the four | | Check the file's `ask` key against every rule, one line per fault. |
| `for <comment file>` | One of the four | | Print the handles the key's `for` names, one per line. |
| `recap <comment file>` | One of the four | | Check that the options, if there are any, end with the standing Recap option. |

| Behavior | Detail |
|---|---|
| Reads | For `check`, `for` and `recap`, the one comment file. `emit` reads nothing. |
| Writes | Nothing. Read-only. |
| Git | Not touched. |
| Output | `emit` prints the key: `ask:`, a `for:` line, and when there are options an `options:` list with one `{label, text}` line each. The text is always quoted. Before printing it checks the key against the rules and reads the printed lines back to confirm they mean what was asked. `check` prints one line per fault, written as the reason code, the place in the key and a message, separated by tabs. `for` prints handles. `recap` prints nothing. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | `emit`: the key was printed. `check`: the comment has a well-formed `ask`. `recap`: the options end with Recap, there are none, or the file has no readable key. `for`: always, with no output when there is no readable key. | Nothing. Read-only. |
| `1` | `emit`: the key is refused, and the fault lines are printed instead of a key. `check`: the key is malformed and the faults are printed. `recap`: the options do not end with Recap. | Nothing. |
| `2` | Usage error, or for `check` a file that does not exist. | Nothing. |
| `3` | `check` only: the comment has no `ask` key, so it is an ordinary comment. Nothing is printed. | Nothing. |
| `4` | `check` only: the frontmatter cannot be read (it does not open and close with `---`, is not valid YAML, is not a mapping, has a byte-order mark, or is not UTF-8). One line, with the word `unreadable`, is printed. | Nothing. |

- The rules: `for` is required and is a non-blank handle or a non-empty list of them. Options are optional, but one option is refused because one option is not a choice. Each option needs a label and a text. A label starts with an ASCII letter, has no colon or line break and no padding, and is at most 24 characters. Two labels may not differ only in case. A text is one non-blank line.
- The `for` and `recap` modes run only when given a file that exists. Anything else, including a missing file for those two modes, prints the usage line and exits 2.
- Its own usage line lists only `check` and `emit`, though `for` and `recap` work as above.

## `commit-board.sh`

Makes a git commit that contains only the board paths you name, so other changes in your working tree are left alone. Run it from inside the repo after a script or an edit has changed a board.

```sh
commit-board.sh \
  [--push] \
  [--trailer T] \
  "<msg>" \
  <paths...>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `--push` | No | | Also push the current branch to `origin`. Without it, nothing leaves your machine. Any earlier unpushed commits on the branch go too. |
| `--trailer T` | No | | A line added as the last paragraph of the commit message. Repeatable; the lines keep the order given. The value must not be empty. |
| `"<msg>"` | Yes | | The commit message. It must be non-empty. |
| `<paths...>` | Yes | | One or more files or folders to commit, relative to the current directory or absolute. Deletions and moves under a path are committed too. |
| `LANEWORK_PUSH_TIMEOUT` (environment) | No | `120` | The seconds a single `git push` may run before it is killed. With `--push` it must be a whole number from 1 to 86400, otherwise the script exits 2. |

| Behavior | Detail |
|---|---|
| Reads | The repo's git state, the named paths, and the remote (it runs `git fetch origin` first when an `origin` exists). |
| Writes | A lock inside the repo's git directory, shared by every worktree of the repo, so two runs cannot overlap, which it waits up to 300 seconds for. It also keeps a private index and a saved copy of your staged entries, described in the notes. No other file in the working tree is changed. |
| Git | Makes one commit holding only the named paths, built in a private index so your own staged changes are not swept in. Afterward it resets the real index for those paths to match the new commit. If the branch is behind `origin`, it first fast-forwards. With `--push` it pushes the branch; when the push is rejected it undoes its own commit (branch pointer only, files stay), puts back whatever you had staged under those paths, and retries from the fetch, up to 5 tries. With `--push` and nothing new to commit, it pushes an earlier unpushed commit instead, retrying a rejection the same way. It never stashes and never rebases. |
| Output | The one-line log of the commit it made (or pushed). If nothing changed it prints `nothing to commit`. With `--push` and an earlier commit not yet on `origin`, it pushes that commit instead. |
| Requires | `perl`, to run each push in its own session so it can be bounded by the timeout, and `python3`, to resolve the named paths. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Committed, and with `--push` pushed. | The new commit on the branch. |
| `0` | There was nothing to commit and, with `--push`, nothing unpushed. | Nothing. |
| `1` | Nothing was committed: not in a git work tree, detached HEAD, a path outside the work tree or the root itself, a `.DS_Store` or an owner's `comments/.draft/` draft among the files, a path git cannot add, every named path missing from disk and from HEAD, a failed commit hook, `--push` with no `origin`, a fetch failure under `--push`, a save file that cannot be created in the git directory, the lock not obtained in 300 seconds or lost while running, a fast-forward refused or a diverged branch, or 5 failed pushes of a commit made in this run. | Nothing committed. The files stay on disk. |
| `1` | With `--push` and nothing new to commit, the earlier unpushed commit was rejected 5 times. | The earlier commit stays on your branch, not pushed. |
| `1` | The push timed out. The message says to run `--push` again. | The commit stays on your branch, not confirmed pushed. |
| `2` | Usage error: a bad flag, an empty `--trailer` value, a missing or empty message, no path, or an invalid `LANEWORK_PUSH_TIMEOUT`. | Nothing. |
| `143`, `129`, `130` | The script was stopped by a signal (SIGTERM, SIGHUP, SIGINT) and exited after cleaning up. | Whatever the cleanup left: a commit already made stays on the branch, and the index for the named paths matches it. |

- A named path that is neither on disk nor in HEAD is skipped with a note.
- Without `--push`, a failed fetch only prints a warning and the commit is made locally.
- A push timeout is never retried because the push may have landed.
- A SIGINT, SIGTERM or SIGHUP that arrives just as a push is starting is held until the push's handlers are in place, then passed on to it. If the push cannot be started in its own session, it does not run and counts as a failed push.
- Each push runs without a terminal, so a credential, passphrase or host-key prompt fails at once and counts as a rejected push.
- A signal is held until the command running at that moment returns, so no git process outlives the cleanup. A SIGINT sent to the script alone while a command runs is dropped by bash; Ctrl-C reaches the whole process group and stops it.
- It also keeps a small file of your staged entries inside the git directory while it runs, and removes it at the end. A file left by a killed run is removed by a later run after a day.

## `file-card.sh`

Creates one new card at the bottom of a named lane, with the stamps and the lane's default labels filled in. Use it instead of writing a card folder by hand.

```sh
file-card.sh <board> <lane-title> <title> \
  --body F \
  --model m \
  [--name n] \
  [--session s] \
  [--label Text[:kind]]...
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the `.lanework` folder. |
| `<lane-title>` | Yes | | Title of the lane to file into. It must match exactly. |
| `<title>` | Yes | | The card's title. It must be non-empty. |
| `--body F` | Yes | | File holding the card body, with no frontmatter. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | The model name stamped as the author. |
| `--name n` | No | `claude` | Author name in the stamp. |
| `--session s` | No | | Session id added to the stamp. |
| `--label Text[:kind]` | No | | A label to put on the card. `Text` is a free label. `Text:kind` is a label of a kind the board defines, such as `High:priority`, and is stamped from the board's label settings. The text and kind split at the last colon, so a free label whose text holds a colon is written `Text:text`. Repeatable. |

| Behavior | Detail |
|---|---|
| Reads | The board's lane list, the target lane's cards (to pick the next position), the lane's `card-defaults` labels, the board's label settings, and the body file. |
| Writes | A new card folder named with a fresh UUID in the lane, containing `index.md`. The card gets `kind: card`, the title, an `order` of the lane's highest plus 1024 (1024 in an empty lane), `created` and `modified` stamps from the clock, each `--label` in the order given, and then the lane's default labels. A default the card already has is not added twice. It is built outside the board and moved in with one `mv`. It does not write a first comment. |
| Git | Not touched. |
| Output | The path of the new card folder. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The card was written and is valid. | The new card. |
| `1` | Refused: not a board, a board whose guide is older than version 130 or missing (the guide floor), no such lane, the body starts with frontmatter, a malformed `card-defaults` (one a comment cuts short, as in `[a # why` then `b]`, included), a `config` a comment cuts short, a `--label` that is empty or names a kind the board does not define, a value a closed kind does not list, two values of one `single` kind, or a brace in `--model`, `--name` or `--session`, or the lane going away while the card was being built; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a title, `--label` or body that is not UTF-8. | Nothing. |
| `1` | The board's validator rejected the card after it was moved in. | The new card. |
| `2` | Usage error: fewer than three arguments, no model, no `--body` or an unreadable one, an empty title, a bad flag, a flag with no value, or an empty or control-character or non-UTF-8 value in `--model`, `--name` or `--session`. | Nothing. |

- The validator is the board's own `.bin/lanework-validate.py`, else `.schema/bin/lanework-validate.py` (where older app releases put it); if the board has neither, the card is not checked and a note is printed.
- A validator message containing `DEPRECATED` also counts as failure.
- A `waiting` key is not set by this script. Write it by hand, or use `post-ask.sh`.

## `label-card.sh`

Adds one or more labels to a card that already exists, tidies the card's label list while it is at it, and restamps the card. Use it to label a card without editing its file by hand.

```sh
label-card.sh <board> <card-index-or-dir> <label>... \
  --model m \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The `.lanework` folder. |
| `<card-index-or-dir>` | Yes | | The card's folder, or its `index.md`. It must sit at `<board>/<lane>/<card>/index.md`. |
| `<label>...` | Yes | | One or more labels to add. `Text` is a free label. `Text:kind` is a label of a kind the board defines, such as `High:priority`, and is stamped from the board's label settings. The text and kind split at the last colon, so a free label whose text holds a colon is written `Text:text`. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamp. |
| `--name n` | No | `claude` | Author name for the stamp. |
| `--session s` | No | | Session id added to the stamp. |
| `CLAUDE_CODE_SESSION_ID` (environment) | No | | When set, the script asks `lease.sh check` before writing. It is not taken from `--session`. |
| `LABEL_CARD_TEST_HOLD` (environment) | No | | Test-only. A folder in which the script pauses just before it writes, until a file named `release` appears there. If none appears within about 20 seconds, the script exits `1` with `hold expired` and writes nothing. |

| Behavior | Detail |
|---|---|
| Reads | The card, the board's `index.md` (for its label settings), and the board's validator. |
| Writes | The card's `index.md`, replaced in one step, only when at least one label is new. The card's existing labels are stamped again from the board's current label settings, labels with the same text and kind that differ only in case are folded into one, and the new labels go after them in the order given. A label the script cannot read goes to the end with its values and order kept, though not byte for byte: it is written on one line, with strings quoted and numbers in plain form (`007` becomes `7`). Comments in the label list are kept: one on the `labels:` line stays there, and the others move, in order, to lines directly under `labels:`, with the list then written one label per line. The card's `modified` stamp is renewed. The change is built and validated on a copy outside the board first. |
| Git | Not touched. |
| Output | The path of the card's folder. Nothing is printed when every label was already on the card. |
| Requires | `python3`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The labels were added. | The updated card. |
| `0` | Every label was already on the card, so nothing needed doing. | Nothing. |
| `1` | Refused: not a board, a board whose guide is older than version 130 or missing (the guide floor), not a card of that board, a card inside an `attachments` or dot folder, a card that starts with a byte-order mark, a card with Windows line endings, a card that cannot be read (no frontmatter or an unclosed one, a byte that is not UTF-8, a line the script cannot parse, a value a comment cuts short, an escape that names no character such as the surrogate `\ud800`, `labels` that is not a list), where one line names the card and the reason, a label that is empty or names an undefined kind, a value a closed kind does not list, a different value of a `single` kind the card already holds, two values of one `single` kind in the same call, a label the card holds only in a spelling the app cannot read (the message names it and `lanework/scripts/heal-board.py`), a brace in `--model`, `--name` or `--session`, or the lease check failed; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a label that is not UTF-8. | Nothing. |
| `1` | The card changed while the script was working, so it stopped before writing. Run it again. | Nothing. |
| `1` | The test hold was not released within about 20 seconds (`hold expired`). Only possible with `LABEL_CARD_TEST_HOLD`. | Nothing. |
| `1` | The board's validator rejected the card as it was before the change, or rejected the updated card. A deprecated key the card already had is only a note; one the change introduced is a failure. | Nothing. |
| `2` | Usage error: fewer than two arguments, no model, no label, a bad flag, a flag with no value, or an empty or control-character or non-UTF-8 value in `--model`, `--name` or `--session`. | Nothing. |
| `3` | This session's lease on the card was lost. | Only the Lease lost record, which `lease.sh` posts. The card is not changed. |

- A label counts as already present when the card has the same text and kind, ignoring case.
- When the only match is an entry the app cannot read, such as one with no `kind`, a bare string or a text `kind`, nothing is written and the exit is `1`, for the whole call. The app does not show such an entry. Heal the card with `lanework/scripts/heal-board.py`, then run the call again. A heal can itself drop comments inside the label list.
- When nothing is new, the card is not touched at all, so stale or duplicate labels are tidied only on a call that adds something.
- If the card already holds more than one value of a `single` kind, the extra values are left alone.
- A `single` kind allows one value on a card. The script never overwrites the owner's value, so it refuses instead.
- The validator is looked for in `.bin/`, then `.schema/bin/`; if the board has none, the card is not checked and a note is printed.
- If `lease.sh` is missing, a note is printed and the lease check is skipped. A session that never held the lease is let through.
- A `note:` line that cannot be written (standard error closed, or a pipe whose reader has gone) is dropped. It changes neither the output nor the exit code.
- The check for a changed card happens just before the write. A very small gap remains, and no lock is shared with the app or other writers.

## `lint-ask.sh`

Checks a comment that asks a person something against the board's rules for asks, or sweeps a whole board for questions that are malformed. Run it on a draft comment before posting; `post-comment.sh` and `post-ask.sh` call it for you.

```sh
lint-ask.sh [--writing] <file> [<board dir>]
lint-ask.sh --board <board dir>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<file>` | Yes, except with `--board` | | A comment `index.md` (with frontmatter) or a bare body file, which has no `ask` key. |
| `<board dir>` | No | | The `.lanework` folder the comment will land on. Its `CLAUDE.md` or `AGENTS.md` names the owner's handle. |
| `--writing` | No | Off | Use when a writer is about to post the question. The two body shapes described in the notes are then refused instead of only warned about. |
| `--board <board dir>` | No | | Sweep every live comment on the board instead of checking one file. Dot folders are skipped. |

| Behavior | Detail |
|---|---|
| Reads | The file (or, with `--board`, every comment on the board), and the board's guide and `CLAUDE.md` or `AGENTS.md` when a board is given. |
| Writes | Nothing. Read-only. |
| Output | Nothing when the comment is clean. Otherwise one line per problem on standard output, and `warning:` lines for things that do not fail the check. Errors about the arguments go to standard error. With `--board`, one line per finding, written as `malformed <path>: <problem>` or `look-alike <path>: <reason>`, with the path relative to the board. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The comment is clean, or it is not a question. Warnings may have been printed. With `--board`, nothing was found. | Nothing. Read-only. |
| `1` | One or more problems were printed. This includes a file that opens with a byte-order mark or whose frontmatter cannot be read, and a file outside the written form or gone between its reads, which is named `unread` on standard error with nothing else checked (see Conventions). | Nothing. |
| `2` | No argument, a file that is unreadable, a board that is not a folder, a board whose guide is older than version 130 or missing (the guide floor), or the key checker could not run. The message goes to standard error. | Nothing. |

- A comment with a top-level `ask` key is a question. Its key is checked against every rule of the app's ask format (the fault lines read `ask-<code> at <place>: <message>`, such as `ask-for-missing`). Then the body's prose is checked: under 80 words, at most one question mark, no em dash or semicolon, no hedging phrases such as "perhaps" or "if you get a chance", a blank line after any list, and a `lanework://<board-id>/<card-id>` link for every bare eight-character card id. The word limit is strict: exactly 80 words fails.
- Two body shapes are warnings, and with `--writing` they are refused (a `body-shape:` line): a body that opens with a handle, because who is asked belongs in `--for`, and a body that carries an options block (an `Options:` line followed by a list, or the Recap line), because options belong in `--option`. An ordinary bullet list in the prose is neither. A body that starts with a byte-order mark is the same kind of problem.
- A warning, not a failure: options that do not end with the standing Recap option.
- A comment with no `ask` key is an ordinary comment and nothing is checked. If it looks like a question, because it opens with a handle or has two or more `- Label: text` lines under a line with a question mark or an `Options:` line, one `warning: look-alike` line is printed, and `post-comment.sh` refuses it.
- With `--board`, a comment whose key is broken, or whose frontmatter cannot be read, is `malformed`. A comment with no key whose body reads like a question is a `look-alike`. A comment outside the written form, or one that cannot be read (when the board is read, or when a question is read again for its own check), is named `unread` on standard error and nothing is read from it; the exit is then `1`. The prose rules are not applied in the sweep. The board's comments are read in one pass, not one program per comment.
- A file whose first line is `---` is read as the board's validator reads it. A file with no frontmatter is a bare body, with no `ask` key.

## `lint-leases.sh`

Reports cards whose lease (the `claimed` key that says a session is working the card) has gone wrong, and cards worked in a working lane with no lease at all. Run it to audit a board after parallel sessions.

```sh
lint-leases.sh <board dir>... \
  [--since <ts>] \
  [--first <n>] \
  [--window <s>] \
  [--grace <s>]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board dir>...` | Yes | | One or more board folders. At least one is required. A board named twice counts once. |
| `--since <ts>` | No | All time | Only count leases begun at or after this UTC time, written like `2026-11-14T15:30:00Z`. It must be a real date and time. It does not limit the lapsed or no-lease checks. |
| `--first <n>` | No | No limit | Keep only the `n` leased cards with the earliest lease comment (positive whole number). Does not limit the lapsed or no-lease checks. |
| `--window <s>` | No | `1800` | Seconds within which two different sessions starting the same card are reported. |
| `--grace <s>` | No | `900` | Seconds a `claimed until` time may be past before it is reported as lapsed. |

| Behavior | Detail |
|---|---|
| Reads | Every card and comment `index.md` on each board (skipping dot folders and `attachments`), following symlinked boards, lanes and cards. A start is a comment whose first line begins `START` or `**START`, except a shaping start (`START: shaping`, bold or not, in any case, or the older `START (shaping)`), which is a handoff to the lead and not a second builder; a lost-lease record begins `**Lease lost**:`. The lapsed check reads each card's `claimed` key for its `until` time. The no-lease check reads each card's `waiting` key, its lane (the working lanes are `Active` and `Working`) and who wrote each comment. Every file is read as the board's validator reads it. |
| Writes | Nothing. Read-only. |
| Output | One sorted line per finding on standard output: `<card>: lease lost <comment id> <time>` (the time is `-` when the comment has none), `<card>: two STARTs <id> <id> <n>s apart` (with ` first session wrote again` when it applies), `<card>: claimed until <ts> is <n>s lapsed`, and `<card>: worked without a lease <comment id> <time>`. A tally line (`leased cards: N, lease lost: a, two STARTs: b, lapsed: c, no lease: d`) always goes to standard error. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | No findings. | Nothing. Read-only. |
| `1` | Findings were printed. | Nothing. |
| `2` | A bad argument or flag value, a missing path, a folder that is not a board, a board whose guide is older than version 130 or missing (the guide floor), no board given, or a file it could not read or that is outside the written form (named `unread`, see Conventions), or one that was gone or could not be read by the time it was read (`cannot be read; unread`), a card with no comments among them, or a file added since the listing that is outside the written form (named once). Findings it did read still print, and `2` wins over `1`. | Nothing. |

- A card one of whose files it could not read gets no finding at all, so nothing is reported from part of a thread.
- Paths in the output are spelled the way you gave the board, and a board given twice by different spellings is counted once.
- Names are printed escaped, so each finding stays on one line: a backslash is shown as `\\`, a tab as `\t`, a line break as `\n` and a carriage return as `\r`.
- A start with no session is still a lease but is skipped for the two-STARTs check. A shaping start counts as a lease the same way, but is never one of the pair in that check.
- A claim whose `until` time is unreadable, in the future, or more than 35 minutes ahead is never reported as lapsed.
- A card is reported as worked without a lease when it sits in a working lane, has no `claimed` key and no `waiting` key (no question is out), and has an agent comment that carries a session. The latest such comment is named. Comments from a human, from an agent with no session, from the app itself (the board, the healer and shortcuts) and from the `merge` skill do not count. Fix it by starting the card with `start-card.sh`.
- The session, name and kind of a comment are read from the `by` map as the board's validator reads it. A session or name outside the `by` map does not count. Two sessions are told apart by their exact values, so `a|b` and `a/b` are two sessions.
- Only the first pair of different-session STARTs on a card is reported.

## `lint-stamps.sh`

Finds timestamps that are in the future, and files that start with a byte-order mark. Run it after a batch of writes to confirm the clock stamps are sane.

```sh
lint-stamps.sh <board dir | index.md> \
  [--slack <seconds>]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board dir \| index.md>` | Yes | | A board folder (every `index.md` under it is checked) or a single `index.md`. |
| `--slack <seconds>` | No | `60` | How far ahead of the clock a stamp may be before it is reported. Whole seconds. |

| Behavior | Detail |
|---|---|
| Reads | The frontmatter of each `index.md` (board, lanes, cards, comments), checking `created.at`, `modified.at` and `waiting.since` (the `waiting` key marks a card as waiting on a person). Skips dot folders and `attachments`. Follows symlinked boards, lanes and cards. |
| Writes | Nothing. Read-only. |
| Output | One line per future stamp: `<path>: <field> <value> is <n>s ahead`, where the field is `created.at`, `modified.at` or `waiting.since`. One line per file that starts with a UTF-8 byte-order mark: `<path>: starts with a UTF-8 byte-order mark`. The path is printed escaped, so a name holding a tab, line break or backslash stays on one line. Nothing when clean. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | No future stamps and no byte-order marks. | Nothing. Read-only. |
| `1` | At least one future stamp or byte-order mark was found. | Nothing. |
| `2` | A missing path, a bad flag or `--slack` value, no argument, or a file it could not read or that is outside the written form (named `unread`, see Conventions), or one that was gone by the time it was read (`cannot be read; unread`). Findings it did read still print, and `2` wins over `1`. | Nothing. |

- Stamps are read as the board's validator reads them, so an `at` inside the `by` map is not a stamp.
- Only stamps ending in `Z` (UTC) are compared, quoted or not, in flow or block form; stamps with a time zone offset are skipped.
- The fix for a future stamp is to restamp the file from the clock. The validator fails a file with a byte-order mark. The fix is to heal the board, or where the heal leaves the file, to save it as UTF-8 without the mark. Its stamps are still read through the mark when the file is named alone; in a board such a file is outside the written form and named `unread`.
- Stamps in CRLF files are read too.

## `lint-waiting-clears.sh`

Lists cards where an agent asked a question and the card's `waiting` key (which marks it as waiting on a person) is gone without the person answering. Scripts no longer remove `waiting` on their own, so this finds the cases where an agent or a hand edit did. Run it to check whether asks are being closed properly.

```sh
lint-waiting-clears.sh <board dir> \
  [--since <ts>]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board dir>` | Yes | | The board folder. A file or missing path is an error. |
| `--since <ts>` | No | | Only list cards cleared at or after this UTC time, like `2026-11-14T15:30:00Z`. A card's clear time is the newest time among its ask and the agent replies to it. It may be given once. |

| Behavior | Detail |
|---|---|
| Reads | Each card's `index.md` and its comments (skipping dot folders and `attachments`, and following symlinked boards, lanes and cards). Every card and comment is read as the board's validator reads it. A card is listed when it has no `waiting`, its newest ask has no later human comment and no human reply (an Add Context click, the fixed body `Context: Add the context this record leaves out` in reply to an agent comment with no `ask` key, is neither), and the ask exists. An ask is an agent comment with an `ask` key (on any board, even a malformed one) or, only on a board whose guide is older than version 130, an agent comment whose first non-blank line starts with `@`. An agent is a comment whose `by` has `kind: agent`, and a human is a comment with no `by` or `kind: human`; any other kind is neither an ask nor an answer. |
| Writes | Nothing. Read-only. |
| Output | One line per listed card: `QUOTED <card> <ask uuid>` when an agent reply to the ask has a `>` quote line and a `**Given**:` line outside code fences, otherwise `NO-QUOTE <card> <ask uuid>`. Card names are printed escaped, so a tab or line break shows as `\t` or `\n`. Then a tally line `QUOTED <n>, NO-QUOTE <m>`. Nothing when no card is listed. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | Nothing was listed, or only QUOTED cards. | Nothing. Read-only. |
| `1` | At least one NO-QUOTE. | Nothing. |
| `2` | A missing path, a path that is not a folder, a board whose guide is older than version 130 or missing (the guide floor), a bad flag, a bad or repeated `--since`, no argument, or a file it could not read or that is outside the written form (named `unread`, see Conventions), including one gone since the listing (`cannot be read; unread`) or added since it outside the written form. Listed cards still print, and `2` wins over `1`. | Nothing. |

- An ask that never received any reply also shows as NO-QUOTE.
- A card one of whose files it cannot read (outside the written form, denied, or gone between the listing and the read) is named on standard error and gets no line, and the exit code becomes `2`: no verdict is given from part of a thread.
- It is looser than `lint-ask.sh`: it looks only for the `ask` key, and nothing else about the ask is checked.
- A comment with no readable UTC stamp, or one with an offset, is not an ask and orders nothing. Dot folders and `attachments` are skipped.
- Stamps with fractional seconds are read to the whole second; stamps with an offset are treated as unreadable and the comment is ignored.

## `move-card.sh`

Moves a card to another lane, restamps it, and sets its position in the lane. Use it for any change of lane. To start a card, use `start-card.sh`, which also takes the card's lease.

```sh
move-card.sh <board> <card-uuid-or-prefix> <lane-title> \
  --model m \
  [--name n] \
  [--session s] \
  [--comment F] \
  [--top|--bottom|--order N]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The `.lanework` folder. |
| `<card-uuid-or-prefix>` | Yes | | The full card UUID, or a lowercase prefix of 8 to 36 characters (hex digits and hyphens) that matches exactly one card. |
| `<lane-title>` | Yes | | Title of the destination lane. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamp. |
| `--name n` | No | `claude` | Author name for the stamp. |
| `--session s` | No | | Session id added to the stamp. |
| `--comment F` | No | | A file to post as a comment on the card, through `post-comment.sh`, just before the move and only once every refusal has passed. It must pass `lint-ask.sh`, so a question cannot be posted this way; use `post-ask.sh`. |
| `--top`, `--bottom`, `--order N` | No | `--bottom` | Place the card at the top or bottom of the lane, or at the exact position `N`, a number, such as the one the card had before. Giving more than one of the three, other than the same flag twice, exits 2. |
| `CLAUDE_CODE_SESSION_ID` (environment) | No | | When set, the script asks `lease.sh check` before moving. It is not taken from `--session`. |

| Behavior | Detail |
|---|---|
| Reads | The board's lanes (the `index.md` of each lane holding a card that matches the prefix, which must be readable and in the written form), the destination lane's `order` values, the card, and the board's validator. |
| Writes | The card's `modified` stamp and its `order` (bottom: highest in the lane plus 1024; top: half the lowest, or the lowest minus 1024 if that is 0 or less; 1024 in an empty lane; or the number given to `--order`). Other frontmatter lines are kept as they were, except that the indented lines of a block-form `order` or `modified` go with their key. Then it moves the card folder into the destination lane. With `--comment`, a comment is also written. |
| Git | Not touched. |
| Output | The card's new path. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The card was moved. | The moved card, and the comment if one was given. |
| `1` | Refused: not a board, a board whose guide is older than version 130 or missing (the guide floor), a folder at the board's top level that it cannot read (a lane or any other folder, since any may hold the card), a lane holding a matching card whose `index.md` cannot be read or is outside the written form (the file named), no such lane, the card is already in that lane (reordering within a lane is not a move), the destination already holds a folder with the card's id, an unreadable `--comment`, a card that starts with a byte-order mark, a card with no frontmatter, a card the board's validator already rejects before the move, a brace in the restamped lines, the lease check failed for another reason, or the comment was refused; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a `--comment` that is not UTF-8. | Nothing. |
| `1` | The board's validator rejected the card after the move, or printed a deprecated-key warning that the move introduced. | The moved card, and the comment if one was given. |
| `2` | Usage error: fewer than three arguments, no model, a bad flag, a flag with no value, more than one of `--top`, `--bottom` and `--order`, an `--order` that is not a number, a bad prefix, no card or several matching, or an empty or control-character or non-UTF-8 value in `--model`, `--name` or `--session`. | Nothing. |
| `3` | This session's lease on the card was lost, whether found by the check before the move or by `post-comment.sh` for `--comment`. | Only the Lease lost record. The card is not moved. |

- The card's `waiting` key is never touched. A question stays marked as waiting until `post-ask.sh` replaces it or the owner or a hand edit clears it. Use `lint-waiting-clears.sh` to find asks whose mark went missing.
- With `--comment`, the comment is posted after every refusal has passed and just before the move. If the validator then fails, both the move and the comment stay.
- A lease is never released here. If `lease.sh` is missing, a note is printed and the check is skipped.
- When a session id is set, the session never held a lease on the card, and the destination is a working lane (`Active` or `Working`), the move still happens, but a note says the card went in unstaked and points to `start-card.sh`.
- A deprecated-key warning the card already carried before the move is left as written, with a note that names `lanework/scripts/heal-board.py`, and the exit is still `0`.
- A `note:` line that cannot be written (standard error closed, or a pipe whose reader has gone) is dropped. It changes neither the output nor the exit code.

## `post-ask.sh`

Posts a comment that asks a person something and, in the same step, marks the card as waiting on that person. Use it whenever an agent needs an answer. The comment carries an `ask` key that names who is asked and lists the options, which the app draws as buttons.

```sh
post-ask.sh <board> <card-uuid> \
  --body F \
  --model m \
  --for <handle|anyone> \
  [--for <handle>]... \
  [--option "<Label>: <text>"]... \
  [--name n] \
  [--session s] \
  [--in-reply-to u]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The `.lanework` folder. |
| `<card-uuid>` | Yes | | Full lowercase card UUID. |
| `--body F` | Yes | | File holding the question as plain prose, with no frontmatter, no handle and no option lines. It must pass `lint-ask.sh --writing`. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamp. |
| `--for <handle\|anyone>` | Yes | | Who is asked: one handle without `@`, made of letters, digits, `_` and `-`, or `anyone`. Repeat it to ask several people. `anyone` must be given alone, and is written in lower case whatever case you typed (`Anyone` lands as `anyone`); a person's handle keeps the spelling typed. A handle given twice (any case) counts once. |
| `--option "<Label>: <text>"` | No | | One option, in order, split at the first colon. Give two or more, or none. The standing last option, `Recap: Explain this in plain terms first`, is added for you unless the last option you give is already it. The rules for labels and text are those of `ask-key.py`. |
| `--name n` | No | `claude` | Author name for the stamp. |
| `--session s` | No | | Session id added to the stamp. |
| `--in-reply-to u` | No | | UUID of the comment this ask replies to. |
| `CLAUDE_CODE_SESSION_ID` (environment) | No | | Used by `post-comment.sh` for the lease check. |

| Behavior | Detail |
|---|---|
| Reads | The body file, the card, the card's existing comments (to find the newest stamp), and the board's guide. |
| Writes | One new comment on the card (through `post-comment.sh`) with the `ask` key built by `ask-key.py`, then the card's frontmatter: its `waiting` key is set to `{for: <handle or list>, since: <the ask's time>, comment: <the ask's uuid>}`, replacing any earlier `waiting`, and `modified` is restamped. Every other frontmatter line is kept as it was. The script waits until the clock is at least one second past the card's newest comment before posting. The key and the whole comment are checked before anything is written. |
| Git | Not touched. |
| Output | The new comment's UUID. Any warnings from `lint-ask.sh` are printed, and the ask is posted anyway. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The ask was posted and the card updated. | The new comment, and the card with `waiting` set. |
| `1` | Refused: not a board, a board whose guide is older than version 130 or missing (the guide floor), a bad UUID, an unreadable body, a body that is not UTF-8 (the line names `--body` as given), a card that starts with a byte-order mark, a card with a carriage return anywhere in it (the body included), a card that is not valid UTF-8 (anywhere in it, the body included), a card with no frontmatter (its first line is not exactly `---`), a card whose closing line (the first later line that starts with `---`) is missing or not exactly `---`, the key refused (the reason codes are printed, such as one option or a label that is too long), a body that opens with a handle or holds an options block, a body or comment that fails `lint-ask.sh`, a comment on the card outside the written form or that cannot be read while the comments are read for the newest stamp (the file named; a card that moves to another lane meanwhile is found again and read there), a newest comment more than 30 seconds ahead of the clock, or `post-comment.sh` refused; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions). | Nothing. |
| `1` | The ask landed but the card could not be restamped. Set `waiting` by hand. | The new comment. The card is unchanged. |
| `2` | Usage error: fewer than two arguments, no model, no body, no `--for`, a bad flag, a flag with no value, a bad handle, `anyone` beside a handle, an empty or control-character or non-UTF-8 value in `--model`, `--name` or `--session`, or no card or several with that UUID, including a card that leaves the board while its comments are read. | Nothing. |
| `3` | This session's lease was lost. | Only the Lease lost record. `waiting` is untouched. |

- `--option` never takes more than the key allows: one option is refused, and so is a label longer than 24 characters or one that does not start with a letter.

## `post-comment.sh`

Adds one comment to a card, stamped from the clock. Use it for records and notes; use `post-ask.sh` when you need an answer.

```sh
post-comment.sh <board> <card-uuid> \
  --body F \
  --model m \
  [--name n] \
  [--session s] \
  [--in-reply-to u] \
  [--ahead 0-30] \
  [--release] \
  [--ask K] \
  [--attach FILE]...
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The `.lanework` folder. |
| `<card-uuid>` | Yes | | Full lowercase card UUID. |
| `--body F` | Yes | | File holding the comment text, with no frontmatter. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamp. |
| `--name n` | No | `claude` | Author name for the stamp. |
| `--session s` | No | | Session id added to the stamp. |
| `--in-reply-to u` | No | | UUID of the comment being answered. |
| `--ahead 0-30` | No | `0` | Stamp the comment this many seconds in the future, 0 to 30. |
| `--release` | No | | After the comment lands, release this session's lease on the card, only if the check found it held. |
| `--ask K` | No | | A file holding an `ask` block, the lines `ask-key.py emit` prints. `post-ask.sh` passes it for you; to ask a question, use `post-ask.sh` rather than this flag. The file's first line must be `ask:`. A pipe or `/dev/stdin` works: it is read once and whole. The board's guide must be version 130 or later. |
| `--attach FILE` | No | | A file to attach to the comment. Repeat it for several files. It cannot be combined with `--ask`: post the evidence as a record first, then ask. In the body, a link target `attach:<file name>`, as in `[the full walk](attach:review-r1.md)`, is rewritten to the attachment's path. Links inside code are left as written. |
| `CLAUDE_CODE_SESSION_ID` (environment) | No | | When set, runs `lease.sh check` just before writing. It is not taken from `--session`. |

| Behavior | Detail |
|---|---|
| Reads | The card, the card's existing comments (to avoid a duplicate second), the board's guide (for the lint), each `--attach` file, and the lease state when a session id is set. |
| Writes | A new `comments/<uuid>/index.md` under the card, built outside the board and moved in, with the `ask` block in its frontmatter when `--ask` is given. Each `--attach` file is copied into the comment's own folder as `attachments/<new uuid>/blob.<extension>`, or `blob` when the file has no extension, beside an `index.md` holding its `title` (the file name without its extension), its `extension`, and the comment's own stamps. The attachments arrive in the same move as the comment. The card's own frontmatter is not changed, unless the lease check renews a lapsed lease of this session. With `--release`, the lease is released through `lease.sh`. |
| Git | Not touched. |
| Output | The new comment's UUID. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The comment was posted. | The new comment. |
| `1` | Refused: not a board, a bad card or `--in-reply-to` UUID, an unreadable body or a body with frontmatter, another comment already has the same second, a comment on the card outside the written form or that cannot be read while the comments are read for that check (the file named; a card that moves to another lane meanwhile is found again and read there), `--ask` that is not an ask block, a board whose guide is older than version 130 or missing (the guide floor), a body that fails `lint-ask.sh` (with `--ask`, the key and the prose), a body that reads like a question but has no `--ask`, a brace in the stamp values, or the lease check failed for another reason; a card it decides from outside the written form, with a session id or `--release` (`frontmatter.py`; see Conventions), or a body or `--ask` block that is not UTF-8. | Nothing. |
| `1` | `--release` on a card that starts with a byte-order mark, refused before anything is written. | Nothing. |
| `1` | The comment landed but the release failed. Release the lease by hand. | The new comment. The lease is still held. |
| `2` | Usage error: fewer than two arguments, no model, no body, a bad flag, a flag with no value, a bad `--ahead` (not whole seconds, or over 30), an empty or control-character or non-UTF-8 value in `--model`, `--name` or `--session`, or no card or several with that UUID, including a card that leaves the board while its comments are read. | Nothing. |
| `2` | An `--attach` refusal: `--attach` with `--ask`, a file that is missing, unreadable, empty or a directory, two files with the same name, or a body link `attach:<name>` that no `--attach` file matches. One line says what to do. | Nothing. |
| `3` | This session's lease was lost. | Nothing, except the Lease lost record. |

- A body with no `--ask` that opens with a handle, or that has option lines under a question, is refused as a look-alike: post it with `post-ask.sh`. Other comments that `lint-ask.sh` only warns about are posted, with the warnings printed.
- A record (no `--ask`, and not posted by `post-ask.sh`) gets up to three warnings, one line each on stderr starting `post-comment.sh: warning: `, printed only after the body has passed every refusal. They never change the exit code or stop the write. Code fences are not read; the third check also skips `>` quote lines and inline code spans. They are: the first non-blank line runs over 40 words (it is the conclusion, one sentence); the body is over 340 words and has no `--attach` (attach bulky output, link what the thread already holds); a line ends with `?`, trailing space, `*`, `_`, `)` and `"` ignored (a record asks nothing; post it with `post-ask.sh`), reporting the first such line number in the body file.
- The same-second check is a check, not a lock, so two posters started together can still collide; pass `--ahead 1` to step past a comment.
- If `lease.sh` is missing, a note is printed and the check is skipped.
- With `--release` and no lease held, a note is printed and the exit is still `0`.

## `start-card.sh`

Starts a work order in one step: takes the card's lease, moves the card into the board's working lane, and posts its START record. Use it instead of doing the three by hand, so a started card always has a lease and a record.

```sh
start-card.sh <board> <card-uuid> \
  --comment F \
  --model m \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The `.lanework` folder. |
| `<card-uuid>` | Yes | | Full lowercase card UUID. |
| `--comment F` | Yes | | File holding the START record, a bare body with no frontmatter. Its first non-blank line must open with `START` (bold is fine) and must not be a shaping start. It is read once, whole, so a pipe or `/dev/stdin` works. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamp. |
| `--name n` | No | `claude` | Author name for the stamp. |
| `--session s` | No | | Session id added to the stamp. It is only a label. The lease holder is always `CLAUDE_CODE_SESSION_ID`. |
| `CLAUDE_CODE_SESSION_ID` (environment) | Yes | | The session that takes the lease. Without it the script refuses. |
| `CLAUDE_PID` (environment) | Yes | | The session's process, which the lease's timer needs. Without it the script refuses. |

| Behavior | Detail |
|---|---|
| Reads | The board's lanes, the card, its comments, the current leases, and the START file. The working lane is the first of `Active` and `Working` that the board has. |
| Writes | In order: the lease on the card (through `lease.sh stake`), the card moved into the working lane (through `move-card.sh`), and the START comment (through `post-comment.sh`), posted after the move. Nothing else. |
| Git | Not touched. |
| Output | `started <first 8 characters of the id> in <lane>` and then the card's `lanework://` link. When the stake takes over a lapsed lease, the previous holder's `prior:` line is printed first. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The card was started. | The lease, the card in the working lane, and the START comment. |
| `1` | Refused before anything was written: not a board, a board whose guide is older than version 130 or missing (the guide floor), not a lowercase card UUID, no such card or several, a card that starts with a byte-order mark, the card's lane `index.md` or a comment on the card that cannot be read or is outside the written form (the file named; a card that moves to another lane while they are read is found again and read there), an unreadable `--comment` or one that is not a START record, no working lane, a plan board (one with a `Frontier` lane, whose tickets are claimed with the plan skill), a card that is not in `Approved` (on a board with an `Approved` lane) or already in the working lane, no `CLAUDE_CODE_SESSION_ID` or `CLAUDE_PID`, no `lease.sh`, or the lease refused because another session holds the card; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a `--comment` that is not UTF-8. | Nothing, except a takeover notice that `lease.sh` may already have posted. |
| `1` | The lease was taken but the move or the record failed. The script's message names the step. | Undone as far as possible: see the notes. |
| `2` | Usage error: a missing argument, flag or flag value, no `--comment`, no model, an unknown flag, or an empty or control-character or non-UTF-8 value in `--model`, `--name` or `--session`. | Nothing. |
| `3` | This session's lease on the card is lost. | Only the Lease lost record. |
| `129`, `130`, `143` | The script was stopped by a signal (SIGHUP, SIGINT, SIGTERM). Nothing is printed to standard output, and one line on standard error says whether the card started. | Cleaned up as described in the notes. |

- A card may also be started again from the working lane (a restart). Then it is not moved, and a lease this session already held is kept.
- On a board with no `Approved` lane, the card may come from any lane and the source lane is not checked.
- If the move or the record fails, or a signal arrives, the script undoes what it did, best effort. A card it moved goes back to its old lane and position, and a lease it took is released. A lease this session held before the call is kept. If the card cannot be moved back, the lease is kept so the session that tidies up holds it.
- If a signal arrives after the START was written, the card counts as started and nothing is undone. If the card's comments cannot be read at that point, whether the START landed is unknown, so nothing is undone and the message says so.
- Taking over a lapsed lease waits for the takeover notice, about two minutes, so give the call a timeout longer than that.
