# A `--body` that is not a plain path: measured

Throwaway boards outside the repo, `main` at `88fea03f`, macOS `/bin/bash` 3.2. No smoke section run.

## Why the bytes go

- A pipe (`<(...)`, `cmd | ... --body /dev/stdin`) is read once. The first reader (`head -1`, or an `awk`) takes up to 64 KB; the next reader gets what is left.
- `/dev/stdin` fed from a regular file or a here-document passes `[ -f ]` and `[ -r ]`. On macOS each open of it shares one file offset, so the second reader starts where `head -1` stopped: after line 1.

## Six scripts take `--body`

| Script | Reads of the body | Pipe | `/dev/stdin` from a file |
|---|---|---|---|
| `work/scripts/file-card.sh` | 2: `head -1`, `cat` | Body empty under 64 KB; above it the first 64 KB gone, the rest starts mid-line. Exit 0 | Line 1 gone. Exit 0 |
| `work/scripts/post-comment.sh` | 3: `head -1`, the `attach:` perl, the warnings perl | Comment empty under 64 KB, cut above. Exit 0. No warning fires | Line 1 gone (a record's conclusion). Exit 0 |
| `discovery/scripts/file-question.sh` | 5 or more: Options, first paragraph, Recommended, `cat` | Card body empty; the ask keeps its options, loses its prose and its recommendation. Exit 0 | Card body empty; the ask's prose is the Recommended text. Exit 0 |
| `work/scripts/post-ask.sh` | 1: `cp` into its stage | Whole | Whole |
| `plan/scripts/file-ticket.sh` | 1: `cat` | Whole | Whole |
| `discovery/scripts/file-record.sh` | 1: `cat` | Whole | Whole |

## Numbers

`file-card.sh`, body bytes landed of bytes given:

| Body | `<(cat F)` and `cat F \| ... /dev/stdin` | `--body /dev/stdin < F` |
|---|---|---|
| 197 bytes | 0 | 186 (line 1, 11 bytes, gone) |
| 187907 bytes | 122371, first line `t to make it longer` | 187896 |
| 2548907 bytes | 2483371, same cut | 2548896 |
| Here-document, 2 lines | | line 2 only |

`post-comment.sh`: 33 bytes through `<(...)` lands 0; through `/dev/stdin < F` lands 13 (line 1 gone). 178910 bytes through `<(...)` lands 113374, cut mid-line.

A named FIFO as `--body` of `file-card.sh`: `head -1` returns, the writer exits, the later `cat` waits for a writer that never comes. The script hung past 120 s and was killed.

A directory as `--body` of `file-card.sh` was not measured to the end (the run stopped at the FIFO).

## What the regular-file test would miss

`[ -f /dev/stdin ]` is true when stdin is a file or a here-document, and both lose line 1. A refusal keyed on "not a regular file" stops the pipe and lets these through. It would also refuse the pipe in the three scripts that take one whole today.

## Crossing cards

- The title and body bytes card (686550c2) adds `utf8_free "$BODY"` to `file-card.sh` after the frontmatter check: one more read of the path. With a copy taken first, a check on the path reads a drained pipe, passes, and the bad bytes land from the copy. The check must read the copy.
- The other-filing-scripts follow-up (8bec7514) would add the same read to `file-ticket.sh` and `file-record.sh`, which are whole today only because they read once.
- The carry-on stderr card (a02ebda3) edits other lines of `file-card.sh` and `post-comment.sh`: textual overlap only.
