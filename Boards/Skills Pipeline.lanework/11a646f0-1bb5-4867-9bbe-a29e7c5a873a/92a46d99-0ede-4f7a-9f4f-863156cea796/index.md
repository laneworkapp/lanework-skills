---
schema: 1
kind: card
title: "Question readers disagree with the app on option labels"
order: 3072
created:  {at: 2026-12-07T11:34:54Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T11:34:54Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The app's question readers changed (`d9306258a`, validator v13; app card 6059335e), and our copies have not followed. Reported by the app's watch session; the commit's contents are not read here.

**To do**
- Copy five new ask vectors and the new `expected.json` (12 vectors now `schema-fails false`):
  - `accept/labels-combining-mark-inside.md`
  - `accept/labels-final-sigma-and-capital-sigma.md`
  - `reject/label-twenty-five-scalars.md`
  - `reject/labels-capital-and-small-sigma.md`
  - `reject/labels-composed-and-decomposed.md`
- Fold labels as the app's `Schema/1/ASK.md` says (lower each character, then NFC). Today `skills/lanework/scripts/frontmatter.py` and `skills/work/scripts/ask-key.py` use `label.lower()`.
- Take `ASK_LABEL_PATTERN`'s whitespace from the set in `ASK.md`, not `re`'s `\s`.
- Check whether the nine `parts` codes the app added (`0d413ffae`) are covered; record or file what is not.

**Done when** the copied vectors pass in both readers.
