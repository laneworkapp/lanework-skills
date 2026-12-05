# `migrate`

Converts a board's old-style questions to the `ask` key, one board at a time. An old question keeps its options as `- Label: text` lines in the comment body. A new one keeps them in the comment's frontmatter, which is what the app draws answer buttons from.

## When to use it

When you say things like "migrate the board", "convert old questions" or "my questions lost their buttons", or after you install the Lanework app build that reads the `ask` key. It is invoked by those requests, not by a slash command.

Apply it only once that app build is installed. A migrated question shows no answer buttons in an app build that still reads the body. The agent tells you this before it changes anything. A dry run is always safe.

## What it does

1. It finds the boards, or uses the one you name, and runs a dry run on each. A board with a `convert` line needs migrating. If none does, it says so and stops.
2. It shows each board's dry run: the `convert` and `skip` lines and the count. It repeats the warning above and waits for your go.
3. It applies the change to each board you approved. If a board has several clones, it is migrated once, in one clone, and committed there. The other clones pull it.
4. It validates each migrated board. If validation fails, it reports the failures and changes nothing more.
5. It reports per board how many comments were converted and skipped, and lists every skipped comment with its path, because each needs a hand fix. It names the changed paths so you can stage them.

### What is converted

A comment converts as an old question when it has two or more options and it opens with an `@handle`, has `@anyone` on its first line, or has an `Options:` line above the first option. A first line with a `?` and nothing else is not enough, because that is most often a record with a bullet list. Its options move into the `ask` key and the option lines, the `Options:` line and the opening handle leave the body. Nothing else in the file changes: no `modified` stamp, no other line.

A comment with no options converts when it opens with `@anyone`, or when it opens with a named handle and its card's `waiting` points at that comment. Everything else is left alone and not listed: comments that already have an `ask` key, comments that are not questions, and old questions to a named handle that nothing points at.

A comment is skipped, and left as it was, when it is ambiguous or would give a bad key. Examples are a body that reads as a question by its question mark alone, two options with the same label, a file with a byte-order mark, and a comment inside a symlinked folder. Each skip line gives the reason. A second run changes nothing.

### When it stops

- Uncommitted changes in a comment it would rewrite: it writes nothing and names the files. Commit or stash them. It adds `--force` only if you say so.
- A board whose guide is older than the one that introduced the `ask` key, or has no readable number: no flag overrides this. Open the board once in the current Lanework app, then run it again.
- A refusal naming `lib.sh`: the skills are not installed side by side. Fix the install.
- If your environment blocks the write, the agent gives you the exact command line to run yourself.

## What it changes

Comment `index.md` files only, each written whole to a temporary file in its own folder and then renamed over the original, with its mode kept.

## What it never does

It never commits. It never changes cards, lanes, stamps or anything but comments. It never follows a symlink, and it never converts a comment it is unsure about.

## Good to know

- The board's guide wins over these rules.
- To check every board under a folder by hand, run the script with `--dry-run` on each `.lanework` folder it finds; the script page has the command.
- A dry run never refuses because of the guide or uncommitted files. It prints its plan and notes the problem.

## Reference

- Scripts: [`migrate` scripts](../scripts/migrate.md)

| File | What it covers |
|---|---|
| `skills/migrate/references/rules.md` | What is read and converted, the new form, byte rules, refusals, output |
