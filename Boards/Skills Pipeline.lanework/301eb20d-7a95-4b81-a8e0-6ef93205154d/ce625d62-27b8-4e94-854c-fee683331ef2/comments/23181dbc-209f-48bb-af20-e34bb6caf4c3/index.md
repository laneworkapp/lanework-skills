---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:36:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:36:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: one key rule and one line-end rule for all three shell readers in `lib.sh`, read-side only; no script gains the ability to rewrite a CRLF file on this card**

- **Approach**:
  - **Line ends**: `fm_value` and `fm_last` read a CRLF file as `fm_title` already does (the CR before each LF dropped, the `---` fences included). Both, not `fm_last` alone: the gap is wider than the sort order. Measured on a throwaway board, a CRLF card with `cite-as: Q1` reads empty through `cite_of`, so `next_cite` would mint `Q1` again, and a CRLF lane is not found by `lane_by_title` (`move-card.sh`: "no lane"). A lone CR that is not before an LF stays out: such a file fails the validator.
  - **Key spelling**: `title :` is decided as read. The app parses frontmatter with a full YAML parser, the validator passes the file, and `read-board.sh` prints it. The rule covers every key, not `title` alone: `order : 30` splits the same way today (read-board sorts it at 30, `fm_value` and `fm_last` read nothing). A key wrapped in one pair of quotes (`"title": X`) is the same defect, measured the same, and goes in with it. A quoted key holding an escape is an accepted limit, stated in the `lib.sh` comment.
  - **Last occurrence**: `cite_of` reads the last `cite-as`, so `card_ref` follows. `next_cite` must never mint a number that a card's last `cite-as` already holds.
  - **The mirror**: the Python `fm_value` inside `read-board.sh` is documented as the `lib.sh` reading. It takes the same line-end and key rule, and stays first-wins (no parse says which is last).
  - **Smoke**: the Approved-pick case writes its own lane `order` lines and stops matching the template's `4096`.
- **Not**:
  - Not a fix in `fm_title` alone for the spaced colon: three readers with three key rules is how this card came to exist.
  - Not a YAML parser in awk. The shell readers stay line readers of top-level one-line keys. `key:value` with no blank after the colon keeps its current reading.
  - Not new CRLF writing. `label-card.sh` and `move-card.sh` refuse a CRLF card today, and that stays. Line-ending-preserving rewrites are another card.
- **Split and order**: one worker. Tests first in their own commit, red, then the readers, then comments and docs. The proposal names these files: `skills/lanework/scripts/lib.sh`, `skills/lanework/scripts/read-board.sh`, `tests/smoke.sh`, `docs/scripts/lanework.md`, plus `skills/lanework/references/reading.md` and the `arm-pass.sh` header only where a sentence there is no longer true. The `lib.sh` comments that say "every other key stays first-wins" and "only `order` reads this way" are rewritten in the same change.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: adversarial. Trigger: this record asks for it. `fm_value` sits under every script, and a CRLF lane or card that was invisible to the writers becomes visible.
- **Verify**:
  - A red-then-green case per shape, each asserting that `read-board.sh` and the shell reader print the same thing: CRLF card with two `order` lines (`arm-pass.sh` and read-board place it alike); CRLF card's `cite-as` through `cite_of`, `card_ref` and `next_cite`; two `cite-as`; `title : B` after `title: A`; `order : N`; a quoted key.
  - A writer inventory in the proposal: every script whose write is gated on an `fm_value` read (`kind`, lane title, `order`, `id`). For each, a run against a CRLF lane and a CRLF card on a throwaway board, ending in one of two results: refused with the file byte-identical, or a write that touches no CRLF file. The inventory is quoted in the closing record.
  - A board with no CRLF file, no duplicate and no spaced or quoted key prints byte-identically before and after, through `read-board.sh`, `arm-pass.sh` and `frontier.sh`.
  - `tests/smoke.sh` whole, not only `--only arm_pass,cite_as,founding`: the readers changed are sourced by every section.
- **Open calls**: none
- **Back if**:
  - the inventory finds a script that would now rewrite a CRLF `index.md`, or mix line ends in one
  - the app turns out to read `key :` or a quoted key differently from `read-board.sh`
  - the key rule cannot be one shared rule across `fm_value`, `fm_last` and `fm_title`
  - a no-duplicate, LF-only board prints differently after the change
  - `next_cite` needs more than the last-occurrence read to stay collision-free

Source of the four items: the review notes on [read-board reads a duplicated title or order first-wins where the app reads last](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ff97f06-8be4-4283-8009-db6fe939e588).
