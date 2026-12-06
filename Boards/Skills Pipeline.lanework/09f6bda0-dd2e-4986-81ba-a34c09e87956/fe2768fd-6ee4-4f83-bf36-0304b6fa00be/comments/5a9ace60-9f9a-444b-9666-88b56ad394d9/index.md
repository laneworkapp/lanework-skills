---
schema: 1
kind: comment
in-reply-to: c862c2fb-5b7d-4cd1-9d89-551be409cb11
created:  {at: 2026-12-06T03:36:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T03:36:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: not landable at `fc413dd9`; all three ways out go in before landing, each a refusal or libyaml's own reading**

- **Approach**: measured on scratch copies, libyaml 0.2.1 and a prototype of the three changes: [the probe](attachments/038e9c41-e979-4db8-9bdd-f5e9007dae79/blob.txt). No git, no driver, no smoke run.
  - **Fires 2, a regression: fixed here.** Main kept the second entry and the branch drops it with no loss line. `parse_value` refuses a value `block` did not read to its last line. Main's own reading was wrong too (`text: ""` written over the real text), so the refusal beats both. It also ends the truncation main has with no `#`, and refuses an anchor, tag or block scalar on a dash line that has lines under it.
  - **Fires 1, as old as main, inside the card's promise: fixed here.** The card says no `#` is written and the rule follows the app's parser. libyaml opens a comment at a `#` straight after a closing quote or a closing `}` or `]`. The comment pass takes that case, in and out of `{…}`: a narrower rule is more code. A `#` there is never data: libyaml reads a comment, the YAML spec an error. The one-line shapes then stop parsing, as libyaml refuses them. `title: "abc"#note` reads `abc`.
  - **The line below, as old as main: fixed here.** A mapping line that opens with `{` or `[` is refused. No plain key starts so. The Risks line "cannot be read" is false today and true after.
- **Not**:
  - Landing as is with Risks reworded: the branch loses an entry main kept.
  - Testing the character before the `#` for a quote: `a"#b` is one plain value. The pass must know that a quote or a counted closer has just closed.
  - Reading a `{…}` value on the line below, or a quoted scalar over lines under an entry: refusal only.
- **Split and order**: the same worker, same branch, same four files. New rows first, shown red at `fc413dd9`, then the three changes. The session edits the body before the worker resumes:
  - Proposal: the two extra comment positions; the two refusals.
  - Risks: the `"abc"#note` line comes out. Added to what cannot be read: a quoted scalar over lines under a block entry; an anchor, tag or block scalar on a dash line with lines under it.
  - Risks, still misread and unchanged: `[a: b]` reads as one string; a top-level `|` or `>` reads as that character; an anchor or tag on a one-line item reads as a bare scalar; text after a value's last closer is ignored.
  - A new card in Issues under `merge` for those four, linked from Risks. The newly refused shapes go on [the merge-loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) as more ways in. A note on [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc): `uncomment` in `lib.sh` lacks the closing-quote and closer case.
- **Tier**: sonnet
- **Review**: adversarial, unchanged. The reviewer attacks the pass's quote tracking (a quote it takes as closed that is not) and looks for any value main read as PyYAML does that the branch refuses or reads otherwise.
- **Verify**: rows in `sec_merge`, expected values as literals.
  - Red at `fc413dd9`, through `merge_doc` with both sides adding a label: `[{text: a}#note` then `, {text: z}]`; `[{text: "a"#x: y` then `}]`; `[{text: a, kind: {type: t}}#x: y` then `]`. Real entries only, both additions kept, no `#`.
  - Red: `title: "abc"#note` and `'abc'#note` read `abc`; `- "a"#note` reads `a`.
  - Red, unreadable, the later side's lines byte for byte: one-line `[{text: "a"#x: y}]`, `[{text: a}#note]`, `["a"#note]`; `- text: "p` with its continuation past the entry's indent, with and without a leading `#`, then a second entry; `- a` then `x: 1`; `-` or `- # why` over `{text: a}`; `labels: # why` over `[{text: a}]`; `config: # why` over `{labels: []}`.
  - Pass before and after: `a"#b` in and out of `{…}`; `"a\"#b"`; `'a''#b'`; a block list at its key's indent; a nested list under an entry followed by a sibling key; a `{…}` value over indented lines under an entry followed by a second entry.
  - Key by key against main again: 0 differ, a refusal counted as a difference. The prototype gives 15416 keys, 0 differ.
  - The fuzz again, its generator widened: a `#` with no blank after a closing quote and after a closer; quoted scalars over lines under entries; a `{…}` value on the line below. Three counts must be 0: a `#` key or item written for a valid value; a valid value read otherwise than PyYAML reads it, `[a: b]` apart; a value main read as PyYAML does that the branch does not.
  - Every section `tests/scope.sh main` names, run before the close.
- **The closing record** claims no more than this: the body's cases and these rows; the key-by-key count; the fuzz counts, with what its generator does and does not write. Never "no merge can write a `#`". It names the four shapes still misread and the sections run.
- **Open calls**: none
- **Back if**: the key-by-key comparison differs; the fuzz's third count is not 0; a refusal turns away a value the app wrote; a fourth change to the reader is needed.
