# Healing

The board's heal is in guide `.agentguide/tools.md`, read before any `--apply`: dry run first, run it when the validator fails or prints `DEPRECATED` and on files you didn't write, an H13 or H14 line listed → ask the owner before applying, no `modified` restamp, a record before a repair drops what a person wrote. This page: the plugin's copy, and what the guide leaves out.

- **Also heal** when a guide-version move retired a spelling, or a board was worked without the app. Always before fixing by hand.
- **Which copy**: the later heal version wins. `scripts/heal-board.py` is a hand port of the app's healer. The board's own, `.bin/lanework-heal.py` else `.schema/bin/lanework-heal.py`, at the port's version or later (its line 2, `# lanework-heal vN`) → run that one: `heal-board.py` exits 2 naming it. Older, no version stated, or unreadable → `heal-board.py` heals, with one stderr line saying so. `--ignore-board-copy` → `heal-board.py` regardless.
- **Run**: `python3 scripts/heal-board.py <board>` (dry run: lists, writes nothing) → read the list → `--apply --name <you> --model <model>` → validate (`writes.md` § Every write). **Commit the heal on its own.**
- **Output**: one line per repair, `<file>: <rule id> <code> <what>`. Ids, and what each repairs: the board's `.bin/HEAL.md` (older app: `.schema/HEAL.md`). A `skip` line = left for you, by hand.
- **Records**: a rerun never posts a record twice, the other copy's included. A value dropped on a board, a lane or the board's settings has no thread: left as written, a `skip` line.
- **Never touched**: `.trash/`, a foreign entry, an unknown key (unknown subkeys ride through a re-stamp), a missing `by` (it means the owner), and anything reached through a symlink (a `skip` line each; the rest heals).
- **Whole board to currency** (lane bodies, the pipeline sheet): the `heal` skill.
