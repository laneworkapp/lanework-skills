# `plan` scripts

[All scripts](README.md)

A plan board breaks a destination into ticket cards. Its lanes are Map, Frontier, Blocked, Working, Resolved, Decisions and Out of scope.

## `claim-ticket.sh`

Takes a ticket from Frontier into Working for this session, after putting a lease on it so no other session works the same ticket. Run it before starting any work on a ticket.

```sh
claim-ticket.sh <board> <card-uuid> \
  --model m \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the board folder. |
| `<card-uuid>` | Yes | | Full lowercase uuid of a ticket in Frontier. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. |
| `--name n` | No | `claude` | Author name in stamps and the Claimed comment. It must not be empty. |
| `--session s` | No | | A label added to stamps and the comment only. It is not the lease holder. |
| `CLAUDE_CODE_SESSION_ID` (environment) | Yes | | The lease holder. |
| `CLAUDE_PID` (environment) | Yes | | The lease timer follows that process. |

| Behavior | Detail |
|---|---|
| Reads | The board, the card, and the lease list. |
| Writes | Calls the shared `lease.sh stake`, which puts a lease on the card and sets its `claimed` field (and may post a takeover notice). Then replaces the card's `order` and `modified` (adding either one it lacks), moves it to the bottom of Working, and adds a `**Claimed** by <name>` comment (with `, session <s>` if given). |
| Git | Not touched. |
| Output | Any `prior:` lines from the lease helper (the previous holder's last record, when taking over), then `claimed <short id> -> Working (order N)`, then the card's `lanework://` link. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The ticket was claimed. | The card in Working with its lease and the Claimed comment. |
| `1` | Not a board, a board whose guide is older than version 130 or missing (the guide floor), a uuid that is not lowercase, a missing Frontier or Working lane, a ticket that starts with a byte order mark, a card that is not in Frontier (or not on the board), no session id or `CLAUDE_PID`, or no `lease.sh`; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), the board's `index.md` included. | Nothing. |
| `1` | The lease was refused or lost. | Nothing, except a takeover notice that `lease.sh` already posted. |
| `1` | Any other failure before the card reached Working, such as the card leaving Frontier or the lease no longer being this session's. A lease this run just took is released. | Nothing. |
| `1` | A failure after the card was moved into Working. | The card in Working with its lease, at worst without the Claimed comment. |
| `2` | A usage error: a missing positional argument or flag value, an unknown flag, no model, an empty `--name` or `--model`, or a control character or a byte that is not UTF-8 in a stamp value. For an unknown flag, the usage line follows the message on stderr. | Nothing. |

- Taking over a lapsed lease waits for the takeover notice for up to two minutes, so give the call a timeout above that.
- Once the card has been moved into Working the claim stands: a later failure keeps the lease.
- A lease this session already held before the claim is renewed by the stake and is never released by a failed claim.
- A signal ends the run with the signal's own exit code and releases a lease this run just took. A kill that cannot be caught strands the lease; this session's next claim recovers it.

## `deps.sh`

A helper that `frontier.sh` and `resolve-ticket.sh` load to read a ticket's dependencies. You do not run it. A dependency is a `depends-on` relation on the dependent ticket, and the ticket body is never read for dependencies.

```sh
. lib.sh
. deps.sh
card_of <board> <uuid|link>
lane_of <board> <uuid>
deps_of <board> <card-folder>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `card_of <board> <uuid\|link>` | | | Finds a card's folder. A bare uuid must match exactly. A link `lanework://<board>/<card>` may be short: the board part is this board's id or a prefix of it (8 or more hex digits) and the card part is a full id or a unique prefix (8 or more). |
| `lane_of <board> <uuid>` | | | Prints the title of the lane that holds the card. |
| `deps_of <board> <card-folder>` | | | Prints one line per `depends-on` relation of the ticket. |

