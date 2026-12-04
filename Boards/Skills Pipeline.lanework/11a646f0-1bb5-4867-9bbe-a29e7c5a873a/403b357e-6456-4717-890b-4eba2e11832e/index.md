---
schema: 1
kind: card
title: "read-board.sh fails silently without python3 or heal-board.py"
order: 7168
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T07:49:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T07:49:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
`read-board.sh` fails without saying what is wrong when `python3` or `heal-board.py` is missing.

## What is wrong

`skills/lanework/scripts/read-board.sh:20` runs the whole read through `python3 -B - "$LIB_DIR/heal-board.py" ...`.

- With no `python3` on the path, the script exits 127 with the shell's `python3: command not found`. The earlier script exited 0 and printed every line without priority suffixes, because only the suffix needed `python3`.
- With `heal-board.py` missing, Python prints a traceback and exits 1. The script's header gives exit 1 to "not a board", so a caller reads a missing library as a bad board path.

Neither says what is wrong or what to do.

## Proposal

Before the Python pass, check `command -v python3` and that `$LIB_DIR/heal-board.py` is readable. When either fails, print one line on stderr naming it, for example "read-board.sh: python3 not found" or "read-board.sh: cannot read heal-board.py: install the skills side by side", and exit with a code the header lists for it, separate from 1 and 2.

## Files

- `skills/lanework/scripts/read-board.sh`: the checks before line 20 and the exit-code line in the header.
- `tests/smoke.sh`: a case with `python3` hidden from the path and one with a copy of the script that has no sibling library.

## Verification

Smoke cases for both faults on a throwaway board: the message is the one line, the exit code is the documented one, nothing is printed on stdout.

## Done when

- Both faults give a one-line message that names the missing piece and an exit code distinct from "not a board".
- A normal read is unchanged.

## Risks

- The earlier script worked without `python3`, minus priorities. Keeping that fallback is more code than the message; the message is the minimum.

## Source

A note from the review of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4).
