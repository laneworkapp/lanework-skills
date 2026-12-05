---
schema: 1
kind: comment
created:  {at: 2026-12-05T11:01:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T11:01:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
RESULT: `docs/` brought up to 0.15.0 and committed on the owner's chat instruction (`ee160a26`, pushed to `main`). The card stays in Ideas: its lane is the owner's move.

- **Pages**: 21 files. Nine skill pages and nine script pages (new: `import`, `migrate`, both kinds), `README.md`, `install.md`, `scripts/README.md`. The script index lists 36 scripts in nine skills.
- **Method**: each page rewritten against the script's header and code, or the skill's `SKILL.md` and references. No script was run; every statement comes from reading.
- **Main corrections**: questions as the `ask` key throughout; `Boards/` as the default folder; `start-card.sh`, `ask-key.py`, `sign-board.py`, `deps.sh` documented; counsel on the `work` page; plan dependencies as `depends-on` relations; `move-card.sh` and `resolve-ticket.sh` no longer said to clear `waiting`; `watch-boards.sh` said to exit 2 without `fswatch`.
- **Linked**: `README.md` (one line above Skills), repo `CLAUDE.md` layout table (a `docs/` row saying a page changes with its skill).
- **Checks**: 0 broken relative links or anchors over all 21 files; no home path, name or email; `check-refs.sh` 301 references, 0 missing; `check-sizes.sh` 64 rows, 0 wrong. The full smoke was not run: no file under `skills/` changed.
- **Still open**: the card's call on a check that keeps `docs/` current. Today only the `CLAUDE.md` row asks for it.
- **Found while reading, not fixed** (header or reference text against code):
  - `import/references/mapping.md`: an unreal Obsidian date "stays text"; the code removes every `@{...}` date from the title, and reads only the first.
  - `mapping.md`: archived = items under `## Archive`; the code archives everything after a `***` line.
  - `migrate-asks.py` header: a dry run never refuses; the code exits 1 on "not a board" or a missing `ask-key.py`.
  - `ask-key.py` usage line: names `check` and `emit` only; `for` and `recap` work.
  - `post-ask.sh` header: a body opening with a byte-order mark is refused only in the old-form path; the code refuses more widely.
  - `frontier.sh` header: `waiting` marked on Working tickets; the code marks it in Frontier, Blocked and Working.
  - `file-question.sh` header: Recap always follows the options; the code adds it only when there is at least one option.
  - `file-record.sh`: writes `supersedes` relations without the guide check `file-ticket.sh` makes.
  - `found-board.sh` header: exit 2 list omits padded and reserved names.
