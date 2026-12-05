# `plan`

Planning for an idea too big for one session. The plan names a destination, charts the open decisions as ticket cards, and resolves one ticket per session until nothing is left to decide. It produces decisions, not deliverables.

## When to use it

Use it when an idea needs several decisions made in order, across more than one sitting. It starts only when you type the command, and it never starts on its own:

```
/lanework:plan <idea>
/lanework:plan <board> [T<n>]
```

The first charts a plan for the idea, or resumes the idea's existing plan board. The second works the next ticket on a plan board, or the one you name. Installed by hand, you type `/lanework-plan` instead, because a bare `plan` would replace Claude Code's built-in `/plan` (see [Install](../install.md)).

## What it does

The work happens on a plan board named `<Topic> Plan.lanework`, kept in the project's `Boards/` folder (a `Lanework/` folder is still accepted). Its lanes are:

| Lane | What is in it |
|---|---|
| Map | One card: the destination, standing notes, decisions so far, what is not yet specified, and what is out of scope. |
| Frontier | Tickets ready to take, top first: specified, dependencies resolved, unclaimed. |
| Blocked | Specified tickets still waiting on another ticket. They move to Frontier when the last dependency resolves. |
| Working | Tickets a session has claimed, one per session. A ticket that needs you waits here. |
| Resolved | Tickets with their resolution, in the order resolved: the route walked. |
| Decisions | One card per ADR or PDR (decision record) a resolution produced. The records are cards on the board, not files under `docs/`. |
| Out of scope | Tickets ruled past the destination, each with one line why. Collapsed by default. |

A ticket (`T1`, `T2`, and so on) is one question whose resolution is a decision, sized to fit one session. There are four types:

| Type | Who resolves it | Resolved by |
|---|---|---|
| Grilling | You (the default) | Your answer on the ticket card (a button or a comment) or in chat; the resolution is your words. |
| Research | The agent alone | A subagent looks up a fact outside the repo and attaches its findings. |
| Prototype | You | A cheap rough artifact is attached and you react to it. |
| Task | The agent, or you via a checklist | Manual work that blocks a decision, such as signing up or provisioning. |

A research lookup cites its sources with the date each was read, and the agent is instructed to send nothing that identifies you or your project (an instruction, not a technical control).

### Charting: `/lanework:plan <idea>`

One session, and it resolves no ticket that needs you. Research tickets are the exception: subagents resolve them in step 5.

1. The agent asks you questions in chat, each with a recommendation and its options, until the destination is named: the spec, decision or change the plan heads for. This is settled first because it fixes scope.
2. It works through the open decisions across the areas of the problem and picks out the first steps that can be taken now. If the way is already clear and fits one session, it stops and asks how you want to proceed. No board is made.
3. Otherwise it founds the board and writes the Map card, with your words naming the destination as its first comment.
4. It files every ticket it can state precisely, dependencies first. Decisions not yet sharp enough to ticket stay on the Map as "not yet specified".
5. It claims each Research ticket and sends it to subagents in parallel.
6. It stops and tells you the destination, the frontier and the fog, with each ticket linked.

### Working a ticket: `/lanework:plan <board> [T<n>]`

1. The agent reads the board and the Map card, not every ticket.
2. It claims the ticket you named, or the top of Frontier. If another session already holds it, it takes the next one. If you name a ticket already in Working that is waiting for you, it resumes it, and a comment of yours newer than the wait is taken as the answer.
3. It resolves the ticket by its type. A ticket that needs you gets a question on its card, drawn by the app as buttons, and is left waiting in Working. The agent releases its hold before stopping.
4. If the resolution is hard to reverse, would surprise a future reader and chose between real alternatives, it files an ADR or PDR as a card in Decisions first and links it. Newly pinned terms go into `CONTEXT.md`.
5. It resolves the ticket, then rewrites the Map: a line under decisions so far, new tickets for fog that has become sharp, and out-of-scope rulings. Tickets another decision made pointless are resolved as moot.
6. It stops, and tells you the resolution, what unblocked, and the next ticket.

### Finishing

When Frontier, Blocked and Working are empty and no fog is left, the agent writes a closing note on the Map card with the counts and a paragraph on the way found. Then it asks one question: is the way clear?

## What it changes

- The plan board: the Map card, ticket cards moving between lanes, resolutions, decision cards and comments.
- `CONTEXT.md`, when a term is pinned.

It builds nothing and files no work cards until you say so. When you do, work cards go on the project's pipeline board, linking back to the plan.

You never move cards: a comment or a chat reply is the whole gesture. A resolved ticket is never edited; a change of mind becomes a new ticket that links the old one.

## Good to know

- One ticket per session. Research tickets are the exception, since subagents run them in parallel.
- A grilling or prototype ticket is never resolved without your own words. The agent never answers its own asks.
- The waiting mark on a ticket is cleared by the app when you answer, not by the agent's scripts. Resolving a ticket releases its hold.
- A ticket that depends on one ruled out of scope is refused; the dependent must be ruled out too, or the dependency dropped.
- Claiming needs a session id and process id from Claude Code. A lease on a ticket is a hint only across machines.
- Out of scope means past the destination. It comes back only as a new plan with a redrawn destination.
- To answer on the board while a ticket waits, type `/lanework:watch <board>` yourself; the agent cannot start a watch for you.

## Reference

- Scripts: [`plan` scripts](../scripts/plan.md)

| File | What it covers |
|---|---|
| `skills/plan/SKILL.md` | The flow and the resume rule. |
| `skills/plan/references/board.md` | Finding or founding the board, lanes, cards and moves. |
| `skills/plan/references/map.md` | The Map card, fog versus tickets, out of scope. |
| `skills/plan/references/tickets.md` | Ticket types, dependencies, claiming, resolving. |
| `skills/plan/references/sessions.md` | Charting, working and finishing. |
| `skills/plan/templates/resolution.md` | How resolutions are written. |
