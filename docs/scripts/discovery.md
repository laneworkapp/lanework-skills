# `discovery` scripts

[All scripts](README.md)

A discovery board examines a topic one question card at a time. Its lanes are Brief, Facts, Asked, Settled, Decisions and Parked.

## `file-question.sh`

Files a new question card into the Asked lane of a discovery board, with a founding comment and an ask comment for the owner. The ask carries an `ask` key that says who the question is for and what its options are, and the app draws the options as buttons. Run it each time you want the owner to rule on a new question.

```sh
file-question.sh <board> "<title>" \
  --round N \
  --body F \
  --model m \
  [--ask F] \
  [--depends <link>]... \
  [--why T] \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the `.lanework` board folder. |
| `<title>` | Yes | | Card title, without a Q number. |
| `--round N` | Yes | | Round number, shown as a `Round N` label on the card. |
| `--body F` | Yes | | Path to a readable file holding the card body. The bullets of its `## Options` section (`- Label: text`) become the ask's options. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. |
| `--ask F` | No | Built from the body: its first paragraph (everything above the first `##`), the first sentence of Recommended, an "If no answer" line, and a `Context: body.` line. | Path to a file holding the text of the ask comment, written as given. It must be plain prose, with no leading `@handle` and no options list, because the options always come from the body. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--depends <link>` | No | | A link added to a `## Depends on` list at the end of the body. It is written as given and not checked. Repeatable. |
| `--why T` | No | `**On the frontier now.**` | Text of the founding comment. |
| `--name n` | No | `claude` | Author name in stamps. It must not be empty. |
| `--session s` | No | | Session label added to stamps. |

| Behavior | Detail |
|---|---|
| Reads | The body and ask files, the board's `index.md`, its guide file (for the guide version and the owner handle), the Asked lane, the card template `templates/question-card.md`, and the `ask-key.py` and `lint-ask.sh` helpers of the work skill. |
| Writes | One new card folder in Asked, built outside the board and moved in whole, holding `index.md` and two comments: the founding comment, then the ask comment one second later. The card's `waiting` field names who the ask is for and points at the ask comment. The card's labels are `Round N` plus the Asked lane's default labels, and its frontmatter is written in the compact form. |
| Git | Not touched. |
| Output | Three lines: the card's `lanework://` link, `short id <first 8 characters>`, and `ask comment <uuid>`, then `cite Q<n>`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The card was filed. | The new card in Asked, with its two comments. |
| `1` | Not a board, a board whose guide is older than version 130 or missing (the guide floor), no Asked lane, an Asked `card-defaults` or a board `config` that a comment cuts short, or a brace in the stamp values; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a title, `--round`, `--why`, `--depends`, body or `--ask` text that is not UTF-8 (the line names the argument as given). | Nothing. |
| `1` | The body's options make a malformed ask (a single option, a bad or repeated label, or an empty option text; the reason codes are printed to stdout), the `--ask` text opens with a handle or carries an options list, or the work skill's `ask-key.py` is missing. | Nothing. |
| `2` | A usage error: a missing positional argument or flag value, an unknown flag, no `--round`, an unreadable `--body` or `--ask`, no model, an empty `--name` or `--model`, or a control character or a byte that is not UTF-8 in a stamp value. For an unknown flag, the usage line follows the message on stderr. | Nothing. |

- The card gets `cite-as: Q<n>` and a bare title.
- The ask is for `@anyone`. The same name goes into the ask and into the card's `waiting` field.
- The question is the `ask` key on the comment. The options come from the body's `## Options` bullets, followed by the standing last option `Recap: Explain this in plain terms first`. A body with no Options section gives an ask with no buttons.
- The ask is checked with the work skill's `lint-ask.sh`. Problems are printed as warnings and never stop the script, except the body-shape check above. If `lint-ask.sh` is missing or not executable, a warning is printed and the card is still filed.

## `file-record.sh`

Files an ADR or PDR (a decision record) into the Decisions lane, based on a question's ruling. Run it before `settle-question.sh`, so the ruling can link to the record.