| Behavior | Detail |
|---|---|
| Reads | The card folders and lane titles of the board, and the live `depends-on` relation files of one ticket. The relation name may be in any case, with `_` or a space for `-`, and its value may be quoted. Relations in a `.trash` folder are skipped. |
| Writes | Nothing. |
| Git | Not touched. |
| Output | `card_of` prints the folder path, and `lane_of` the lane title; both print nothing when the card is not found. `deps_of` prints, for each dependency, the target's uuid, or `missing:<link>`, `elsewhere:<link>` (another board's card) or `ambiguous:<link>` (a short link matching several cards). The order is stable: tickets with a T number first, by number, then other found cards, then the rest. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | `card_of` found the card. | Nothing. |
| `1` | `card_of` found no such card, or the link names none. | Nothing. |
| `2` | `card_of` matched a short link to several cards. Run directly instead of sourced, the file exits `2` with `deps.sh: source it, never run it`. | Nothing. |
| `3` | `card_of` was given another board's link. | Nothing. |

- The codes above are the return codes of `card_of`. `lane_of` and `deps_of` do not fail on a missing card; they print the `missing:` form or nothing.
- A ticket's number comes from its `cite-as` value `T<n>`, or from a `T<n>: ` title prefix on older boards.

## `file-ticket.sh`

Files a new ticket card into Frontier, or into Blocked if any of its dependencies is not yet Resolved. Run it to add a ticket to a plan.

```sh
file-ticket.sh <board> "<title>" \
  --type grilling|research|prototype|task \
  --body F \
  --model m \
  [--depends <link>]... \
  [--why T] \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the board folder. |
| `<title>` | Yes | | Ticket title, without a T number. |
| `--type` | Yes | | One of `grilling`, `research`, `prototype`, `task`; sets the Ticket label. |
| `--body F` | Yes | | Path to a readable file holding the card body. It is used as written. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. |
| `--depends <link>` | No | | A `lanework://<this board's id>/<card-uuid>` link, with the full lowercase uuid, to a card already on the board. Each link becomes a `depends-on` relation on the new ticket. Repeatable. |
| `--why T` | No | `**Charted.**` | Text of the founding comment. |
| `--name n` | No | `claude` | Author name in stamps. It must not be empty. |
| `--session s` | No | | Session label added to stamps. |

| Behavior | Detail |
|---|---|
| Reads | The body file, the board and its guide version, the Frontier and Blocked lanes, each dependency card and the lane it is in, and `templates/ticket-card.md`. |
| Writes | One new card, built outside the board and moved in whole to the bottom of Frontier (no dependencies, or all Resolved) or Blocked. It holds the body, one `depends-on` relation file per `--depends`, and one founding comment. Its frontmatter is in the compact form, with a `Ticket` label carrying the type, and the destination lane's default labels are added. Nothing is written on a dependency card, and the new card has no `waiting` field. |
| Git | Not touched. |
| Output | The card's `lanework://` link, `short id <first 8 characters>`, and `<citation> -> <Frontier\|Blocked>`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The ticket was filed. | The new card in Frontier or Blocked, with its relations and its founding comment. |
| `1` | Not a board, a board whose guide is older than version 130 or missing (the guide floor), a missing Frontier or Blocked lane, a dependency that is not on the board, a dependency in Out of scope, a Frontier or Blocked `card-defaults` or a board `config` that a comment cuts short, or a brace in the stamp values or the frontmatter; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a title that is not UTF-8, or a body that is not UTF-8. | Nothing. |
| `2` | A usage error: a missing positional argument or flag value, an unknown flag, no model, an empty `--name` or `--model`, a control character or a byte that is not UTF-8 in a stamp value, a bad `--type`, an unreadable `--body`, or a `--depends` that is not a link to this board. For an unknown flag, the usage line follows the message on stderr. | Nothing. |

