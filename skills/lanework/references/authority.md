# Authority

Before any write, read in order:

1. **The guide**: app-maintained, the complete current spec. Never edit it. Never trust a remembered version over today's file.
   - **Core**: `<board>/CLAUDE.md` (twin `AGENTS.md`): layout, the key table, stamps, create/move/trash, attachments, comments, mentions, git.
   - **The rest**: `<board>/.agentguide/` (`lanes.md`, `labels.md`, `config.md`, `cards.md`, `tools.md`, `colors.md`). Before writing anything past a key's example, read the file the core's key table names for it.
   - No `.agentguide/` (an older app) → `CLAUDE.md` holds it all: a skill's citation of an `.agentguide/` file means its § Frontmatter there.
2. **Board `index.md` body**: below the first `##` = owner's instruction sheet (repo facts, what "verified" means, blast radius, card bars).
3. **Each lane's `index.md` body**: entry/exit policy, and whether the lane is out of scope for agents. Read before filing into or moving out of it.

Lower layers refine, never override. Skills sit below all three: board files win.

Exception: a new board has no guide until its first open. Until then `founding.md` is the authority.

A feature the board's guide doesn't describe may not exist there, so follow the guide.
