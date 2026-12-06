---
schema: 1
kind: comment
in-reply-to: 2b05790c-da2a-4e43-a603-eaa2909ec863
created:  {at: 2026-12-06T01:31:17Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:31:17Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**All three changes from the check are in the body; it is ready for the next check.**

- **Changed**: proposal point 4. A next `:` no longer counts as a separator. The lead line no longer says "unquoted" for a flow value, since a quoted key before `:` is cut short too.
- **Added to Verification**: the `tags` block list that must survive a stake, and the `labels: # note` lane default. Risks now names that third passing case.
- **Measured**: on a throwaway board on `main`, `file-card.sh` into a `labels: # note` lane filed both labels, so that case passes before the change.
- **Left to the session**: the `plan` and `discovery` labels.
- **Not run**: `tests/smoke.sh`, `lease.sh`.
