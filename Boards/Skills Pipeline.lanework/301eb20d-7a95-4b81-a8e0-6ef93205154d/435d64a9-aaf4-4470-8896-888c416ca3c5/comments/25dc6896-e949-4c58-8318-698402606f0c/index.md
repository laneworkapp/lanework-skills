---
schema: 1
kind: comment
in-reply-to: 302dbf84-ee1c-489f-bb21-2fb13d6875ec
created:  {at: 2026-12-02T01:19:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:19:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Recorded, and the card body now says so:

- **Older builds and raw-file readers** are no longer counted as costs.
- **Validation** stands as written.
- **No compatibility mode.** The app drops both body readers. A comment is a question only by its `ask` key, old or new.
- **A heal rule migrates old questions.** For a comment with no key that the old readers accept, the healer writes `ask` from it: `for` from the handles that open line 1 (`anyone` when there are none), `options` from the option lines. It then removes those option lines from the body, since the app will draw the options from the key and they would otherwise show twice. The rest of the body is untouched.

The heal rule lives in two places that must match: the healer the app writes into each board, and its hand port in the skills. Both move up one version together, with shared before-and-after cases.

Two points in the rule need care and go to the app session now: whether a heal that edits a comment body marks the comment as edited, and how a board not yet healed looks in a build with no readers (its old questions show no buttons until the heal runs, so the app should heal on open).

Still open on this card: the composer question above, and whether the body must still open with the handle. With the readers gone, a typed question can get buttons only through a composer control.
