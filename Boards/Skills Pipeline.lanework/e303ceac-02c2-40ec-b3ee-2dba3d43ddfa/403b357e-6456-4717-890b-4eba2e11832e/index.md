---
schema: 1
kind: card
title: "read-board.sh fails silently without python3 or heal-board.py"
order: 172032
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T07:49:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:18:07Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`read-board.sh` says in one stderr line what is missing when `python3` or `heal-board.py` cannot be run, and exits 2 instead of 127 or 1.

## What is wrong

The read is one `python3 -B -` pass over `heal-board.py`'s parser, started right after the not-a-board check. Two faults, both measured on a throwaway board from `mktemp -d` (one lane, four cards):

- Run under a `PATH` of links to the tools the script needs, `python3` left out: bash prints `read-board.sh: line N: python3: command not found` and the script exits 127.
- Copy `read-board.sh` and `lib.sh` into an empty folder (no `heal-board.py` beside them) and run it: a Python traceback ending `FileNotFoundError ... heal-board.py`, exit 1. The header gives exit 1 to "not a board", so a caller reads a missing library as a bad board path. Copying `read-board.sh` alone stops earlier, at the `. lib.sh` line, with bash's own error; that is the same for every script and is left alone.

Neither names what is missing or what to do. `priorities_of` in `lib.sh` starts the same Python, but its caller runs it as `2>/dev/null || true`, so it is silent; the read pass is the one that fails loudly and unhelpfully. The card's first filing says the earlier line-read script still printed every line without priority suffixes when `python3` was missing; that script is gone from main and was not rechecked, and the proposal does not depend on it.

## Proposal

- After the not-a-board check (so a bad path still exits 1), check `command -v python3` and that `$LIB_DIR/heal-board.py` is readable. On failure print one line on stderr, nothing on stdout, and exit 2: `read-board.sh: python3 not found`, or `read-board.sh: cannot read <LIB_DIR>/heal-board.py: install the skills side by side`.
- Exit 2, not a new code. `lanework/references/writes.md` § Every write defines only 1 (refusal), 2 (usage) and 3 (lost lease) for every script, and `arm-pass.sh` already reads exit 2 as "usage or setup". The header line becomes `exit 2 usage or setup (no argument, an unknown argument, python3 or heal-board.py missing)`, so a caller that branches on 1 for "not a board" no longer sees a missing library as one.
- No fallback read without `python3`: it is more code than the message, and every other Lanework script that needs the parser already assumes it.

## Files

- `skills/lanework/scripts/read-board.sh`: the two checks before the Python start, and the exit line in the header.
- `tests/smoke.sh`: two cases beside the other read-board cases in `sec_arm_pass` (the "ties and titles" group).

## Verification

Smoke section `arm_pass`, new cases, each on a throwaway board:

- `python3` hidden: run `/bin/bash read-board.sh <board>` under a `PATH` holding links to `dirname`, `sed`, `awk`, `tr`, `cat`, `perl` and the other tools `lib.sh` needs, no `python3`. Want exit 2, stdout empty, stderr exactly the one `python3 not found` line. Before the fix: exit 127 and bash's `command not found`, so the case fails there.
- Library missing: copy `read-board.sh` and `lib.sh` (not `heal-board.py`) into a fresh folder. Want exit 2, stdout empty, one stderr line naming `heal-board.py`. Before the fix: a traceback and exit 1, so it fails there.
- The existing read-board cases (priorities, ties, titles, 1200 cards) pass unchanged.

## Done when

- Both faults print one stderr line naming the missing piece, nothing on stdout, and exit 2.
- A path that is not a board still exits 1; a normal read prints what it printed before.
- The header's exit line lists the new cause.

## Risks

- On a Mac without the command line tools, `/usr/bin/python3` is a shim: `command -v` finds it, and running it prompts an install and fails. That case is not caught here; the check only covers a `python3` that is absent from the path.
- The "python3 hidden" case needs a `PATH` of links that is just big enough for `lib.sh`; if `lib.sh` starts using another tool, the case fails with the wrong message. The case should assert the message, so that failure is visible.
- Other scripts that start the same Python (`lib.sh` `priorities_of`, `sign-board.py` callers) are not changed here.

## Recommendation

Build: two guard lines and one header line turn an unreadable failure into a named one, and exit 2 needs no new rule.

## Source

A note from the review of [read-board is too slow on a large board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f), [read-board breaks order ties by title, not by folder name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4c53814c-a961-4eac-8cd8-2e8b8c4669dd) and [read-board truncates a folded title and prints a wrong id for a title with a tab](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4).
