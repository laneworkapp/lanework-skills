---
schema: 1
kind: comment
in-reply-to: bb43f867-095b-4812-941e-dbc31668e13b
created:  {at: 2026-12-05T16:09:15Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:09:15Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**:
  - **Proposal: the third cause is ruled in.** It is the same defect at the same place, and the worst of the three: exit 0, no message, and body lines overwritten. One more refusal beside the other two, before the post, exit 1, nothing written: the first line after line 1 that reads `---` with optional trailing blanks must exist and be exactly `---`. Its message names the closing fence; it is not the "no frontmatter" wording. Order: CR guard, first line, closing fence.
  - **Proposal: state the narrowing.** A card with a closing fence `--- ` that does carry a `modified` key is refused after. The body says what that card does today, measured.
  - **Files**: the header's and the docs row's "nothing written" list gain the third cause.
  - **Verification**: four more cases, each with the same three assertions: closing fence `--- ` with no `modified` key; the same with a `modified` key; the same with body lines starting `waiting:` and `modified:` (the body byte-identical); no closing fence. Each names what it does before the fix.
  - **Done when**: no measured shape under "What is wrong" ends with a question posted and the card unmarked, and none exits 0 with the card unmarked.
  - **Risks**: the first line (the third cause left out) goes. The `--- ` line covers both fences: the validator accepts each and `post-ask.sh` refuses each. The held-lease line stands as an accepted change: a CRLF card cannot be staked, nothing is written, and the exit-3 path is untouched.
  - **Not on this card**: any other writer that reads fences the same way. A finding there is its own card in Issues.
