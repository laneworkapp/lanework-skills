# Migrate rules

The single source for what `scripts/migrate-asks.py` does. Python 3, standard library only.

## What it reads

- Live comments only: `<lane>/<card>/comments/<uuid>/index.md`. Any folder starting with `.` (`.trash/`) is skipped. A symlinked comment is skipped with a `skip` line. Cards are read for `waiting` only.
- The old body reading, ported from the app: the first non-blank line; mention tokens (`@handle`; not in a code span or fence, not against a handle character, so an email is none); option lines `<spaces>- <label>: <text>` (label = an ASCII letter first, no colon, 24 characters or fewer; text not empty); the scan stops at a line starting `Why now:`, `If no answer:` or `Context:`.
- A body reads as a question when it has two or more options and any of: line 1 opens with a mention; `?` on line 1; a line exactly `Options:` above the first option; `@anyone` anywhere on line 1.
- A named handle in the middle of line 1 is not read: the app read it only for the one viewer it named.

## Conversion

| the old comment | result |
|---|---|
| two or more options, read as a question | `ask` with the options; option lines, `Options:` lines and opening handles leave the body |
| no options, line 1 opens with `@anyone` | `ask` with no options; opening handle leaves |
| no options, opens with a named handle, the comment's own card has `waiting.comment` = this comment | `ask` with no options; opening handle leaves |
| no options, opens with a named handle, nothing points at it | left alone, no output |
| exactly one option | read as no options; the option line stays |
| two labels equal ignoring case | untouched, `skip` line |
| already has an `ask` key, or no question | untouched, no output |

- **`for`**: every mention that opens line 1, contiguous (only spaces or tabs between them), lower-cased, repeats dropped. None, or `anyone` among them → `anyone`. One → scalar, several → list. `@kim, @sam` stops at the comma: `kim` only.
- **Options**: label trimmed, text as written, every one a double-quoted string (JSON escaping, `\u` for characters YAML takes badly).
- **Form** (the board validator reads it): block `ask:` with `for:` and `options:` on indented lines, each option a flow map on one line.

```yaml
ask:
  for: [kim, sam]
  options:
    - {label: Keep, text: "Leave the lane"}
    - {label: "Yes", text: "Say \"hi\": C:\\dir"}
```

## Bytes

- The `ask` lines go last in the frontmatter. Every other line is kept; no stamp changes.
- Body: only the removals. Line 1 loses its opening handles and then its leading spaces and tabs; a line left empty goes. A removal that leaves two blank lines together keeps one.
- CRLF: lines are read with the CR off, so a CR never rides into option text; every kept line keeps its own CR, and added lines use the frontmatter's line ending.
- A BOM is kept in front of the file. A file that is not UTF-8, or has no frontmatter block, is a `skip`.
- Each file: temp file in its folder, then rename; mode kept.

## Refusals

- Not a board (no `index.md`): exit 1.
- The board is in a git repo and a comment it would rewrite has uncommitted changes (modified, staged, untracked): exit 1, nothing written, each file named. `--force` applies anyway. `--dry-run` never refuses; it notes the files on stderr. A board outside a repo is never refused.
- Bad arguments: exit 2.

## Output

One line per comment: `convert <path>: <what>` or `skip <path>: <why>`, paths relative to the board, in path order. Last line `converted N, skipped M`; under `--dry-run` `would convert N, skipped M`.
