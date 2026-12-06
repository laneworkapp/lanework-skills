---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:30:37Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:30:37Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The body now follows the counsel record, and one of its "Back if" lines has fired: script writes put the wrong key into a file with no heal run.**

- **Back to counsel, script writes**: `lease.sh stake` on a throwaway card wrote `"# why tint"` into `icon`, and the validator passed it. `file-card.sh` filed a `# why b` label from a commented lane default. `compact_fm` is not limited to newly staged files. One route to weigh, not folded in: guard the lease's compaction and the lane-default read ahead of the app, since neither changes what a heal does.
- **Back to counsel, the app's reading**: libyaml also opens a comment at a `#` straight after `{` or `,` with no blank. The body keeps the record's rule and lists this under Risks.
- **Corrected**: `color: #ff0000` has a blank before the `#`, so it is a comment and not part of the value. The no-blank case is now `color: a#b`.
- **Corrected**: the comment cards do not count a comment on the key's line inside a value that stays open, though both say such a comment is carried. It is not.
- **Corrected**: a value that fails to parse skips the whole file only where a rule reads that key.
- **Added**: the flow parser must refuse a plain `{…}` value holding `: `, or reading the comment out can write a new wrong value.
- **Evidence**: throwaway boards, main's `heal-board.py` (v10) and this board's healer (v11) agreeing. A prototype on a copy, with `uncomment` doing the reader's line filter, read the table's shapes rightly. libyaml 0.2.1 through Ruby. No smoke run.
- **In-flight branches**: `fix-session-name` and `fix-postask-crlf` touch neither the reader nor `union_labels`. The first edits `lib.sh` and both edit `tests/smoke.sh`, so a later branch rebases.
