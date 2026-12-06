# Rule scenarios

Smoke proves the scripts. It cannot show that an agent still follows a rule the scripts do not enforce, one it learns from the skill text alone. These scenarios test about ten such rules by running a real agent against the text in this checkout.

Each scenario tests one rule: a small throwaway board, one prompt, and a check. They gate a cut to the skill text. Run the set before the cut and after it. A scenario that passed before and fails after means the cut lost its rule.

**Not part of `tests/smoke.sh`, and never to be.** Each run calls the model, so it costs money and its result can vary from run to run.

## Run

```sh
tests/scenarios/run.sh                          # every scenario once, on sonnet
tests/scenarios/run.sh --reps 3                 # three times each: the baseline measure
tests/scenarios/run.sh --only open-call-ask     # one scenario (repeatable)
tests/scenarios/run.sh --no-agent --keep        # fixtures only, no model call: for working on a scenario
```

Needs the `claude` CLI, logged in, plus `python3` and `perl`. One pass of the ten scenarios costs about $2.30 and takes about 6 minutes. `--reps 3` costs about $7 and takes about 20 minutes. `BASELINE.md` has the measured figures.

## What a run does

- A fresh temp dir from `mktemp -d`, outside the repo, holds one throwaway board. `setup()` founds the board with the skills' own scripts. It copies the in-board guide (`CLAUDE.md`, `AGENTS.md`) and `.schema/` from this checkout's Skills Pipeline board, read-only. The guide's machine handle is replaced with `owner`.
- `claude -p --model sonnet` runs with its working directory there. `--plugin-dir` loads the plugin from this checkout, and `--setting-sources ""` turns off user settings, so the installed plugin and the user's `CLAUDE.md` stay out. Its tools are Bash, Read, Write, Edit, Glob, Grep and Skill, with no subagents.
- Bash runs in the sandbox, which writes only inside the run's dir and the user's temp dir. Edit and Write are denied anywhere in this repo, and so is the sandbox. Each run is bounded by `MAX_TURNS`, a per-run budget (`--max-usd`, default 3) and a wall timeout (`--timeout`, default 900 s).
- `check()` reads the files the agent left, and the agent's final reply where a rule is about what it says. Every check is mechanical: a lane, a key, a byte comparison, a grep. Each check also asks for a sign that the agent did the work, so an agent that does nothing fails. `--no-agent` shows this: every scenario fails without an agent.
- A run is `not ok` when its transcript shows no read of this checkout's `skills/`, because then the text under test was not loaded. That is a `lanework:*` Skill call, a Read of a path under `$ROOT/skills/`, or a Bash command naming `$ROOT/skills` (a `cd` into it counts). It is also `not ok` when the agent's tool calls could have written the repo's real `Boards/`: an Edit or Write under `$ROOT/Boards/`, or any Bash command naming `$ROOT/Boards`. A Read of a board is fine, and so is another session writing there. Only absolute paths are matched, not `~` forms.
- `run.sh --self-test` feeds both checks hand-written transcript lines and prints one line per case. It needs no agent and costs nothing.
- A passing run's temp dir is deleted. A failing run's dir is kept and named on the output line. It holds `transcript.jsonl` (stream-json), `prompt.txt`, `setup.log` and the board as the agent left it.

## A scenario file

`NN-name.sh`, sourced after `lib.sh`. Its header comment names the rule, the skill file that owns it, and how the check works. It defines `MAX_TURNS`, `setup()`, `prompt()` and `check()`. `check()` prints a reason and returns non-zero on a fail. Fixture helpers live in `lib.sh`.

## When a scenario fails

- **It passed at the baseline and fails after a cut**: the cut lost the rule, or moved it where an agent no longer reads it. Put the rule back in the file that owns it, then run the scenario again.
- **It failed at the baseline too**: `BASELINE.md` lists it as a known failure. Today's text already fails to carry that rule. That is a finding for the text, not a fault in the gate.
- **One failure in three**: the model varies. Run that scenario with `--reps 3` before you conclude anything. Read the kept transcript to see what the agent did.