- File dependencies first, since each must already exist.
- Any dependency that is not in Resolved sends the ticket to Blocked.
- Dependencies live only in relations. Do not list them in the body, because nothing reads a `## Depends on` list any more.
- A ticket with no `--depends` files on any board.
- The card gets `cite-as: T<n>` and a bare title.
- The script does not check that a dependency is a ticket, only that it is a card on this board.

## `found-plan-board.sh`

Creates a new plan board folder with its lanes (Map, Frontier, Blocked, Working, Resolved, Decisions, Out of scope), by calling the shared `found-board.sh` with the plan templates. Run it once to start a plan.

```sh
found-plan-board.sh "<path>/<Topic> Plan.lanework" ["Title"] \
  --model m \
  [--labels k,...] \
  [--name n]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<path>/<Topic> Plan.lanework` | Yes | | Where to create the board. It must be missing or empty. |
| `"Title"` | No | The folder name without `.lanework` | Board title. It must not start with `--`. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. It is passed through to the shared script. |
| `--labels k,...` | No | No extra kinds | Extra label kinds from the shared catalog, added after the ticket, record and status kinds the board always has. Repeatable; repeats accumulate. |
| `--name n` | No | `claude` | Author name in stamps. It is passed through to the shared script. |

| Behavior | Detail |
|---|---|
| Reads | `templates/board.md` and `templates/lanes.md` in the plan skill, and the shared label catalog. |
| Writes | Creates the board folder with its `index.md` and one folder per lane. Nothing else; the app adds its guide and schema files when it first opens the board. |
| Git | Not touched. |
| Output | `founded <board path>` and `board id <uuid>`. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The board was created. | The board folder, with its `index.md` and one folder per lane. |
| `1` | The folder exists and is not empty, a template is unreadable, or a brace in the stamp values. | Nothing. |
| `2` | A usage error: no path, `--labels` without a value, an unknown argument, no model, an empty or control-character or non-UTF-8 `--name` or `--model`, a label kind that is empty or unknown, a kind listed twice in one list, or a blank title. | Nothing. |

- The topic used inside the board text is the title minus a trailing ` Plan`.

## `frontier.sh`

Prints the plan board's live tickets: Frontier in order (the top one is next), Blocked with what each is waiting on, and Working. It also warns about tickets sitting in the wrong lane. Run it to see what to work on next.

```sh
frontier.sh <board>
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the plan board folder. |

| Behavior | Detail |
|---|---|
| Reads | The board, its lanes, each ticket's order, `waiting` field, citation and title, and its `depends-on` relations (through `deps.sh`). A `## Depends on` list in a ticket body is not read. A file outside the written form is skipped and named `unread`. |
| Writes | Nothing. Read-only. |
| Git | Not touched. |
| Output | Three sections headed `== Frontier`, `== Blocked`, `== Working`. Each ticket is a line `<citation>: <title>  [short id](lanework://...)`, with `(waiting)` added when it is waiting on someone, in any of the three lanes. Under each Blocked ticket, a `waits on <ticket> (<lane>)` line per dependency that is not Resolved, or `waits on missing <link>`, `waits on elsewhere <link>` or `waits on ambiguous <link>` for a dependency that cannot be resolved. Warnings go to stderr, each starting `frontier.sh: drift:`: a Blocked ticket whose dependencies are all Resolved (or that has none), a Frontier ticket with an open dependency, and a dependency that is missing, on another board, a short link matching several cards, or Out of scope. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The listing was printed, whether or not warnings were issued. | Nothing. Read-only. |
| `1` | The argument is not a board, or a board whose guide is older than version 130 or missing (the guide floor). | Nothing. |
| `2` | No argument, more than one argument, or an argument starting with `-`, which is treated as an unknown flag. | Nothing. |

- Tickets without a citation are shown and named by title.
- A lane that does not exist prints its heading with no tickets.
- A Blocked ticket with no dependency relations gets a warning, with a hint if its body still holds an old `## Depends on` list that must be re-entered as relations.

## `resolve-ticket.sh`

