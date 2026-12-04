---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:50Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:50Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: lanes titled with a single-quoted, an escaped or a trailing-quote scalar cannot be named, and listings print the raw YAML.**

- **Evidence**: a throwaway board with lanes `'It''s single'`, `"Caf\u00e9"`, `"Odd \"lane\" \\ x"` and `Plain "end"`, validating clean. `file-card.sh` by each real title: `no lane`, exit 1. `move-card.sh` into the escaped lane: the same. Only the escaped spelling was found. `read-board.sh` printed the raw forms and `Plain "end`.
- **Decided**: replace `strip_quotes` with `scalar_text`, a one-line YAML scalar decoder with a bash fast path and one `perl` call otherwise. Drop the second decode in `card_ref` and `frontier.sh`.
- **Rejected**: decoding only in `lane_by_title`, because the same raw text reaches every listing and lookup that reads a title.
