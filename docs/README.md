# Lanework skills documentation

A Lanework board is a folder of plain directories and Markdown files that the Lanework macOS app renders live. There is no API and nothing to sync, so an agent works a board by reading and editing its files, the same way you do through the app. These skills teach an agent how to do that. They ship together as the `lanework` Claude Code plugin.

## Start here

- [Install](install.md): the plugin, or the skill folders by hand.

## Skills

| Skill | What it is for | Starts |
|---|---|---|
| [`lanework`](skills/lanework.md) | The base the others build on: what a board is, reading one, the write rules every board shares, and founding a new board. | When you ask about boards or for a new one. |
| [`work`](skills/work.md) | Working a board: filing and moving cards, comments, sweeps and triage, and building approved cards. | When you mention a board or ask for board work. |
| [`watch`](skills/watch.md) | A standing watch on one or more boards, responding to changes as they arrive. | Only with `/lanework:watch`. |
| [`discovery`](skills/discovery.md) | A guided examination of a project's problem and domain, run in rounds on a discovery board. | Only with `/lanework:discovery`. |
| [`plan`](skills/plan.md) | Planning an idea too big for one session, one decision per ticket card. | Only with `/lanework:plan`. |
| [`merge`](skills/merge.md) | Resolving git conflicts on a board without a person. | When a merge leaves board conflicts, or when you ask. |
| [`heal`](skills/heal.md) | Bringing existing boards up to the current skills and guide. | Only with `/lanework:heal`. |
| [`migrate`](skills/migrate.md) | Converting a board's old-style questions to the form the app draws as buttons. | When you ask to migrate a board or its questions. |
| [`import`](skills/import.md) | Turning a Trello export or an Obsidian Kanban board into a folder the app imports. | When you ask to bring a board in from one of them. |

## Reference

- [Scripts](scripts/README.md): every script the skills ship, with its arguments, what it reads and writes, and its exit codes.
- [Changelog](../CHANGELOG.md): what each release changed.
