---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:24:50Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:24:50Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Body rewritten as a proposal following the counsel record, recommending Build; one traceback shape falls past both guarded reads and meets the third "Back if", so it needs a word at the check.**

- **Decided**: `union_labels` takes `--card <path>` and guards the two reads only when it is passed, so the filing scripts print what they print today. `ValueError` joins the caught types. `docs/scripts/lanework.md` joins the files.
- **Found past the reads**: `text: "\ud800"` passes both reads and the board validator, then ends in `UnicodeEncodeError` at the write; the card is unchanged. The body leaves it out.
- **Corrected**: one guard of the three types the board and lane reads catch does not cover every shape: a short `\u` escape raises `ValueError`. With a session id set and a UTF-8 locale, a non-UTF-8 byte in the frontmatter never reaches `union_labels`: `lease.sh check` fails first, so the verify cases run without a session id.
- **Evidence**: on a throwaway board with a copy of this board's `.schema`, 14 unreadable shapes at the two reads printed a traceback with the card unchanged and failed the validator; a readable card got its label.
- **Branches**: `fix-session-name` and `fix-postask-crlf` change neither `union_labels` nor `label-card.sh`; only the branch point depends on them.
- **Seen, not in this card**: `file-card.sh` with a non-UTF-8 title and a label or lane default prints a traceback. On a board with no validator, a `labels` block with one entry indented short is rewritten without that entry, exit 0.
