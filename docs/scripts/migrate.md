# `migrate` scripts

[All scripts](README.md)

Converts a board's old-style questions to the `ask` frontmatter key.

## `migrate-asks.py`

Converts one board. It reads every live comment, and for each one that is an old-style question with no `ask` key, adds `ask` at the end of the frontmatter and removes the option lines, the `Options:` line and the opening handles from the body. Nothing else changes: no stamp and no other line. A second run changes nothing. The rules are in `skills/migrate/references/rules.md`.

```sh
migrate-asks.py <board> [--dry-run] [--force]
```

| Input | Required | Default | Meaning |
|---|---|---|---|
| `<board>` | Yes | | The board folder. It must contain an `index.md`. One board per run. |
| `--dry-run` | No | Off | Print the plan and write nothing. It does not refuse because of the guide or uncommitted files; it notes them on stderr and exits `0`. |
| `--force` | No | Off | Apply even when a comment it would rewrite has uncommitted changes. It does not override the guide check. |

| Behavior | Detail |
|---|---|
| Reads | Every comment at `<lane>/<card>/comments/<uuid>/index.md`, and each card's `index.md` for `waiting` only. Folders that start with a dot, such as `.trash/`, are skipped. A symlinked lane, card, `comments` or comment folder, or a symlinked `index.md`, is never followed: it gets one `skip` line. The board's guide version, through `lanework/scripts/lib.sh`, and the shared key check in `work/scripts/ask-key.py`. |
| Writes | Each converted comment, written whole to a temporary file in its own folder and then renamed over the original, with its mode kept. Line endings are kept as they are. Nothing else is written. |
| Git | Read-only. If the board is in a git repo, it runs `git status` to see whether a comment it would rewrite has uncommitted changes (modified, staged or untracked). It never stages or commits. A board outside a repo is never refused for this. |
| Output | First `board <path as given>`. Then one line per comment, in path order, paths relative to the board: `convert <path>: <what>` or `skip <path>: <why>`. Last `converted N, skipped M`, or `would convert N, skipped M` with `--dry-run`. A comment that is no question, one that already has `ask`, and an old question to a named handle that nothing points at are left alone and not printed. Problems go to stderr. |
| Requires | Python 3 (standard library only), `bash`, and `git` when the board is in a repo. The skill folders must sit side by side so `lib.sh` and `ask-key.py` are found. |

| Exit code | Meaning | Left on disk |
|---|---|---|
| `0` | The run finished, including a run with nothing to convert, and every dry run that got as far as a plan. | Converted comments, unless `--dry-run`. |
| `1` | A refusal: `<board>` has no `index.md`; the guide line is below the first one with the `ask` key, has no readable number, or cannot be read; `lib.sh` or `ask-key.py` cannot be loaded; or a comment it would rewrite has uncommitted changes and `--force` is not given. A stderr line says which. Also a failed write to a comment, or a failed `git status`. | Nothing for a refusal. For a failed write, the comments that were written before it stay converted, the failing one is unchanged, and an `error <path>` line goes to stderr. |
| `2` | A usage problem: no board, a second board, or an unknown flag. The usage line goes to stderr. | Nothing. |

- A board whose guide is too old has no override. Open the board once in the current Lanework app, which rewrites the guide, then run again. With `--dry-run` this is a stderr note and the plan still prints.
- A comment is a `skip` when it should not be converted automatically: a question mark alone with no handle or `Options:` line, two options with the same label ignoring case, an empty option text, a byte-order mark, no frontmatter, a file that is not UTF-8, a label the old app may have counted differently, or a key that would be malformed. Each is listed so you can fix it by hand, except that a file with a byte-order mark is fixed by healing the board, and by hand only where the heal leaves it.
- To run it on every board under a folder, use `find "<folder>" -type d -name '*.lanework' -prune -exec python3 migrate-asks.py {} --dry-run \;`. Drop `--dry-run` to apply.
- One board with several clones is migrated once, in one clone. The script never commits, so commit the result there and let the others pull it.
