# Arming the watch

Once, at start.

## Rules

Read `work/SKILL.md` and, through it, `lanework/references/authority.md`, by path. The watch can't rely on the model loading either skill.

## Boards

Each `/watch` argument is a board name or path:

- Path → that board.
- Name → match `<Name>.lanework` in the project's board folders, then `~/`'s (`lanework/references/finding.md`: folders, order, legacy offer, run before arming). No match or several → ask.
- No arguments → the one board across the project's board folders (`lanework/references/finding.md`: folders, order, legacy offer, run before arming). More than one, or none → ask which.

Then, **per board, now**: read the guide (its `.agentguide/` files too, before a write past an example: `lanework/references/authority.md`), the board body and **every lane body**, so later wake-ups act without re-reading, until one changes (`events.md` item 9). A lane body is the only place a lane says it's out of scope for agents.

## Check

Before the arming pass: the § Monitor command with `--check` as its first argument, once per Monitor to be armed (two boards with one folder name = two). Writes and watches nothing.

- Exit 0 → go on.
- Exit 2 → give the user the message; no arming pass, nothing armed. `needs fswatch` → tell them to `brew install fswatch`; arm nothing in its place.

## Arming pass

Once per board, after the reads. No event fires for what is already sitting, so classify every card now: `scripts/arm-pass.sh <board>`, passing every agent lane title when the board's bodies name lanes other than the `agent` rows of `lanework/references/board-kinds.md` (titles passed replace those rows, not add to them). A lane whose body puts it out of scope: its lines are skipped. Per line:

| line | do |
|---|---|
| `comment` | read the card whole (`events.md` item 3). Already answered (a later agent record answers it, or its ruling is folded in the body) → no reply, one report line. Else answer it as a new owner comment (`responding.md`). Either way, then carry on as `arm` when the card sits in an agent lane with no lease (Approved: its first card in pick order, `lanework/references/reading.md` § Pick order; a `held`, `stale` or `unmarked` line for the same card right after = a lease or an ask out, so no), because the script prints `comment` in place of `arm`. A thread answered without `in-reply-to` prints this line falsely; reading the card catches it |
| `arm` | a card in an agent lane with no lease (none, or voided by the clock guard) = work order, only when the lane body agrees and the card waits on nobody (no `waiting`): `responding.md` § A move into an agent lane. Else one report line. A START or plan comment is not a claim: only a lease is (`lanework/references/lease.md`) |
| `held` | report only: a valid lease, minutes left. Lane, title, minutes, in the arming message (§ Tell the user). Never worked, whoever holds it |
| `stale` | report only: a lapsed lease, minutes since its `until`. Same report place. Never worked, never taken over, never released: the owner frees it, or asks an agent to take it through `work` (the takeover waits two minutes, which an arming pass must not block on) |
| `unmarked` | report only: an open ask (no owner comment after it or in reply to it) on a card with no `waiting`; any lane but Done and the lanes the actor table marks `none`. Read the card whole first. Still open → set `waiting` on that ask by hand (the guide's § Mentions; `comment` = the ask's uuid), never post the ask again. Settled off the board (a record relays a ruling, withdraws the ask, or resumes after the owner acted) → one report line, no mark, post nothing. It prints in place of `arm`: the card waits on the owner, so it is no work order. How to post an ask: `work/references/writing.md` § The ask |
| `unstaked` | report only: a card in a working lane worked by a session with no lease on it (an agent comment carrying a session, whatever it says, except a merge comment, session `merge`: no work; no `claimed`, no `waiting`). Any `arm` line before it stands (a comment is no claim); an unmarked card has none. Lane and title in the arming message; working it = starting it again (`work/references/lead.md` § Dispatch) |
| `unread` | report only: a file the sweep did not read (outside the written form, or unopenable; stderr names rule and line). Path in the arming message. Decide nothing from it, never fix it unasked. Card file → no other line for the card; comment → only `held`/`stale` for its card; lane file → its cards not swept; card file in Approved → nothing armed there |

Done is never swept. A card in a non-agent lane: no work order, report. The script reads leases once through `lanework/scripts/lease.sh list` and writes nothing. That call failing = exit 1 with `comment` lines only and a stderr note: report it, arm nothing that pass. Exit 2 = the sweep did not run or stopped part way (stderr says why): lines already printed are partial; report it, arm nothing that pass.

## Monitor

One persistent Monitor (`persistent: true`) for all boards:

```bash
<skills>/watch/scripts/watch-boards.sh --skills '<skills root>' '<scratchpad>/board-snapshot.txt' '<absolute board path>' ['<absolute board path>'...]
```

- `<skills root>` = the folder holding `watch/`, `work/` and `lanework/`, each a real folder or a symlink (a root without `watch/SKILL.md` is refused). Symlinked and in-place installs only; plugin installs re-read on a new `/watch`. The watcher fingerprints the rule files and emits `SKILLS CHANGED` when they change, live or since the last arm (`events.md` item 8).
- Needs homebrew `fswatch`. Without it the script exits 2 with `watch-boards.sh: needs fswatch (brew install fswatch)`.
- Two boards with the same folder name → refused. Give each its own Monitor and state file.
- **Don't "improve" the watcher by filtering fswatch paths.** Why: the script's header. That header is load-bearing history.

## Tell the user

- Which boards are watched.
- What the arming pass reported: held cards (minutes left), lapsed leases (minutes since `until`) and other report-only lines.
- The watch runs until TaskStop or session end. It dies with the session and must be re-armed after a resume (`/watch` again).
- "Stop" tears it down (TaskStop). Watching fewer boards = stop and re-arm with the rest. The session's leases outlive the watch (they renew while the session lives): release a card dropped at stop (`lanework/references/lease.md`).
- The Monitor **survives `/clear`**: events keep arriving without this context. After a clear, re-read each board's authority chain before acting on one, or tear the watch down if the user has moved on.
- After a **compaction**, re-read each board's authority chain before acting, and re-derive work in flight (running builds, held leases, pending asks) from the board and git, never from the summary. A card path comes from `ls`, never from memory.
