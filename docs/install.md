# Install

The skills are written for Claude Code, which is the one supported harness. `discovery`, `plan`, `watch` and `heal` rely on its `disable-model-invocation` setting, and `watch` on its Monitor tool.

## What you need

- Claude Code.
- macOS. The scripts target macOS bash and BSD tools.
- Python 3 and git. Several scripts call Python, and they use only its standard library.
- `fswatch` and `zsh`, only if you use `watch`. `zsh`, like the `perl` that a few scripts call, comes with macOS.

## As a plugin

This installs all nine skills and updates them with each release.

```
/plugin marketplace add https://github.com/laneworkapp/lanework-marketplace.git
/plugin install lanework@lanework
```

The plugin tracks the `stable` branch, which only moves when a release ships. To pick up a new release:

```
/plugin marketplace update lanework
```

## By hand

Use this to follow `main`, the work in progress, instead of releases. Clone the repo, then symlink or copy each folder under `skills/` into `~/.claude/skills/<name>`:

```bash
git clone https://github.com/laneworkapp/lanework-skills.git lanework-skills
ln -s "$(pwd)/lanework-skills/skills/lanework" ~/.claude/skills/lanework
ln -s "$(pwd)/lanework-skills/skills/work" ~/.claude/skills/work
ln -s "$(pwd)/lanework-skills/skills/watch" ~/.claude/skills/watch
ln -s "$(pwd)/lanework-skills/skills/discovery" ~/.claude/skills/discovery
ln -s "$(pwd)/lanework-skills/skills/plan" ~/.claude/skills/lanework-plan
ln -s "$(pwd)/lanework-skills/skills/merge" ~/.claude/skills/merge
ln -s "$(pwd)/lanework-skills/skills/heal" ~/.claude/skills/heal
ln -s "$(pwd)/lanework-skills/skills/migrate" ~/.claude/skills/migrate
ln -s "$(pwd)/lanework-skills/skills/import" ~/.claude/skills/import
```

Two things to keep in mind:

- `plan` goes in as `lanework-plan`. A bare `plan` would replace Claude Code's built-in `/plan` in a local terminal.
- Install all nine side by side. The skills cite and call each other by relative path, so one on its own does not work.

## The commands

Four skills never start on their own. You type the command first in your message. The name depends on how you installed:

| Skill | As a plugin | By hand |
|---|---|---|
| `discovery` | `/lanework:discovery <topic>` | `/discovery <topic>` |
| `plan` | `/lanework:plan <idea>` | `/lanework-plan <idea>` |
| `watch` | `/lanework:watch <board> [<board>...]` | `/watch <board> [<board>...]` |
| `heal` | `/lanework:heal <board> [<board>...]` | `/heal <board> [<board>...]` |

The other five, `lanework`, `work`, `merge`, `migrate` and `import`, come in when your request calls for them. See each [skill's page](README.md#skills) for what brings it in.

## Where boards live

By default a project keeps its boards in `<repo root>/Boards/<Board>.lanework`, and boards that belong to the machine go in `~/Boards/`. A `Lanework/` folder is accepted too. These are defaults: a board's own files always win over what the skills assume.
