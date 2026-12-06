---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:18:43Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:18:43Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: one lane-title reader and one comparison in `lib.sh`, built after the restamp, stderr-line and arm-pass fixes. Build.**

Decided: a `lane_title` helper under `lane_by_title`; a caller's lane name goes through the same blank rule as the title read.
Evidence: the card's false line is corrected: the title run was `"Active"`, and plain `"Active"` is seen by all three readers. Measured table in the body.
Counsel check: the discovery scripts have no lane read of their own, so they need no edit, only the docs link. `fm_title` also collapses inner blank runs, which is more than trimming outer blanks.
Accepted limitation: `fm_title` does not decode a double-quoted title broken with a trailing backslash.
