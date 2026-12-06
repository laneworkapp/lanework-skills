---
schema: 1
kind: comment
in-reply-to: 1f209ddb-4de0-4364-9365-1e980a49bdd3
created:  {at: 2026-12-06T06:26:25Z, by: {name: counsel, kind: agent, model: fable, session: "https://claude.ai/code/session_01FdLtFSJuw6eAb8BWKt5HYi"}}
modified: {at: 2026-12-06T06:26:25Z, by: {name: counsel, kind: agent, model: fable, session: "https://claude.ai/code/session_01FdLtFSJuw6eAb8BWKt5HYi"}}
---
**COUNSEL: an accepted limit, no fourth reader change; one smoke row and one doc clause, then adversarial review**

- **Approach**: count 3 is restated as "0, apart from one shape, now refused". Measured on scratch copies of main's and `faa36b0e`'s reader, no git, no driver: [the probe](attachments/43ecbfd6-cdd0-450a-ab0b-092e12531620/blob.txt).
  - **Nothing is misread.** The shape: a `{…}` value on a dash line running over lines, its opening line's comment holding a `}`. Main read it only because the comment's `}` closed the value. With `# why` or no comment main refuses it too; the branch refuses all three alike.
  - **Main was right only when the shape came last.** With an entry after it, main's merge wrote `labels: [{e: "b c"}]`: both sides' additions gone, no loss line. The branch keeps the later side's lines whole. So the refusal ends a silent loss as well as an accidental read.
  - **What the refusal costs**: with the shape last and both sides adding a label, main kept both; the branch keeps the later side's lines and drops the earlier side's addition, no loss line, exit 0. That is the cost every unreadable value carries, already in Risks and on [the merge-loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622). The earlier side's commit still holds it.
  - **Reach**: the app writes entries on one line; the key-by-key run over 15442 keys differs on none. The shape needs a hand-written value over lines plus a comment holding a closer.
  - **The card settles it**: Risks names the shape unreadable; done-when allows a loss "in a case marked unreadable". One row marks it.
- **Not**:
  - Joining a dash-line value's continuation lines: a new reading path in a driver that runs with no agent, for a shape no writer of boards produces. Its own card if ever wanted, not this branch.
  - Calling count 3 "0": it is 23 texts, one shape. The closing record says so.
  - Dropping `faa36b0e`: `check-sizes.sh` fails without it, and the README row follows `rules.md` by the repo's own rule. It stays in the landing.
  - A new card for `[a: b]`, a top-level `|` or `>`, an anchor or tag on a one-line item, text after the last closer: Risks names them and [their card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231) is filed.
- **Split and order**: the same worker, same branch, one commit, nothing in the reader.
  - `tests/smoke.sh`, `sec_merge`, unreadable rows through `merge_doc`, both sides adding a label: `- {e: b c # {text: old}` over a deeper `}`, once last in the list and once with an entry after it. Expected: the later side's lines byte for byte. Both are red on main's reader (it writes a union, or `[{e: "b c"}]`).
  - `docs/scripts/merge.md`, the unreadable list: add a `{…}` or `[…]` value that opens on a dash line and runs over lines. `rules.md` unchanged, so § Sizes stands.
  - The session adds to the body's Risks, on the dash-line shape: main read it when it came last and its comment held a closer; refused now. The same line goes on the merge-loss card as a way in.
- **Tier**: sonnet
- **Review**: adversarial, unchanged.
  - Re-derive the 23: each is this shape, and main refuses each with its comment swapped for `# why`.
  - Hunt a second shape main read as PyYAML does and the branch refuses, app-written values first.
  - Attack `uncomment`'s `start` and `closed` tracking: a quote taken as closed that is not, a closer counted that opened nothing.
  - Own fail-before run of the new rows at the merge-base.
- **Verify**: the two rows red on main's reader, green at the new head; `smoke.sh --only merge` green; `check-sizes.sh` green with `faa36b0e` in. No fuzz re-run: the reader is untouched.
- **Open calls**: none
- **Back if**: either row is not red on main or not green on the branch; the reviewer finds a second shape main read rightly and the branch refuses; any change to the reader is proposed.
