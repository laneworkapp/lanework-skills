# Lanework agent skills

A [Lanework](https://laneworkapp.com) board is just a folder of plain directories and Markdown files that the Lanework macOS app renders live — there is no API and nothing to sync, so an agent works a board by reading and editing its files directly, exactly the same as its human owner does through the app.

The [documentation](docs/README.md) has a page for each skill, an [install guide](docs/install.md), and a [reference for every script](docs/scripts/README.md): what it reads, writes and returns.

## Skills

| skill | what it's for |
|---|---|
| `lanework` | the base the others build on: what a board is, reading one, picking the next card by priority, the write rules every board shares, the card lease that marks a card one session is working, healing a damaged board, the default lane sets, and founding a new board with a catalog of common label kinds (priority, component, type, size, platform, round, release, epic) to pick from |
| `work` | working a board: writing cards and comments, questions to the owner posted with their answers as an `ask` key the app draws as buttons, and checked so a malformed one never lands, sweeps and triage, starting a card and its lease in one step, farming work to model-tiered subagents, a researcher that posts a sourced answer to a fact a card waits on, a lead/fixer/reviewer build cycle, and a counsel so the session itself can run on a cheaper model: an advisor on your strongest model whose decisions on each card's key calls are posted on the card and bind the work |
| `watch` | a standing watch on one or more boards, responding to changes as they arrive. At start-up it catches up on what happened while no watch ran: comments left unanswered, cards waiting in agent lanes, cards another session holds and leases that have lapsed. It stakes a card before it works one. After its conversation is compacted it re-reads the boards instead of trusting its summary |
| `discovery` | a guided examination of a project's problem and domain space, run in rounds on a discovery board: questions as cards, rulings in the owner's words, plus the glossary and the ADRs and PDRs the rulings produce, filed as cards in a Decisions lane beside the questions |
| `plan` | planning an idea too big for one session on a plan board: name the destination, chart the open decisions as ticket cards, then resolve one ticket per session until nothing is left to decide. It produces decisions, not deliverables, and files work cards only when you say so |
| `merge` | resolves git merge, pull and rebase conflicts on a board with no human: a merge driver plus a placement pass, keeping both sides' content and the later stamp's state |
| `migrate` | converts a board's old-style questions (options as lines in the comment body) to the `ask` key in the comment's frontmatter, one board at a time: a dry run first, the board validator after, and never a commit |
| `heal` | brings existing boards up to the current skills and guide: repairs board damage, then makes each lane body and the pipeline board sheet name who acts and what starts it, keeping the owner's own wording |
| `import` | turns a Trello board JSON export or an Obsidian Kanban plugin board into a Lanework CSV folder the app imports with File > Import Board... Python scripts, standard library only; attachments and linked notes are opt-in and never leave their source folder or send credentials |

`discovery`, `plan`, `watch` and `heal` never start on their own. Type the command first in your message. Installed as the plugin they carry the `lanework:` prefix, as `plan` does below; installed by hand, the others are typed bare and `plan` as `/lanework-plan` (§ Install):

- `/discovery <topic>` starts or resumes a discovery session.
- `/lanework:plan <idea>` charts a plan for the idea, or resumes the idea's existing plan board.
- `/lanework:plan <board> [T<n>]` works the next ticket on a plan board, or the one you name.
- `/watch <board> [<board>...]` watches one or more boards, by name or path, until you say stop. With no board named, it watches the project's only board, or asks which.
- `/heal <board> [<board>...]` shows what it would change on each board, then applies it when you say go, with one commit per board repo.

Every script that writes to a board also leaves a small signature file in it, so the Lanework app can tell which plugin version is working the board. It goes only on boards the app has opened, whose `.gitignore` keeps it out of git.

### Sizes

`SKILL.md` is what loads when a skill starts. The rest of its files are read only when a task needs them.

| skill | files | `SKILL.md` words | words an agent reads |
|---|---|---|---|
| `lanework` | 12 | 403 | 5,571 |
| `work` | 23 | 648 | 12,241 |
| `watch` | 4 | 182 | 2,659 |
| `discovery` | 14 | 526 | 3,079 |
| `plan` | 9 | 467 | 2,924 |
| `merge` | 2 | 379 | 2,736 |
| `migrate` | 2 | 526 | 1,895 |
| `heal` | 2 | 309 | 903 |
| `import` | 2 | 406 | 880 |

Counted with `wc -w` over the Markdown an agent reads: `SKILL.md`, references, and the templates it fills in. `tests/check-sizes.sh` checks every row against the files on each smoke run. Scripts, and the templates only a script reads (the lane sets and board bodies passed to `found-board.sh`), are left out: they never enter context.

#### `lanework`

| file | words |
|---|---|
| `SKILL.md` | 403 |
| `references/authority.md` | 129 |
| `references/board-kinds.md` | 1,286 |
| `references/finding.md` | 452 |
| `references/format.md` | 128 |
| `references/founding.md` | 471 |
| `references/healing.md` | 285 |
| `references/lease.md` | 791 |
| `references/reading.md` | 269 |
| `references/writes.md` | 1,027 |
| `templates/index.md` | 76 |
| `templates/label-kinds.md` | 254 |
| **total** | **5,571** |

#### `work`

| file | words |
|---|---|
| `SKILL.md` | 648 |
| `references/companions.md` | 229 |
| `references/counsel.md` | 892 |
| `references/evidence.md` | 419 |
| `references/fixer.md` | 430 |
| `references/lead.md` | 1,207 |
| `references/researcher.md` | 583 |
| `references/reviewer.md` | 418 |
| `references/shaper.md` | 413 |
| `references/sweep.md` | 1,450 |
| `references/team.md` | 662 |
| `references/tiers.md` | 151 |
| `references/traps.md` | 445 |
| `references/writing.md` | 2,122 |
| `templates/ask.md` | 284 |
| `templates/counsel-prompt.md` | 255 |
| `templates/counsel-record.md` | 199 |
| `templates/farmed-prompt.md` | 253 |
| `templates/fixer-phase1-report.md` | 236 |
| `templates/fixer-phase2-report.md` | 136 |
| `templates/research-record.md` | 86 |
| `templates/result-record.md` | 211 |
| `templates/review-verdict.md` | 512 |
| **total** | **12,241** |

#### `watch`

| file | words |
|---|---|
| `SKILL.md` | 182 |
| `references/arming.md` | 1,133 |
| `references/events.md` | 686 |
| `references/responding.md` | 658 |
| **total** | **2,659** |

#### `discovery`

| file | words |
|---|---|
| `SKILL.md` | 526 |
| `references/board.md` | 355 |
| `references/conduct.md` | 179 |
| `references/corners.md` | 171 |
| `references/records.md` | 575 |
| `references/rounds.md` | 394 |
| `templates/fact-card.md` | 49 |
| `templates/glossary.md` | 46 |
| `templates/lanes.md` | 379 |
| `templates/map-card.md` | 96 |
| `templates/question-card.md` | 66 |
| `templates/record.md` | 91 |
| `templates/ruling.md` | 86 |
| `templates/topic-card.md` | 66 |
| **total** | **3,079** |

#### `plan`

| file | words |
|---|---|
| `SKILL.md` | 467 |
| `references/board.md` | 346 |
| `references/map.md` | 316 |
| `references/sessions.md` | 427 |
| `references/tickets.md` | 645 |
| `templates/lanes.md` | 421 |
| `templates/map-card.md` | 101 |
| `templates/resolution.md` | 144 |
| `templates/ticket-card.md` | 57 |
| **total** | **2,924** |

#### `merge`

| file | words |
|---|---|
| `SKILL.md` | 379 |
| `references/rules.md` | 2,357 |
| **total** | **2,736** |

#### `migrate`

| file | words |
|---|---|
| `SKILL.md` | 526 |
| `references/rules.md` | 1,369 |
| **total** | **1,895** |

#### `heal`

| file | words |
|---|---|
| `SKILL.md` | 309 |
| `references/descriptors.md` | 594 |
| **total** | **903** |

#### `import`

| file | words |
|---|---|
| `SKILL.md` | 406 |
| `references/mapping.md` | 474 |
| **total** | **880** |

## Install

As a Claude Code plugin, which installs all nine skills and updates with each release:

```
/plugin marketplace add https://github.com/laneworkapp/lanework-marketplace.git
/plugin install lanework@lanework
```

The plugin tracks the `stable` branch, which only moves when a release ships. `/plugin marketplace update lanework` picks up a new one.

By hand, to follow `main` instead: clone this repo, then symlink or copy each folder under `skills/` into `~/.claude/skills/<name>`, for example:

```bash
git clone https://github.com/laneworkapp/lanework-skills.git lanework-skills
ln -s "$(pwd)/lanework-skills/skills/lanework" ~/.claude/skills/lanework
ln -s "$(pwd)/lanework-skills/skills/work" ~/.claude/skills/work
ln -s "$(pwd)/lanework-skills/skills/watch" ~/.claude/skills/watch
ln -s "$(pwd)/lanework-skills/skills/discovery" ~/.claude/skills/discovery
ln -s "$(pwd)/lanework-skills/skills/plan" ~/.claude/skills/lanework-plan
ln -s "$(pwd)/lanework-skills/skills/merge" ~/.claude/skills/merge
ln -s "$(pwd)/lanework-skills/skills/migrate" ~/.claude/skills/migrate
ln -s "$(pwd)/lanework-skills/skills/heal" ~/.claude/skills/heal
ln -s "$(pwd)/lanework-skills/skills/import" ~/.claude/skills/import
```

`plan` goes in as `lanework-plan`, typed `/lanework-plan`: a bare `plan` would replace Claude Code's built-in `/plan` in a local terminal.

The skills cite and call each other by relative path, so install all nine side by side.

The skills are written for Claude Code, the one supported harness: `discovery`, `plan` and `watch` rely on its `disable-model-invocation` setting, and `watch` on its Monitor tool.

## Repository layout

The skills live under `skills/`, one folder each, and that folder is all that ships. `Boards/Skills Pipeline.lanework` is the Lanework board where work on the skills is tracked, from ideas and issues to shipped changes. `CLAUDE.md` has the conventions for working in the repo, `CHANGELOG.md` what each release changed, and `scripts/release.sh` cuts a release.

## Defaults, not rules

The board folder convention (`<repo root>/Boards/<Board>.lanework`, and `~/Boards/` for machine-level boards; `Lanework/` is accepted too, and the older `Pitlane/` is found and offered a rename to `Boards/`) and the pipeline lane set (Ideas → Shaping → Proposed → Approved → Active → Done, plus Issues and Tasks) are the defaults these skills ship with, not requirements.

A board's actual folder layout, and each lane's own `index.md` body, always win over the defaults described here — the skills are written to defer to what a board's own files say.

## Versioning

Releases are numbered `vX.Y.Z`, tagged, and listed on the repo's GitHub releases page with their notes from `CHANGELOG.md`. The version lives in `.claude-plugin/plugin.json` alone.

The guide and schema versions this skill set is written against are stamped in one place: the repo's `CLAUDE.md`, not in the skills. When this repo's Skills Pipeline board's guide or schema is newer than the stamp, smoke prints a note and the release script prints a warning; neither blocks, so a re-read of the skills is a reminder, not a gate.

Wherever a skill here disagrees with the in-board guide (`<board>.lanework/CLAUDE.md`, app-maintained and rewritten by Lanework on upgrades), the guide wins.

## Names

The skills are named for what they do. `lanework` is the base, `work` files, sweeps and builds on a board, `watch` stays up and reacts to one, `discovery` examines a problem space, `plan` finds the way from an idea to a destination one decision at a time, `merge` resolves git conflicts on a board, `migrate` converts old questions to the `ask` key, `heal` brings existing boards up to date, and `import` brings boards in from Trello and Obsidian. The `Boards/` folder is where a project keeps its boards. `Lanework/` is accepted too, and `Pitlane/` before it, which is still found, and the agent offers once to rename it.

## Credits

Several of these skills were inspired by [Matt Pocock's skills](https://github.com/mattpocock/skills). The ideas were reworked to run on a Lanework board.

## License

MIT — see `LICENSE`.
