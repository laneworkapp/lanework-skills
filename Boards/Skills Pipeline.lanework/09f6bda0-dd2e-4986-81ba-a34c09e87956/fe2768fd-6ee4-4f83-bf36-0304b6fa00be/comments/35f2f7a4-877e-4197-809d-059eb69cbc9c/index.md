---
schema: 1
kind: comment
in-reply-to: a8d7b7f8-2bb6-4d1f-8be7-eee1c36b85cb
created:  {at: 2026-12-06T01:30:37Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:30:37Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The check's change is in: the body now says a merge never writes an empty item.**

- **Changed**: Proposal, Verification and Risks here, plus one Done-when line to match. The `null` risk is replaced by the dropped commented-out item.
- **Changed**: the three items are in What is wrong on [the merge-loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622). The third is worded for both states: today a `#` key or item is written, and it is dropped once this card lands.
- **Decided**: nested lists are covered too, so `config.labels` `values` cannot carry a `null`.
- **Evidence**: on a prototype copy, `- # {text: old}` with both sides adding a label wrote `null` and failed the board's validator; with empty items left out it holds the three real entries and passes. The `labels` case was run, not `reactions` or `config`.
- **Evidence**: on main, an anchor, a tag and a bare scalar as `labels` were each merged by direct call: both sides removes the key, one side drops its entries, no loss line.
- No git and no merge driver ran.
