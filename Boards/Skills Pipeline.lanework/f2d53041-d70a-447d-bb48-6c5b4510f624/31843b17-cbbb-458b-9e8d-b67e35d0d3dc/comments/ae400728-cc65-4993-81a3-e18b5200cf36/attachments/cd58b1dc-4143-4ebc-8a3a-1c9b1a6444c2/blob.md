# The RESULT record's nine header items, read against main at 88fea03f

| # | Item | On main now | In this card |
|---|---|---|---|
| 1 | `import/references/mapping.md`: an unreal Obsidian date "stays text" | Stands. `DATE.search` takes the first `@{YYYY-MM-DD}` whether real or not, so an unreal first date gives no `due` even when a real one follows; `DATE.sub` then removes every date from the title, and only one in the body stays as text | Text fix in `mapping.md` |
| 2 | `mapping.md`: archived = items under `## Archive` | Gone. The line reads "items after `***` / under the plugin's `## Archive`", which is what `archived = True` after a `***` line does | Dropped |
| 3 | `migrate-asks.py` header: a dry run never refuses | Stands. "not a board" and "cannot load work/scripts/ask-key.py" return 1 before `dry` is read; the second is also missing from the header's Refusals list | Docstring fix |
| 4 | `ask-key.py` usage names `check` and `emit` only | Gone. The usage block lists `check`, `recap`, `for`, `emit` | Dropped |
| 5 | `post-ask.sh` header: a body opening with a byte-order mark is refused only in the old-form path | Stands. At the gate `lint-ask.sh --writing` refuses it too ("the body opens with a byte-order mark (U+FEFF)") | Header fix, after the fixes named in the record land |
| 6 | `frontier.sh` header: `waiting` marked on Working tickets | Stands. `waiting_set` runs inside `for LANE in Frontier Blocked Working` | Header fix, after the fixes land |
| 7 | `file-question.sh` header: Recap always follows the options | Stands. Old form: `[ -z "$opts" ] ||`; keyed form: `emit --recap` appends only when there are options | Header fix, after the fixes land |
| 8 | `file-record.sh` writes `supersedes` relations with no guide check | Stands. `file-ticket.sh` refuses `--depends` through `relations_enabled`; `file-record.sh` never calls it | Not here: a behavior change, its own Issues card |
| 9 | `found-board.sh` header: the exit 2 list omits padded and reserved names | Stands. `stamp_args_ok "$NAME" "$MODEL"` exits 2 and the list does not name it | Header fix, after the fixes land |

The docs pages already state the code's behavior for items 5 to 7 and 9 (`docs/scripts/plan.md` § frontier.sh: "in any of the three lanes"), so those four are header text only.

## The flags comparison, tried

A read-only trial over all 36 scripts on main: every `--flag` in a script's header usage lines appears in its docs section's usage block or Inputs table, and every `--flag` in that block or table appears somewhere in the script. No mismatch today, so the check starts green without rewording any page.
