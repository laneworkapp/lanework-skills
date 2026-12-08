# `heal`

Brings existing boards up to date with the current skills. It repairs board damage, then makes each lane description and the pipeline board's instruction sheet say who acts and what starts the work, keeping your own wording.

## When to use it

Only when you type it. It never starts on its own.

```
/lanework:heal <board> [<board>...]
```

Name boards the same way you do for `/lanework:watch`: by name or by path. Run it after a new release of the skills, when lane descriptions may lag the current templates. A lane that names no actor or trigger can stall a watch.

## What it does

1. Dry run on every board you named. It runs the data repairs first, then the descriptor check, and shows one list per board: every change it would make, including where in the lane a sentence will be added, and every skip with its reason.
2. You say go, in the chat. This is the only confirmation; no card is opened and nothing is marked as waiting.
3. It applies exactly what it showed, and nothing more. If a board changed since the dry run, the apply is refused and the agent shows you a fresh dry run. You can decline individual lane changes at this step.
4. It validates each board, makes one commit per board repo that stages only the healed paths, and pushes if the repo has a remote.
5. It reports per board: what changed, what was skipped and why, and what is left for you.

Running it again finds nothing more to do.

### The descriptor check

The check picks the board's lane set (pipeline, design loop, datapoint or discovery) by comparing lane titles with the templates. At least 75 percent of a set's titles must match and one set must be clearly best. If none matches, the board gets the data repairs only.

For each lane in the set, the change depends on what the lane's body holds:

| The lane body | Change |
|---|---|
| Empty | Filled with the current template body |
| A past template body, word for word | Replaced with the current body |
| The current body, or already carrying the actor sentence word for word | No change |
| Anything you customized | The actor and trigger sentence is inserted after your first sentence; your prose stays |

If your first paragraph opens with markup such as a heading, list, quote, fence or table, the sentence goes in above it as its own paragraph, and your markup is not edited. A paraphrase of the sentence does not count as having it, so the dry run will show an insert; you can decline it. A lane body from an earlier release is replaced by the current one, so the Approved lane picks up the priority pick order unless you edited it, in which case your prose stays. Lanes outside the set, such as `Rejected` or `Deferred`, are never touched. A lane whose title line ends in a comment is checked like any other.

On a pipeline board it also tidies the instruction sheet. It drops a sentence from an earlier release that is now out of date, swaps the older Flow bullet for the current one (keeping a customized Flow's prose), and adds the `Agent lanes` bullet if it is missing, naming only the agent lanes your board has. If the sheet has no `##` heading, it leaves the sheet to you.

## What it changes

Lane `index.md` files, the pipeline board's instruction sheet, and whatever data repairs the dry run listed. Each edited file's `modified` stamp is replaced with the agent's. A file that changed on disk after it was read is skipped, not overwritten. Data repairs do not restamp. It commits once per board repo and pushes when there is a remote.

It never rewrites the board's guide, schemas or tools (`CLAUDE.md`, `AGENTS.md`, `.agentguide/`, `.schema/`, `.bin/`), which belong to the app. It never moves a card, and never edits a card body beyond the data repairs. It never replaces a customized lane body.

## Good to know

- Difference from the repair in [`lanework`](lanework.md): that one fixes data damage, and runs when the validator complains or a board was edited without the app. `/lanework:heal` does the same repairs and then also the lane and sheet descriptors, and only you start it.
- A board that matches no lane set gets data repairs only.
- The data repairs use whichever healer is newer. The skill's own repair is a port of the app's healer at a stated version. If the board carries its own healer copy at that version or later, that copy runs instead; an older or unreadable one is ignored and the skill's repair runs, with a line saying so.
- If a lane body already got an inserted sentence and the template later changes, the lane can end up with a second actor sentence. The skill notes this as a known limit.
- Repairs that re-apply label definitions to existing cards are applied only on your ask.

## Reference

- Scripts: [`heal` scripts](../scripts/heal.md)

| File | What it covers |
|---|---|
| `skills/heal/references/descriptors.md` | Lane-set matching, the per-lane rules, the sheet changes, stamping |
| `skills/lanework/references/board-kinds.md` | The tables of who acts in each lane |
