---
schema: 1
kind: card
title: "Check docs/ against the scripts, and correct six header and reference texts"
order: 5120
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - {text: "import", kind: {type: "skill", text: "Skill"}}
  - {text: "migrate", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-05T10:57:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "docs"}}
modified: {at: 2026-12-06T02:11:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`docs/` is committed; a new `tests/check-docs.sh` will hold what a machine can read in it, and six header and reference texts that disagree with their code get corrected.

## What is wrong

Nothing checks `docs/`. `tests/check-refs.sh` and `tests/check-sizes.sh` do not read it, and `tests/scope.sh` maps `docs/*` to `-` (static alone). Only the `docs/` row of the repo `CLAUDE.md` asks for a page to follow its script.

Six texts on main (`8197922a`) say something the code does not:

| where | says | the code |
|---|---|---|
| `import/references/mapping.md`, the `@{YYYY-MM-DD}` row | the first real date is `due`; an unreal date stays text | takes the first match, real or not (`DATE.search`): an unreal first one gives no `due`, even before a real one. `DATE.sub` removes every date from the title; one in the body stays |
| `migrate-asks.py` docstring | a dry run never refuses; the Refusals list has no `ask-key.py` | a failed `ask-key.py` load and "not a board" return 1 before `dry` is read |
| `post-ask.sh` header | a body opening with a byte-order mark is refused (said of the old form only) | refused at the gate too (`lint-ask.sh --writing`) |
| `frontier.sh` header | `waiting` marked on Working tickets | marked in Frontier, Blocked and Working |
| `file-question.sh` header | Recap follows the options | only when there is at least one option, in both forms |
| `found-board.sh` header, exit 2 | no refusal of a bad `--name` or `--model` value | `stamp_args_ok` exits 2 on an empty or control-character name or model, and a padded or reserved name |

The docs pages already state the code's behavior for the five scripts.

## Proposal

**1. `tests/check-docs.sh [<repo root>]`** (default: this repo; a scratch copy works). One line per fault, then a summary with the counts of scripts, skills and links; exit 1 on a fault or an empty population. "Script" = a regular `.sh` or `.py` file directly in `skills/*/scripts/` (untracked `__pycache__` folders sit beside them). It fails when:

- a script has no `## ` heading in `docs/scripts/<skill>.md` or no index row in `docs/scripts/README.md`
- a heading or row names a script that is gone
- a skill has no `docs/skills/<name>.md`
- a stated count is wrong, or its sentence is gone: "There are N, in <word> skills" in `docs/scripts/README.md`; "all <word>" in `docs/install.md`
- a relative link or anchor under `docs/` is broken (code spans and fences skipped; a target outside `docs/`, today `CHANGELOG.md`, resolves from the root)
- a flag in a script's usage is nowhere in its docs section
- a flag in the section's first code block or Inputs table is nowhere in the script

"Usage" is read from the header (leading comment block, or module docstring): the text after `usage:` in any case; any line starting with the script's own file name, cut at a run of three spaces; and following lines that start with `[` or `--` and are not a flag with its explanation. `lib.sh` has none and is skipped by name; any other script with no usage line fails, so a reworded header cannot switch the flag check off.

It runs in `sec_label_kinds`, beside `check-refs.sh` and `check-sizes.sh`.

**2. `tests/scope.sh`**

- Map: `docs/*` takes `label_kinds`; a new row `tests/check-docs.sh  label_kinds`.
- For each changed script whose `docs/scripts/<skill>.md` the range left alone, one stderr line naming both. Printed before any early `full` exit. The stdout line and the exit code do not change.
- The `doc|static` case in `sec_static` expects `static` alone for a docs edit: it becomes `static,label_kinds`.

**3. Text**, one line or sentence each:

- `mapping.md`: the first `@{...}` is `due` when it is a real date, else no `due`, counted; every one leaves the title; one in the body stays.
- `migrate-asks.py`: Refusals gains the `ask-key.py` load; "a dry run never refuses" is narrowed to the guide, `lib.sh` and dirty files.
- `post-ask.sh`: the byte-order mark joins the gate's list of refused bodies.
- `frontier.sh`: `waiting` is marked in all three lists.
- `file-question.sh`: Recap only when there is an option.
- `found-board.sh`: the exit 2 list gains the four stamp refusals.

**Not here**: no check of exit codes against headers, and no failing check for "script changed, page did not" ([counsel](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc/ae400728-cc65-4993-81a3-e18b5200cf36)). The missing relations check in `file-record.sh` is [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07540d2e-359d-4fe7-8e09-2c7c87068749). [The earlier header sweep](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77afdf22-0c32-4189-996b-987ceee15aa1) is not reopened.

## Order

One worker, one branch, tier sonnet, standard review. Built after these are on main:

- [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50): `file-question.sh`; its branch also has uncommitted `tests/scope.sh` edits
- [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc): `post-ask.sh`
- [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195): `post-ask.sh` and others
- [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70): `label-card.sh`, `lib.sh`

Then each header above is re-read on the merged file, the docs section of every script those four changed is re-read once against it, and the flag comparison is run again. None of the four edits `frontier.sh` or `found-board.sh`.

## Files

| path | change |
|---|---|
| `tests/check-docs.sh` | new |
| `tests/scope.sh` | two map rows, the note, its header |
| `tests/smoke.sh` | `sec_label_kinds`: run the check and its scratch-copy cases; `sec_static`: the docs case and the note cases |
| `skills/import/references/mapping.md` | the date row |
| `skills/migrate/scripts/migrate-asks.py` | docstring |
| `skills/work/scripts/post-ask.sh` | header |
| `skills/plan/scripts/frontier.sh` | header |
| `skills/discovery/scripts/file-question.sh` | header |
| `skills/lanework/scripts/found-board.sh` | header |
| `README.md` | § Sizes: the `mapping.md` row and the `import` totals (`check-sizes.sh`) |
| `CLAUDE.md` | `check-docs.sh` in the `tests/` row and the Verified bullet; the `docs/` row says what it holds and that behavior prose is unchecked |

No `CHANGELOG.md` entry: nothing a plugin user would notice. A docs page changes only if the check or the re-read finds it wrong.

## Verification

- **Green on main**: a clean scratch copy (`skills/`, `docs/`, `CHANGELOG.md`) passes.
- **Fail-before**, each on its own scratch copy, each failing and naming the fault: a script heading removed; a heading for a script that does not exist; a skill page removed; a wrong script count; a broken anchor; a flag added to a script's usage; a flag added to an Inputs table.
- **Scope note**: prints for a branch that changes a script alone, not for one that changes its page too; stdout is the same line as before in both.
- `tests/scope.sh --check` is clean.
- **Headers**: each corrected sentence read against the code on the merged file; the diff of each script touches comment or docstring lines only.
- `tests/scope.sh main` passes its sections; the full run is owed on main.

## Done when

- `tests/check-docs.sh` passes on main and runs in the smoke suite, and a docs-only change selects it.
- Each mutation under Verification fails it, as a smoke case.
- `tests/scope.sh` prints the note, with unchanged stdout and exit.
- The six texts match the code.
- The repo `CLAUDE.md` names the check.

## Risks

- CI and `scripts/release.sh` run the full suite, so docs drift now blocks a release; a branch that adds a script or a usage flag must write its docs in the same change.
- The check reads headings, rows, flags and links. Behavior prose can still drift; the scope note is the only prompt for it. A flag the code takes but the header's usage leaves out is not seen, nor is a leftover page for a removed skill.
- The flag comparison passes on all 36 scripts today under the usage rule above (read-only trial). **Back to counsel** if it needs a page or header reworded beyond one line, if the note cannot be added without changing `scope.sh`'s stdout or exit, or if a merged fix rewrites a listed header line so the item no longer reads as above.
- `mapping.md`'s fix leaves the script's own summary label, "dates that are not real dates (kept as text)", which is untrue for a date in a title. Changing it is behavior, outside this card.
- Same files, so not built in parallel: [guide v131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad), [reserved handle](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38) (`post-ask.sh`), [comments over several lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) and [filing input that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723) (`file-question.sh`, `found-board.sh`), [migrate refusals](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399) and [virama test](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4) (`migrate-asks.py`), [Add Context](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ea72a215-5f34-4e63-9ad6-fc0bb67786c4) (`scope.sh`), [shorter card writing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11) (`scope.sh`, README § Sizes), [heal v11](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (README § Sizes, `CLAUDE.md`).

## Open calls

None. How the docs stay current is settled by [counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc/ae400728-cc65-4993-81a3-e18b5200cf36).

## Recommendation

Build: the check is green on today's pages, and the rest is six lines of text.
