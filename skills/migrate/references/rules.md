# Migrate rules

The single source for what `scripts/migrate-asks.py` does. Python 3, standard library only.

## What it reads

- Live comments only: `<lane>/<card>/comments/<uuid>/index.md`. Any folder starting with `.` (`.trash/`) is skipped. A symlinked lane, card, `comments` or comment folder, or a symlinked `index.md`, is never followed, whether it points outside the board or inside it, and so is anything whose real path leaves the board: one `skip` line, nothing written. Cards are read for `waiting` only.
- The old body reading, ported from the app: the first non-blank line; mention tokens (`@handle`; not in a code span or fence, not against a handle character, so an email is none); option lines `<spaces>- <label>: <text>` (label = an ASCII letter first, no colon, 24 characters or fewer; text not empty); the scan stops at a line starting `Why now:`, `If no answer:` or `Context:`.
- A body reads as a question when it has two or more options and any of: line 1 opens with a mention; `?` on line 1; a line exactly `Options:` above the first option; `@anyone` anywhere on line 1.
- **The question mark alone is not converted** (ruling): two or more options, a `?` on line 1, and no opening handle, no `@anyone` on line 1 and no `Options:` line. It is most often a record with a bullet list. `skip` line, "reads as a question by its question mark alone: check by hand", file untouched. With an `Options:` line the same body converts.
- Lines are split on `\n` alone, as the app did, so on a CRLF body the CR stays on its line while it is read: `Options:\r` is not an `Options:` line, a `\r`-only line is not blank, `- A: \r` has non-empty text. A CR never reaches the key: a trailing CR is cut from label and text when writing, and an option whose text is then empty makes the comment a `skip` ("empty once its line ending is removed"). For the blank-line collapse a `\r`-only line counts as blank.
- A file with a byte-order mark is a `skip`: the validator fails it. Fix = heal the board (`lanework/references/writes.md` § Healing), or where the heal leaves the file, save it as UTF-8 without the mark.
- A label whose second code point joins the first into one grapheme (a combining mark other than UAX #29's SpacingMark exceptions (31 in Myanmar, Tai Tham and others: `NOT_SPACING_MARKS`), ZWJ or ZWNJ, an emoji modifier, a tag character U+E0020 to U+E007F, a half-width voiced mark U+FF9E or U+FF9F, Thai or Lao sara am U+0E33 or U+0EB3) is no option, as in the app, where the first character was not ASCII. The script's count of a label leaves out the same code points.
- Known differences from the app's reader, accepted and not seen on real boards: handle characters use Python's letter and digit classes, not Swift's; the boundary before `@` is read per code point, so `café@anyone` is a mention here; marks added after the Python build's Unicode tables are not joined.
- A CR anywhere else in an option line (a lone CR inside a label or text) makes the comment a `skip`. A broken symlink to a lane, card or comment folder is a `skip` too.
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
| the key built would be malformed (`ask_problems` from `work/scripts/ask-key.py`: blank or all-space text, a label over 24 characters, and so on) | untouched, `skip` line naming the codes |
| read as a question, at least two option-shaped lines (options plus doubtful ones), and a doubtful one: a non-ASCII label over 24 by this script's count holding a character that groups with a neighbour (Cc, Cf, Co, Cs, Cn, Sk, So, a virama, a Hangul jamo, a prepend letter that joins the character after it, or one that joins the character before it), so the app's grapheme count may differ | untouched, `skip` line: "an option label the old app may have counted differently". A lone doubtful line with no option converts as a no-options ask; a long precomposed label counts exactly and is simply no option |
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

- The `ask` lines go last in the frontmatter. Every other line is kept; no stamp changes. A key already there, bare or quoted (`ask:`, `"ask":`, `'ask':`), means migrated: untouched.
- Body: only the removals. Line 1 loses its opening handles, then one `:` or `,` right after the last of them, then its leading spaces and tabs; a line left empty goes. So `@kim: which?` leaves `which?`, and `@kim, @sam which?` leaves `@sam which?` (only `kim` is read as opening). A removal that leaves two blank lines together keeps one.
- CRLF: every kept line keeps its own CR, and added lines use the frontmatter's line ending.
- A file that is not UTF-8, has a BOM, or has no frontmatter block is a `skip`.
- Each file: temp file in its folder, then rename; mode kept.

## Refusals

- Not a board (no `index.md`): exit 1.
- The board is in a git repo and a comment it would rewrite has uncommitted changes (modified, staged, untracked): exit 1, nothing written, each file named. `--force` applies anyway. `--dry-run` never refuses; it notes the files on stderr. A board outside a repo is never refused.
- The board's guide line is below `lanework/scripts/lib.sh` `ASK_KEY_ONLY_GUIDE` (the first with the `ask` key; older builds draw no buttons for it): exit 1, nothing written, one stderr line naming the board's number and the gate's. The script asks `lib.sh` (`key_only_asks`), so the number lives there. No guide file passes; a guide file with no readable number, or one that cannot be read, is refused. No override flag: it would write what the guide forbids; the remedy is opening the board once in the current app, which rewrites the guide. `--dry-run` still prints its plan, exits 0 and adds a stderr note that applying would refuse.
- `lanework/scripts/lib.sh` cannot be read or sourced (skills not installed side by side): exit 1, nothing written, one stderr line naming `lib.sh` and its path; a broken install, not the app. A guide with no readable number gets its own line ("no readable version number"), with the app remedy. Under `--dry-run` each is a stderr note and exit 0, so a wrapper over every board survives a bad install.
- Bad arguments: exit 2.

## Output

First `board <path as given>`, so output over several boards is traceable. Then one line per comment: `convert <path>: <what>` or `skip <path>: <why>`, paths relative to the board, in path order. Last line `converted N, skipped M`; under `--dry-run` `would convert N, skipped M`.
