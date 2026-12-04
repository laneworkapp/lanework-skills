---
name: migrate
description: "Converts a Lanework board's old-style questions (options as `- Label: text` lines in the comment body, a leading handle, an `Options:` line) to the `ask` frontmatter key, one board at a time: a dry run first, the board validator after. Use on 'migrate the board', 'convert old questions', 'my questions lost their buttons', or after the app build that reads the `ask` key is installed. Never commits."
---

# Migrate

Old questions live in the comment body; a new question is the `ask` key in the comment's frontmatter. `scripts/migrate-asks.py` converts one board. Only comment files change, no stamp is touched, a second run changes nothing.

**Base**: `lanework`. Read `lanework/references/authority.md` first: the board's guide wins over these rules.

## Before applying: say this

A migrated question shows **no answer buttons in an app build that still reads the body**. Apply only once the user says the app build that reads the `ask` key is installed. A dry run is always safe.

## Flow

1. **Find boards**: `lanework/references/finding.md`, or the one the user names. Run `scripts/migrate-asks.py <board> --dry-run` on each; a board with a `convert` line needs migrating. None → report that, stop. A dry run's stderr note that applying would refuse: guide below the key's gate or with no readable number → open the board once in the current Lanework app first; say so, stop. A note naming `lib.sh` → broken install: fix it, stop.
2. **Show** each board's dry run: the `convert` and `skip` lines, the count. Say the warning above. Wait for the go.
3. **Apply**: `scripts/migrate-asks.py <board>`. A board with several clones is migrated once, in one clone, and committed there; the others pull it.
4. **Refused**: uncommitted changes to a comment it would rewrite → tell the user to commit or stash them; `--force` only on their word. The board's guide below the key's gate (the line names both numbers), or with no readable number → no flag overrides it; the user opens the board once in the current app, then re-run. A refusal naming `lib.sh` → the skills are not installed side by side: fix the install, not the app.
5. **Write blocked** by the harness → stop. Give the user the exact command line, `python3 <this skill's folder>/scripts/migrate-asks.py "<board>"`, to run themselves.
6. **Validate** each migrated board: `lanework/references/writes.md` (validate), and `lanework/references/founding.md` § Validate when it has no `.schema/`. Failures → report them, change nothing more.
7. **Report**: per board, converted and skipped counts; every `skip` line with its path (a hand fix). **Never commit**: the commit is the user's. Name the changed paths for `git add`.

## By hand, every board under a folder

```bash
find "<folder>" -type d -name '*.lanework' -prune -exec python3 "<this skill's folder>/scripts/migrate-asks.py" {} --dry-run \;
```

Drop `--dry-run` to apply. Each board prints its own lines and count.

## Topics

| topic | file |
|---|---|
| what is converted and what is left alone, the new form, byte rules, refusals, output | `references/rules.md` |

## Scripts

| script | does |
|---|---|
| `scripts/migrate-asks.py <board> [--dry-run] [--force]` | converts one board; exit 0 done, 1 refused or error, 2 usage |