Records how a ticket ended and moves it to Resolved, or to Out of scope. When a ticket is resolved it also moves any Blocked ticket whose dependencies are now all Resolved up to Frontier. Run it when the work on a ticket is done or the ticket is ruled out.

```sh
resolve-ticket.sh <board> <card-uuid> \
  --resolution F \
  --model m \
  [--to resolved|out-of-scope] \
  [--name n] \
  [--session s]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | Path to the board folder. |
| `<card-uuid>` | Yes | | Full lowercase uuid of the ticket. |
| `--resolution F` | Yes | | Path to a readable file; its text is appended under a `## Resolution` heading, written with LF line ends. A pipe or `/dev/stdin` works: it is read once and whole. |
| `--model m` | Yes | `CLAUDE_MODEL` | Model name for the stamps. |
| `--to resolved\|out-of-scope` | No | `resolved` | Destination. `resolved` needs the ticket to be in Working. `out-of-scope` accepts a ticket in Frontier, Blocked or Working. |
| `--name n` | No | `claude` | Author name in stamps. It must not be empty. |
| `--session s` | No | | Session label added to stamps. |
| `CLAUDE_CODE_SESSION_ID` (environment) | No | | Used to check this session's lease. Without it, a card that has a live or lapsed lease is refused. |

| Behavior | Detail |
|---|---|
| Reads | The resolution file, the card, the lanes, the lease state through `lease.sh`, and (for `resolved`) every Blocked ticket's `depends-on` relations. |
| Writes | Rewrites the card (removes `claimed`, whether or not a lease was held, sets a new `order` and `modified`, appends the resolution; a `waiting` field is left alone) and moves it to the bottom of the destination lane. If this session held a lease on it, releases the lease afterwards. For `resolved`, each Blocked ticket whose dependencies are all Resolved is moved to the bottom of Frontier with a fresh order and `modified`; its `waiting` field is kept. |
| Git | Not touched. |
| Output | `resolved <short id> -> <Lane> (order N)`, one `unblocked <citation or T number or title>` line per ticket moved up, then the card's `lanework://` link. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The ticket was resolved or ruled out. | The card in the destination lane with its resolution, any unblocked tickets moved to Frontier, and this session's lease released if it held one. |
| `1` | Not a board, a board whose guide is older than version 130 or missing (the guide floor), a uuid that is not lowercase, a missing destination lane, a card that is not on the board, the card in the wrong lane, the card moved during the run, a triple brace after restamping, the ticket (or a Blocked ticket this would unblock) starting with a byte order mark or holding a carriage return (CRLF line endings), another session's lease on the card, or the lease check failing; a file it writes or decides from outside the written form (`frontmatter.py`; see Conventions), or a `--resolution` that is not UTF-8; for `resolved`, no Blocked or Frontier lane found while some lane's `index.md` is outside the written form. | Nothing. |
| `1` | This session's lease on the card was lost. | Nothing from this script, except the Lease lost record that `lease.sh` posted. |
| `1` | The card was moved but releasing the lease failed. Release it by hand with `lease.sh release`. | The resolved card and any unblocked tickets; the lease is still held. |
| `2` | A usage error: a missing positional argument or flag value, an unknown flag, no model, an empty `--name` or `--model`, a control character or a byte that is not UTF-8 in a stamp value, a missing or unreadable resolution file, or an invalid `--to`. For an unknown flag, the usage line follows the message on stderr. | Nothing. |

- The lease is checked only when `CLAUDE_CODE_SESSION_ID` is set. A card with no lease, or a voided one, resolves normally. A live or lapsed lease held by another session refuses the run: stake it first.
- If `lease.sh` is not installed beside the plan skill, a note is printed and the lease is not checked.
- Tickets going out of scope do not unblock anything.
- A Blocked ticket is unblocked only if it has at least one `depends-on` relation and every one of them is now Resolved.
- A Blocked ticket with no dependencies is never moved by this script.
