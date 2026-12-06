# `discovery`

A guided examination of a project's problem and domain space. The agent asks, you rule, and this repeats until every corner of the space is settled or ruled out. The board is the record; the chat is the conversation.

## When to use it

Use it when you want to think a topic through before anything is built: what hurts, for whom, what is in scope, how it should behave, what could sink it. It starts only when you type the command, and it never starts on its own:

```
/lanework:discovery <topic>
```

Installed by hand, you type it the same way. Installed as the plugin, the command carries the `lanework:` prefix (see [Install](../install.md)). Running it on a topic that already has a discovery board resumes that board instead of starting a second one.

If you only need a small clarification and say so, the agent can run a lighter mode: a plain interview in an existing card's thread, with no board.

## What it does

The work happens on a discovery board named `<Topic> Discovery.lanework`, kept in the project's `Boards/` folder (a `Lanework/` folder is still accepted). Its lanes are:

| Lane | What is in it |
|---|---|
| Brief | Two standing cards: the Topic card (what is being examined, what a shared understanding must cover, what is out of scope) and the Map card (every decision, grouped by corner of the space). |
| Facts | One card per established fact, with its source. |
| Asked | One card per open question, with the options and a recommendation. Each carries one question to you, drawn by the app as answer buttons. |
| Settled | Answered questions, each ending in a dated ruling in your words. |
| Decisions | One card per ADR or PDR (decision record) that your rulings produced. The records are cards on the board, not files under `docs/`. |
| Parked | Questions you deferred or declined, with your reason. Collapsed by default. |

A session runs like this:

1. **Board.** The agent finds the topic's board or founds one. A new board is opened once in the Lanework app before any cards are filed.
2. **Frame.** The agent reads the code, docs, existing decisions and any `CONTEXT.md`, then writes the Topic card and a first Map covering every visible decision. Facts are the agent's job, not yours: it looks them up and files them as Fact cards. A lookup cites its sources with the date each was read, and the agent is instructed to send nothing that identifies you or your project (an instruction, not a technical control).
3. **Ask.** The agent asks everything that can be asked now, all at once, as a round. Each question is a card in Asked with a recommendation, so you can accept it in one word. The question to you is posted as a comment on the card that the app draws as buttons, one per option. The round is also posted in chat, each question linking its card.
4. **Answer.** You answer in chat, with a button, or in a comment on the card. The agent records your exact words as the ruling, files a decision record first if the ruling earns one, and moves the question to Settled (or Parked). If your answer conflicts with something already settled, the agent does not record it; the next round asks which one holds.
5. **Close the round.** When every question of the round is Settled or Parked, the agent rewrites the Map, checks that each ruling that earned a record has one, and adds newly pinned terms to the glossary. Then it works out the next round.
6. **Finish.** When nothing is left to ask and every corner is settled or out of scope, the agent writes a closing note on the Topic card and asks one question: is this a shared understanding?

Each corner of the space gets at least one branch on the Map, or an explicit line saying why it is out of scope. The corners are problem, people, domain, scope, behavior, constraints, architecture, integrations, data, risks and success; a project-specific corner can be added.

A ruling gets a decision record only when it is hard to reverse, would surprise a future reader, and chose between real alternatives. An ADR covers how it is built; a PDR covers what the product does and for whom. The agent files the record as a card in Decisions before the question is settled, so the ruling can link it. Otherwise the Settled card is the record.

## What it changes

- The discovery board: cards in all six lanes, comments on them, and the Map rewritten each round.
- `CONTEXT.md` at the repo root (or the topic's own `CONTEXT.md` where the repo has a `CONTEXT-MAP.md`), created when the first term is pinned. It holds the glossary only.
- If the project already keeps its own decision log or design notes, changes are written there too, in its conventions. Old `docs/adr/` or `docs/pdr/` files from earlier discovery sessions are left as they are, and a new record that replaces one links it.

It builds nothing and files no work cards until you say so. When you do, work cards go on the project's pipeline board, linking back to the discovery board.

You never move cards: a comment or a chat reply is the whole gesture. Only the agent moves a question out of Asked, and only after your ruling is in its body. A settled card is never edited; a change of mind becomes a new question that links the old one.

## Good to know

- Your ruling is your own words, never a paraphrase. "Yes" is recorded as "as recommended".
- Clicking the Recap option on an ask is not an answer. The agent re-posts the question rather than treating the click as a ruling.
- Clicking Add Context on a record is not an answer either. The agent replies with what the record left out, and the open question stays open.
- A question's waiting mark is cleared by the app when you answer. The scripts clear it themselves in one case only: when the agent settles a discovery question, and then only with your words on the card or in chat.
- Rulings are recorded as you give them, and decision records are written from rulings, never ahead of one.
- Settled, Decisions, Facts and Brief cards never leave their lanes. A wrong fact gets a dated correction comment.
- To answer on the board while the agent waits, type `/lanework:watch <board>` yourself; the agent cannot start a watch for you.
- Resuming reads the board, not the agent's memory. An owner comment on an Asked card that is newer than the card's `waiting` mark is an unrecorded answer, and the agent records it first.
- Boards from `grill-me` (named `<Topic> Grill.lanework`) have the same shape and are resumed as they are. Older boards without a Decisions lane get one added before the next record is filed.

## Reference

- Scripts: [`discovery` scripts](../scripts/discovery.md)

| File | What it covers |
|---|---|
| `skills/discovery/SKILL.md` | The flow and the resume rules. |
| `skills/discovery/references/corners.md` | The corners of the space the Map must cover. |
| `skills/discovery/references/board.md` | Finding or founding the board, lanes, cards and moves. |
| `skills/discovery/references/rounds.md` | Frontier, asking, taking answers, closing a round. |
| `skills/discovery/references/records.md` | The glossary, ADRs and PDRs, and when a ruling earns a record. |
| `skills/discovery/references/conduct.md` | Writing rules for questions, asks and rulings. |
| `skills/discovery/templates/lanes.md` | Each lane's policy as written into a new board. |