```sh
file-record.sh <board> <question-card-uuid> \
  --record ADR|PDR \
  --title t \
  --body F \
  --model m \
  [--from <lane title>] \
  [--supersedes <record-uuid>]... \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the board folder. |
| `<question-card-uuid>` | Yes | | Full lowercase uuid of the question card. |
| `--record ADR\|PDR` | Yes | | Which kind of record to file. |
| `--title t` | Yes | | Record title, without the kind prefix. |
| `--body F` | Yes | | Path to a readable file holding the record text. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. |
| `--from <lane title>` | No | `Asked` | Lane the question card must currently be in. A plan board would use `Working`. |
| `--supersedes <record-uuid>` | No | | Full uuid of an existing Decisions card this record replaces. Repeatable. |
| `--name n` | No | `claude` | Author name in stamps. It must not be empty. |
| `--session s` | No | | Session label added to stamps. |

| Behavior | Detail |
|---|---|
| Reads | The body file, the board and its guide version, the Decisions lane, the question card (for its citation or title), each `--supersedes` target, and `templates/record.md`. |
| Writes | One new card at the bottom of Decisions, built outside the board and moved in whole, with its frontmatter in the compact form. It carries a `Record` label (ADR or PDR), an `accepted` status label and the Decisions lane's default labels. Its first body line is `Question: [<citation or title>](link)`, followed by the body text. Each `--supersedes` adds a `supersedes` relation file inside the new card; the older card is not touched. No comments are written and the card has no `waiting` field. |
| Git | Not touched. |
| Output | The new card's `lanework://` link, then a second line `cite ADR<n>` (or `PDR<n>`). |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The record was filed. | The new card in Decisions, with one relation file per `--supersedes`. |
| `1` | Not a board, a board whose guide is older than version 130 or missing (the guide floor), no Decisions or source lane, a question uuid that is not lowercase, a question not in the source lane, a `--supersedes` target that is not a full uuid of a card in Decisions, a Decisions `card-defaults` or a board `config` that a comment cuts short, or a brace in the frontmatter; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a `--title` that is not UTF-8, or a body that is not UTF-8. | Nothing. |
| `2` | A usage error: a missing positional argument or flag value, an unknown flag, a `--record` that is not `ADR` or `PDR`, no `--title`, an unreadable `--body`, no model, an empty `--name` or `--model`, or a control character or a byte that is not UTF-8 in a stamp value. For an unknown flag, the usage line follows the message on stderr. | Nothing. |

- The question must still be in the source lane, because a settled card is never edited.
- The card gets `cite-as: ADR<n>` or `PDR<n>` and a bare title.

## `found-discovery-board.sh`

Creates a new discovery board folder with its lanes (Brief, Facts, Asked, Settled, Decisions, Parked), by calling the shared `found-board.sh` with the discovery templates. Run it once to start a topic.

```sh
found-discovery-board.sh "<path>/<Topic> Discovery.lanework" ["Title"] \
  --model m \
  [--labels k,...] \
  [--name n]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<path>/<Topic> Discovery.lanework` | Yes | | Where to create the board. It must be missing or empty. Missing parent folders are created. |
| `"Title"` | No | The folder name without `.lanework` | Board title. It must not start with `--`. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. It is passed through to the shared script. |
| `--labels k,...` | No | Only the `round` kind | Extra label kinds from the shared catalog, added after the always-present `round` kind. Repeatable; repeats accumulate. |
| `--name n` | No | `claude` | Author name in stamps. It is passed through to the shared script. |

| Behavior | Detail |
|---|---|
| Reads | `templates/board.md` and `templates/lanes.md` in the discovery skill, and the shared label catalog. |
| Writes | Creates the board folder with its `index.md` and one folder per lane. Nothing else; the app adds its guide and schema files when it first opens the board. |
| Git | Not touched. |
| Output | `founded <board path>` and `board id <uuid>`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The board was created. | The board folder, with its `index.md` and one folder per lane. |
| `1` | The folder exists and is not empty, a folder or lane cannot be written, the label catalog is missing, or a brace in the stamp values. | Nothing. |
| `2` | A usage error: no path, `--labels` without a value, an unknown argument, no model, an empty or control-character or non-UTF-8 `--name` or `--model`, a label kind that is empty or unknown, a kind listed twice in one list, a blank title, or a template that is unreadable or does not render. | Nothing. |

