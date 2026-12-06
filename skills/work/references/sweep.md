# Sweeps: inventory → triage → farm

Bounded, user-requested pass over one or more boards. Ends in a **triage report**, plus **farmed work** when the request includes working the board. Runs once, reports, stops. Cadences (/loop, schedules) are the user's to set up, never self-granted.

## 1. Scope

- "Sweep the boards" = the pipeline boards. "Sweep Acme Pipeline" = that one.
- No board named → the current project's boards + `~/` boards (`lanework/references/finding.md`: folders, order, legacy offer). Skip archive and schema boards unless asked.
- A board's instruction sheet may narrow or widen this. Guidance, not a gate.

## 2. Inventory

Per board, after the authority chain:

- **Skip** `.trash/`, Done, and any lane whose body marks itself out of scope, unless the owner asks (archive sweep, "what shipped?").
- List lanes in order with card counts (`lanework/scripts/read-board.sh`).
- Read every card's frontmatter; skim bodies; full threads only for cards that look actionable.
- The lane says who acts next (`lanework/references/board-kinds.md` tables): that's the primary classifier.

| workload | shows up | who acts |
|---|---|---|
| **Unanswered question** | any lane: `waiting` in the frontmatter, or a thread ending in a question. `waiting.for` (or a list holding it) / the mention names the human (`anyone`, `human`, `operator`, an absent `for` or their handle all do) → on them; addressed to an agent → on you | answer, or surface |
| **Approved, unstarted** | Approved, no live lease | farm: build, in pick order (`lanework/references/reading.md` § Pick order) |
| **Approved, unruled** | Approved or Active, with an open call and no ruling | don't build; post or re-post the ask (`writing.md` § When to ask), report it |
| **Owner action, no ask** | any lane: a record leaves an owner action (not the gate's own step) as the next step and the card has no `waiting` | you: post the ask (`writing.md` § When to ask), report it |
| **Ask, no mark** | any lane: an ask (agent comment with the `ask` key; with no key, `@` on line 1 below the gate in `writing.md` § The ask) with no later human comment (an Add Context click is none: `writing.md` § Context), none in reply to it, and the card has no `waiting`; `scripts/lint-waiting-clears.sh <board>` lists it (`NO-QUOTE`), the arming pass prints `unmarked` (not in `none` lanes) | you: read the card; still open → set `waiting` on it (the guide's § Mentions) and report it; settled off the board → report it, no mark, post nothing |
| **Malformed question** | any lane: `scripts/lint-ask.sh --board <board>` prints `malformed`: an `ask` key breaking the spec (no buttons in the app) | you: report it with its reason code; your own → post a corrected ask with `post-ask.sh`, never edit the posted one |
| **Look-alike** | any lane: `lint-ask.sh --board` prints `look-alike`: no `ask` key, a body that reads like a question (a leading handle, or option lines) | report it (below the gate a key-less comment opening with a handle is an old-form ask, never reported); a board not yet migrated → offer `migrate/` |
| **Active, stalled** | Active, its lease lapsed or none, no thread movement | resume, or report why stuck |
| **Shaping to advance** | Shaping, below the board's proposal bar | farm: shape (`shaper.md`), in pick order (`lanework/references/reading.md` § Pick order) (label rule below); an open call → ask |
| **At a human gate** | `gate` lanes (pipeline: Proposed, review) | report; move only as the `gate` key allows (`lanework/references/board-kinds.md`) |
| **Holding** | Ideas (triage), Issues, Tasks | report; research or answer only (`lanework/references/board-kinds.md`) |
| **Marked file** | any lane: an `index.md` starting with a UTF-8 byte-order mark (the validator fails it); `scripts/lint-stamps.sh <board>` lists it. Scripts read through it; only the heal writes it | heal, as `lanework/references/writes.md` § Healing runs it; a file the heal leaves: report it, file named; the owner saves it without the mark |
| **Hygiene** | Done / Rejected overdue for archive | only on the owner's explicit ask |

**Shaping in a grouped lane** (Shaping lane `group: {by: label, kind: K}`, K not `priority`; guide § Frontmatter, lanes). Shaping only: filing and moves into other lanes are unchanged. The lane sections on K and a drop assigns it; a file write assigns nothing, so write it with `scripts/label-card.sh`:

- Card has an entry of K (kind matched case-insensitively on `kind.type`) → leave it. Never overwrite the owner's value.
- Else pick one value that fits: closed kind → one listed in `config.labels`; open kind → a value already on a board card, never a new spelling.
- Write it: `scripts/label-card.sh <board> <card> "<value>:K" --model m` (stamped from `config.labels`, compact form, `modified` restamped).
- Unsure → leave it off, say so in the record. The trailing "No K" section beats a wrong one.
- Nothing to do: `by: modified`/`created`, no `group`, `by: label` without `kind`.
- Never assign (owner's call): `by: priority` or `kind: priority` → no priority; `by: due` → no date.

## 3. Triage report

Always before, or alongside, farming. Per board: what waits on the human (gates, mentions, questions with stated defaults), each a link to its card's ask, never a question restated for the chat, what's being farmed and at which tier, what's deliberately left alone, and the held cards (`lanework/scripts/lease.sh list <board>`), a lapsed lease flagged. "Anything on the boards?" → the report IS the deliverable. Stop there.

## 4. Farm

- Execution leaves the main session. Synthesis, review of agent output, and every judgment-call board write stay.
- The farming session stakes each card before farming it (`lanework/scripts/lease.sh`, rules in `lanework/references/writes.md` § Lease), and releases it in the card's closing write. The subagent never stakes.
- Session below the top tier → counsel before each hand-off (`counsel.md`).
- Tier: `tiers.md`. Prompt: `templates/farmed-prompt.md`; shaping adds `shaper.md`.
- Workflow-scale orchestration needs the user's explicit opt-in. A handful of Agent-tool subagents doesn't. Enough parallel work for a workflow → say so and ask.
- Substantial coding (≥2 independent Approved cards, or review independence matters) → a build team, `team.md`. Below that, work the card directly.

## 5. Close

- **An unfiled finding is lost.** Anything uncovered but not worked gets a card before the sweep ends, after a duplicate search on the **mechanism**, not your title phrasing. Grep Done too.
- Every touched card: thread updated, stamps correct.
- Board commits per the board's git rules (`lanework/references/writes.md`).
- Final report: what moved, what shipped, what waits on the user, cost (agents, tiers).
