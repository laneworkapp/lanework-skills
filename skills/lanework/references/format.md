# Format

Orientation for when no board is at hand. On a board, its guide is the spec (`authority.md`), § Layout first.

- Board = folder `<Name>.lanework` of plain dirs + UTF-8 Markdown, rendered live by the Lanework macOS app. No API, nothing to sync: **the files are the board**.
- **Depth = type**: 1 lane, 2 card. Folder names = lowercase uuids, permanent; titles live in frontmatter. Every item = folder + `index.md` (YAML frontmatter, then Markdown). Cards also hold `attachments/`, `comments/`, `relations/`.
- Board body: above the first `##` = description; below = the owner's instruction sheet for agents.
- **App-owned**, never written, edited or copied by you: `CLAUDE.md` + byte-identical `AGENTS.md` and `.agentguide/` (the guide), `.schema/`, `.bin/` (validator, heal, its `HEAL.md`; older apps: `.schema/bin/`), `.gitignore`, `.log/`. `.trash/` takes a delete's `mv` only (`writes.md` § Paths).