- The topic used inside the board text is the title minus a trailing ` Discovery`.
- The `round` label is always included, so you only name extra kinds. A `round` in `--labels` is ignored.

## `settle-question.sh`

Writes the owner's ruling onto a question card and moves it to Settled or Parked. Run it after the owner has answered and any decision records have been filed.

```sh
settle-question.sh <board> <card-uuid> \
  --ruling F \
  --model m \
  [--to settled|parked] \
  [--record F [--reply <ask-uuid>]] \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the board folder. |
| `<card-uuid>` | Yes | | Full uuid of the card, found in whichever lane it is in. |
| `--ruling F` | Yes | | Path to a readable file; its text is appended under a `## Ruling` heading. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. |
| `--to settled\|parked` | No | `settled` | Destination lane. |
| `--record F` | No | | Path to a file holding the owner's words, posted as a comment on the card. It must contain a line starting with `>` (the quote) and a `**Given**` line. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--reply <ask-uuid>` | No | The card's `waiting.comment`, or its newest ask when `waiting` is gone (no reply link if there is none) | The ask comment the record answers. Only used with `--record`. |
| `--name n` | No | `claude` | Author name in stamps. It must not be empty. |
| `--session s` | No | | Session label added to stamps. |

| Behavior | Detail |
|---|---|
| Reads | The ruling and record files, the card and its comments, the board's `index.md` and guide file, and the Settled or Parked lane. |
| Writes | Rewrites the card's `index.md` (removes `waiting`; sets a new `order` and `modified`, adding either one the card lacks, and appends the ruling), adds the record comment if given (an agent comment replying to the ask), and moves the card to the bottom of the destination lane. Work is staged outside the board first. |
| Git | Not touched. |
| Output | `settled <short id> -> <Lane> (order N)`, then `record comment <uuid>` if one was posted, then the card's `lanework://` link. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The card was settled. | The card, rewritten and moved to the destination lane, and the record comment if one was given. |
| `1` | A board whose guide is older than version 130 or missing (the guide floor), no such lane or card, the card moved during the run, the card starts with a byte order mark or holds a carriage return (CRLF line endings), the waiting check could not run, the waiting check script is missing or not executable, the card is waiting (or had `waiting` cleared after a `Recap:` click) and no owner answer is on it, or a triple brace after restamping; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a `--ruling` or `--record` that is not UTF-8; also a comment on the card it reads, or the board's `index.md`, outside the written form; or the card's `index.md`, a comment's `index.md` or the `comments` folder that cannot be read, named in the message. | Nothing. |
| `2` | A usage error: a missing positional argument or flag value, an unknown flag, no model, an empty `--name` or `--model`, a control character or a byte that is not UTF-8 in a stamp value, a missing or unreadable ruling or record file, a record missing its `>` or `**Given**` line, or an invalid `--to`. For an unknown flag, the usage line follows the message on stderr. | Nothing. |

- When the card has `waiting` set, the script runs the work skill's `lint-waiting-clears.sh` first and refuses unless an owner comment, or the record you pass, answers the ask. That script must be present and executable, so install the work skill beside discovery.
- The same check runs when `waiting` was already cleared by the app after a click on the card: such a card still needs `--record` or a real owner answer to its newest ask. A card with no `waiting` and no click settles as before.
- A comment whose first body line starts with `Recap:`, written by a person (the click on the Recap option), is not counted as an owner answer. A byte order mark before that body line is ignored (one before the frontmatter is refused, as above), and the comment may be of any size.
- An Add Context click (a person's comment whose body is exactly `Context: Add the context this record leaves out`, in reply to an agent comment with no `ask` key) is not counted as an owner answer either, and it starts the waiting-clear lint as a Recap click does.
- When a `--record` does not answer the card's newest ask, the message names that ask and says the quote may be a bare `>`, may sit inside a code fence, or `--reply` may name a different ask.
- A card's newest ask is its newest agent comment that has an `ask` key.
- This is the one script that clears a card's `waiting` mark for you. The others leave it alone.
- Line endings in the ruling and record are converted to LF.
- The script does not check which lane the card starts in.
