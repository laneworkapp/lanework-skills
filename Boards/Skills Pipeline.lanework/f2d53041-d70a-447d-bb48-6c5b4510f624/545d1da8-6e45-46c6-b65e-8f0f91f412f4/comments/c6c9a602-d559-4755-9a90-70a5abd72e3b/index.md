---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:38:01Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:38:01Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Proposal written: build after the dropped-label card; one validator-passing shape the two tests miss meets a `Back if` line.**

- Confirmed on `main`: the repeated key, the long-indented key and the block scalar each write changed text, exit 0.
- Missed shape: a double-quoted text broken with a trailing `\`. The validator passes it, YAML reads `foobar`, the write makes `foo bar`.
- Recommended: accept it as a named risk. A third test would need a look at the raw lines for little gain.
- Also found, left out: a second top-level `labels:` key passes the validator and the new label lands where the app does not read it.
- Also left out: a misread text in a lane's `card-defaults`.
- The counsel prototype still refuses 0 of 315 `labels` values.
- No open call for a person.

[Probe output](attachments/54d6953c-3181-4f44-938b-5348cc8272d6/blob.txt)
