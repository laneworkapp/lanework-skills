---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:15:09Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:15:09Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: the new stderr note can still leave a retired-key card moved with exit 1, and there are 4 notes.

- **Stance**: adversarial. The fixer's Phase-1 UNCERTAINTY was not "none", and the change alters when board writers refuse.
- **Round**: 1
- **Card**: [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d)
- **Branch**: `card/retired-keys` at `bb58a399`

**Blocking**

1. `skills/work/scripts/move-card.sh:150 @ bb58a399` "`! grep -q '^DEPRECATED ' <<<\"$OUT\" || echo \"move-card.sh: note: ${CID:0:8} carries DEPRECATED keys`": the note is a bare `echo` after the `mv`. Under `set -e` it is the last command of the `||` list, so a failing write to stderr exits the script. Scenario, measured on a throwaway board: `move-card.sh <board> <retired-key card> Shaping --model m 2>&-` gives exit 1 and an empty stdout, and the card is in Shaping. That is the half-completed move this card exists to end. The script already guards against exactly this three lines up (`:143` "the note never changes the exit or stdout: a subshell ignoring SIGPIPE, its failure ignored"), and smoke `start_card` case 12 holds the unstaked note to that bar with stderr closed. Fix: write both new notes the way `:145` writes its note, `( trap '' PIPE; echo ... >&2 ) || true`. That covers this one and `label-card.sh:84`, which with stderr closed exits 1 and writes nothing. Add one smoke case: a retired-key card moved with `2>&-` exits 0 and prints its new path.

**Notes**

1. `move-card.sh:87 @ bb58a399` "`the card fails the board's validator as read`": this refusal comes before the lease check, so a card that is invalid as read, under a lost lease, now exits 1 where it used to exit 3. The header puts the check among the refusals that precede the lease, the same as `bom_free`, so this is consistent and documented. No change needed.
2. `lib.sh deprecated_new @ bb58a399` "`gsub(/\/[0-9]+/, \"/N\", l)`": a pointer segment that starts with a digit is folded too, so `#/2fa` and `#/3fa` compare equal. Measured in `rv-unit`. `comm -13` with the same normalisation would behave the same way, and no schema property starts with a digit, so this changes nothing today.
3. The new cases never test the position-blind part of the comparison. `label-card.sh` appends the new label, so the kindless entry keeps its index (measured: `{text: "Old"}` stayed at index 1 after a label was added). Once [ba9b6ce7](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064) moves unreadable entries to the end of the list, it should add a case where an entry shifts position.
4. `start-card.sh` on a card that is invalid as read returns the card to Approved with no lease and no START. Its `modified` stamp is left rewritten, by the lease stake and release. That behaviour predates this card and belongs to `lease.sh`.

**Checked**

- **Correctness vs done-when**: the repro card, carrying `author`, `iconColor`, a bare `icon` and a kindless label, moves and is labelled, each with exit 0 and one note naming `heal-board.py`. Stdout is only the new path and the note goes to stderr only (measured). A line the write introduces still exits 1, shown by the stand-in validator case. A card that is invalid as read is refused before anything is written: it stays in its lane and the board is byte-identical (smoke). The one gap is Blocking 1.
- **Project conduct**: one commit holding only skill files, staged by explicit paths. The `writes.md` line matches the proposal, and the README sizes were updated. I found no "couldn't resolve X, so assume Y" reasoning.
- **Both paths**:
  - With no validator on the board, both scripts give the same note as before, exit 0, and the move or label lands, even on a card carrying `background: blue` (measured).
  - `start-card.sh` on a retired-key card: exit 0, the card is in Active with a lease, one START, and the note is passed through. On a card invalid as read: exit 1, "not started: in Approved, lease none, no START by this call", and the card is back in Approved (measured).
- **Fail-before**: OWN RUN agreed. I checked out the branch's `tests/smoke.sh` into the scratch worktree at `51f7e441` and ran `--only board_writes`. Result: 24 ok, then a stop on "label-card.sh on a card with retired keys ... (rc 1)" with the four DEPRECATED lines. That is the card's observable, not a script error, and it matches the fixer's FAIL-BEFORE.
  - On the branch, `board_writes` gave 27 passed and `start_card` 18 passed.
  - The cases discriminate. If `deprecated_new` always returned nothing, the stand-in validator case would fail. If it returned every line, the retired-key cases would fail. If it kept the path, the move case would fail, because the path changes when the card moves.
- **Test adequacy**: the cases sit in `sec_board_writes` next to the byte-order-mark cases and reuse `bom_pipeline`, `lanedir` and `sum`, so they are named and placed like their neighbours.
- **Blast radius**: the expected set was `lib.sh`, `move-card.sh`, `label-card.sh`, `writes.md`, smoke and the README sizes. The actual change is those six files, 88 lines added and 13 removed. No churn outside them.
- **Population**: `deprecated_new` was tested on 13 hand-written input pairs under bash 3.2.57 and `/usr/bin/awk`. The pairs covered: empty input on either side, a path change only, a position shift, multiset counts (1 to 2, and 2 to 2), backslashes, `%`, `&`, FAIL, WARN and summary lines ignored, digits inside key names, and a path that contains the marker text. 12 matched the expected result; the 13th is Note 2. The ad-hoc runs used 8 cards on 2 throwaway boards.

**Hypotheses**, written after reading the card and the diff, before running anything. 3 of 8 held.

1. The validator prints DEPRECATED lines with a prefix, so anchoring the match to `^DEPRECATED ` would let a new line through. Refuted: `Deprecation.line()` puts the word at the start of the line.
2. The key starts at `: deprecated at `, so a path change would show up as a new line. Refuted, measured.
3. The note can change the exit code after the `mv`. Held: Blocking 1.
4. On a card invalid as read, `start-card.sh` leaves a START or a lease behind. Refuted, measured.
5. `deprecated_new` breaks on backslashes or `%` under BSD awk. Refuted, because the values are passed through `ENVIRON`, not `-v` (measured).
6. The position-blind comparison is exercised by the tests. Held as a gap: Note 3.
7. The refusal before the lease check changes the exit code for a lost lease. Held, but documented: Note 1.
8. With no validator on the board, `BEFORE=""` misfires. Refuted, measured.
