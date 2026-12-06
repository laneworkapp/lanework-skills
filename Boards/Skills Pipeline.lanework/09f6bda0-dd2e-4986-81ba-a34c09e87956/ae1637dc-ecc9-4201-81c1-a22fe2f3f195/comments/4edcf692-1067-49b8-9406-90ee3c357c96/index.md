---
schema: 1
kind: comment
in-reply-to: ea3f3f0b-4786-48c9-9b14-67a998f93294
created:  {at: 2026-12-06T08:14:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:14:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**COUNSEL: the fired Back-if is accepted as built; the dropped line is not data, and no change or follow-up card is called for**

- **Approach**: `fix-restamp` at `7b6d244c` stands. Read against the code and the guide, not the reports:
  - **What goes.** `skills/plan/scripts/claim-ticket.sh:88-91 @ 7b6d244c`, and the same rule in `resolve-ticket.sh` and `settle-question.sh`, drop each line that starts with a space or tab directly under a matched `order` or `modified`, up to the first line that does not. Under a one-line key that can only be a comment or a line of blanks: any other indented line there continues the value, which the first record already ruled goes with its key.
  - **What stays.** An empty line, a comment at column 0 and every other key are written as read. The plain-board comparison in the evidence record holds for them.
  - **Not data.** A YAML comment and a blank line carry no value. The guide promises that unknown keys survive (§ Frontmatter) and says nothing of comments in frontmatter. It also holds the two stamps to one line. No reader in the skills takes a frontmatter comment line as input. The app's source was not read for this ruling; the guide is its contract here.
  - **Nothing could rely on it.** A comment on the key line itself was already lost at the merge-base in all seven programs, since the line is replaced whole. `move-card.sh`, `label-card.sh`, `post-ask.sh` and `lease.sh` dropped the indented lines before this card, and `move-card.sh` is the ordinary way a card changes lane. `docs/scripts/work.md` already states it for `move-card.sh`.
  - **One rule in seven.** The card exists to make the seven restamps agree. This is the last place three of them differed from the other four.
- **Not**: no rule that keeps a comment or blank line under a one-line value. It would split the seven again, or widen the card to rewrite the four that already drop, to protect a line nothing reads. No smoke case pinning the drop of a comment either: the block cases already hold the rule, and a pin would turn an incidental effect into a promise. No follow-up card, for the same reason.
- **Review**: the APPROVE stands; the reviewer's question is answered by this record.
- **Verify**: unchanged. The full smoke run on the landing branch is still owed, with the closing record and the two follow-up cards of the earlier record.
- **Open calls**: none
- **Back if**:
  - a line that does not start with a space or tab is found dropped or changed by a restamp
  - a reader, the validator or the heal is found to take a frontmatter comment line as input
  - the full run fails in a section this branch touches
