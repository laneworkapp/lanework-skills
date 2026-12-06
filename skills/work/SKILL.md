---
name: work
description: "The work skill: working Lanework boards. Filing and moving cards, writing card bodies and comments (records vs asks to the human), answering board questions, sweeping a pipeline board for workloads, triaging them, and farming the work out to model-tiered subagents, with a lead/fixer/reviewer build cycle for coding cards. Use whenever the user mentions Lanework or a pipeline board (e.g. 'Acme Pipeline'), or says 'sweep the pipeline board', 'check the lab board', 'file a card on X', 'any open questions on the boards?', 'triage Ideas', 'work the approved cards'. Board fundamentals come from the lanework skill. Not for generic kanban advice unrelated to Lanework."
---

# Work

Working a board: cards are specs, threads are journals; on a pipeline **a card's lane says who acts next**.

**Base**: `lanework`. Before touching any board: `lanework/references/authority.md`. Pipeline lanes, gates, what agents act on unasked: `lanework/references/board-kinds.md`.

## Flow

On a pipeline:

- **Shape** Shaping cards into proposals that meet the board's bar (`references/shaper.md`).
- **Move** each on as the board and lane bodies say. An agent's move is never left to the owner.
- **Build** Approved → Active → Done, evidence in the closing record. **Before starting a card: an open call in its body with no ruling comment (a recommended option is none) → ask it on the card, build nothing that depends on it** (`references/writing.md` § When to ask). Start: `references/lead.md` § Dispatch. Close: `templates/result-record.md`.
- **Answer** questions on any card.
- **Report** what sits at a human gate: surface it, never push through it.

Any call only the owner can make, at filing, shaping or building, or while chatting with the owner → an ask on the card, never a question in chat (`references/writing.md` § When to ask).

## Topics

| task | file |
|---|---|
| writing a card body, a record, or an ask | `references/writing.md` |
| sweeping and triaging a board, farming work | `references/sweep.md` |
| picking a model tier | `references/tiers.md` |
| key calls on a card when the session runs on a cheaper model | `references/counsel.md` |
| who's on a build team, how they talk, review stance | `references/team.md` |
| shaping one card into a proposal (shaper) | `references/shaper.md` |
| a fact a card waits on (researcher) | `references/researcher.md` |
| starting and closing a build; a multi-card build campaign (lead) | `references/lead.md` |
| fixing one card in a worktree (fixer) | `references/fixer.md` |
| reviewing a card's branch (reviewer) | `references/reviewer.md` |
| trusting a number, a zero, or a green | `references/evidence.md` |
| other sessions on the same board | `references/companions.md` |
| a command about to do something subtle | `references/traps.md` |
| ask, farmed prompt, counsel prompt and record, phase reports, verdict, result record, research record | `templates/` |

Fill templates with the structure they give, not free-form prose.

| script | does |
|---|---|
| `scripts/lint-ask.sh [--writing] <file> [<board>]` | checks a comment's `ask` key and a question's prose before it lands; `--writing` refuses an old-form body under a key |
| `scripts/lint-ask.sh --board <board>` | reports malformed keys and look-alikes already on the board |
| `scripts/lint-stamps.sh <board>` | checks no stamp is in the future |
| `scripts/lint-leases.sh <board>... [--since <ts>] [--first <n>]` | finds lease collisions and cards worked without a lease (read-only) |
| `scripts/lint-waiting-clears.sh <board>` | lists cards whose latest ask an agent cleared or never marked |

Lint findings: one per line; a tab, newline, carriage return, `\001` byte or backslash in a name prints as `\t`, `\n`, `\r`, `\001` or `\\`.

Board writes, usage in each header: `scripts/file-card.sh` files a card (`--label Text[:kind]` adds labels), `label-card.sh` labels an existing one, `move-card.sh` moves one, `start-card.sh` starts a work order (lease, working lane, START: one call), `post-comment.sh` posts a record, `post-ask.sh` an ask (its `ask` key and `waiting`), `commit-board.sh` commits named board paths.
