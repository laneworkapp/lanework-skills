---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:46Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:46Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced all cases: migrate writes keys that fail `ask-text-invalid` and `ask-label-invalid`, drops a long emoji option silently, and adds an option the old app never drew.**

- **Decided**: check each built key with `ask_problems` from `work/scripts/ask-key.py`, loaded by path. Any code becomes a skip.
- **Decided**: a non-ASCII label too long by the script's count becomes a skip, not a dropped option. A joining second code point makes the line no option, as in the old app.
- **Rejected**: a full grapheme counter. The standard library has none, and the check already turns any leftover mismatch into a skip.
- **Evidence**: five scratch comments converted, three failing `ask-key.py check` and the app validator; one reported 2 of 3 options, one 3 where the old app drew 2. With a patched copy: four skips, one clean convert, validator 0 failures. The 45 existing fixtures gave identical output.
