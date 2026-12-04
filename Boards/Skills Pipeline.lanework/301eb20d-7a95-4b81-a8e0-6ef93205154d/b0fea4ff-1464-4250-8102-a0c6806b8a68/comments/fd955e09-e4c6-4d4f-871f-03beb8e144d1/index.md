---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**The fault reproduces: for a lane body that opens with a list, the dry run says the sentence goes after the first sentence, and the apply puts it above the list.**

**Decided**: one helper decides both where the sentence goes and how the dry-run line words it, so the two cannot drift apart. The digest does not change, because it does not hash the detail text.
**Rejected**: rewording the line to cover both cases at once ("after its first sentence, or above"), because the owner needs to know which one this lane gets.
**Evidence**: On a founded pipeline board with Issues set to a two-item list, `heal-descriptors.py` printed `... after its first sentence`. `--apply` then wrote the sentence, a blank line, and the list untouched.
