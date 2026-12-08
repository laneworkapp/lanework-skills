---
schema: 1
kind: card
title: "The merge reader still misreads four value shapes"
order: 246784
labels:
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T03:37:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`parse_value` in the merge script returns what a YAML parser reads or raises, so no merge writes a misread value for any of four shapes. This is the build card for [the quoted-key comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650): one branch, one run.

## What is wrong

`lanework-merge.py` reads these shapes differently from YAML and writes the result with no loss line. Measured on main by calling `parse_value` and `merge_doc` on throwaway text, against PyYAML (libyaml 0.2.1); [the counsel's measurements](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231/b4ec49c7-0e9c-48a7-ab2e-c7652029fa09) hold the full table. Theirs later, ours adds `o`:

| Shape (theirs) | YAML reads | Merge writes today |
|---|---|---|
| `labels: [a: b, x]` | `[{a: b}, x]` | `["x", "o", "a: b"]` |
| `labels: ["a": b, x]` | `[{a: b}, x]` | `["x", "o", "a", ": b"]` |
| `labels: [x, t] junk` | refused | `["x", "o", "t"]` |
| `labels:` over `- &a x`, `- !!str y`, `- *a` | `[x, y, x]` | `["o", "&a x", "!!str y", "*a"]` |
| `labels: \|` over `a`, `b` | a string | `["o"]` (read as `\| a b`) |
| `labels: &l [x, t]` | `[x, t]` | `["o"]` |
| `config:` over `a: &x 1`, `t: *x` | `{a: 1, t: 1}` | `{a: "&x 1", o: 2, t: "*x"}` |
| `l: "a" b` | refused | read as `a" ` |

A refused `title`, `rel` or `to` is worse: `merge_doc` calls `parse_value` on them with no guard. Run on a throwaway repo (title `[a` on the earlier side, a later edit on the other): the driver exits 1 with ours kept, and `lanework-merge.py resolve` dies with a Python traceback, so every card after it stays unmerged. A title `|` over `one` is shown in the loss line as `| one`.

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231/b4ec49c7-0e9c-48a7-ab2e-c7652029fa09): refuse, never read. Every caller of `parse_value` gets the refusal as a `ValueError`; the existing `except (ValueError, IndexError)` for `labels`, `reactions` and `config` already keeps the later side's lines.

- **Opener**: an unquoted scalar, key or flow item opening with `|`, `>`, `&`, `*`, `!`, `@`, a backtick or `%` is refused, at top level, in a list or mapping, and in a flow value. Covers block scalars (with or without text under them, a `- |` item too), anchors, aliases and tags.
- **Explicit key `?`**: a flow item, flow key or block key that is `?` alone, or opens with `?` then a blank, is refused (`[? a]`, `{? a: b}`).
- **Flow key colon**: in a flow mapping, an unquoted key whose `:` is followed by anything but a blank, `,`, `}` or the line end is refused (`{a:b}`). A quoted key (`{"a":b}`) and a colon inside a value (`{at: 2026-01-01T00:00:00Z}`) still read.
- **Flow item `a: b`**: in a flow list, an item written `a: b`, `a:` or `"a": b` is refused. A plain `a:b` item and a mapping `{a: b}` are untouched.
- **After a closer**: after a value's closing quote, `]` or `}` only a separator (`,`), the enclosing closer or the end may follow, in a flow and at top level (`l: "a" b`, `[x] junk`, `{a: b} x`, `[{a: b} x]`).
- **Several lines**: an unquoted top-level value over several lines is refused, as it already is in a list or mapping. A quoted or flow value over lines still reads.
- **`title`, `rel`, `to`**: a refused value never raises out of `merge_doc`. The later side's lines stay as written (they already do: the pick is the key's lines). The merge comment names no reading of a refused side: it carries the other side's lines as written in a fence, under a label, the stop-on-loss rule as for any loss. A lane or board title has no thread: the earlier side's lines go as written under the same merged-from heading. The fixer writes the exact line texts and the smoke case spells them out.
- **`board_singles`**: a refused `config` falls back to the built-in kinds (`priority` only), as an unparsed one does today. The docs say so, with the consequence: a custom `single: true` kind is then merged as an ordinary label set.
- **`title_of`** already catches the raise and names the card `untitled`; leave it.

The existing comment-in-a-value cases in `sec_merge` stay green unchanged. Measured on a prototype of the rules above: every one of them passes, and over 150,000 fuzzed values YAML reads, the prototype refuses 2,475 that main misread and refuses none that main read correctly.

**Not**: reading any of the shapes; a scan for the three keys only (5f8521cb takes "cannot be read" from this raise plus its type check, and adds the loss and the stop); the loss line for `labels`, `reactions`, `config` (that is [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622)).

## Files

- `skills/merge/scripts/lanework-merge.py`: `scalar`, `Flow` (`value`, `mapping`, `seq`), `block` (keys and items), `parse_value`; the `title`, `rel` and `to` branches of `merge_doc` (the title lines [51892f02](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca) also edits); the module docstring if it names unreadable values.
- `skills/merge/references/rules.md`: the "cannot be read" row now says what is refused (the four shapes), that `title`, `rel` and `to` keep the later lines with the other side's as written in the merge comment, and that a refused board `config` makes the single kinds the built-in ones. The row for `title` points to it.
- `docs/scripts/merge.md`: the bullet on unreadable values lists the new shapes and the `board_singles` fallback; the Writes row if it names what a merge comment holds.
- `README.md`: the `merge` row of § Sizes for `rules.md` (`tests/check-sizes.sh`).
- `tests/smoke.sh`, `sec_merge`: the cases below, beside the comment-in-a-value block.

## Verification

Cases first, in their own commit, red on main. Each case writes its expected text out; none re-derives it.

| Case | On main | After |
|---|---|---|
| Each row of the table above, as `labels`, and the config rows, theirs later | A misread value written | The later side's lines byte for byte, ours' addition not unioned in, no `&`, `*`, `!`, `\|` or `: ` text in a merged key |
| `[@a]`, a backtick opener, `%a`, `[? a]`, `{? a: b}`, `{a:b}`, `["a":b]`, `[a:]`, `l: "a" b`, `[{a: b} x]`, `{a: b} x`, `- \|` then `- x`, `- \|` with no text | Read wrong | `parse_value` raises `ValueError` |
| Pins: `{"a":b}`, a stamp `{at: 2026-01-01T00:00:00Z}`, `[a:b]`, `[{text: a}]`, `{a: 1}  # c`, `[a:b]`, `"a" # c`, a quoted value over two lines, a flow value over lines | Read | Read, same value |
| `title: [a` against a later `"N"` and the reverse, a card, a comment's `rel`/`to`, a lane, a board | `resolve` traceback; the driver stops with ours | No traceback; the later lines kept; the merge comment holds the other side's lines as written |
| `title: \|` over `one` against a later edit | Loss line says `\| one` | The other side's lines as written, no reading |
| A board whose `config` is refused, a custom `single: true` kind | n/a | `board_singles` is `{priority}` alone |

- One run of the cases against Ruby Psych (system Ruby, libyaml 0.2.1) attached to the closing record: each "YAML reads" and "YAML refuses" cell above.
- The key-by-key comparison against main, every `.md` file the repo tracks: measured on the prototype, 3,443 files and 16,401 keys, 2 refusals and 0 other differences. The two are `config` in `skills/lanework/templates/index.md` and `pipeline-index.md`, which carry the placeholder `{{labels}}`; they are templates, never merged, and are not a back-to-counsel trigger. Every file under `tests/fixtures/app-writes/` and every board file in the repo reads the same.
- `bash -n tests/smoke.sh`; the full run on the branch (the fixer's lead owes it), `tests/scope.sh main` for the line.

## Done when

- Each of the four shapes is refused, never read, by `parse_value` for every caller, with a smoke case per shape and per row above.
- A refused `title`, `rel` or `to` no longer raises out of `merge_doc` or `resolve`.
- The comparison shows the two template refusals and 0 other differences, and every existing `sec_merge` case passes unchanged.
- `rules.md` and `docs/scripts/merge.md` say what is refused, what the merge comment holds, and the `board_singles` fallback.

## Risks

- **Driver writes unattended** on every pull: adversarial review at opus, as counsel ruled.
- **A hand-written board** using `title: &x`, an unquoted `[a: b]` list or a `*` title is now refused, not read: the later side's lines stay and the merge comment keeps the other side's. YAML refuses or reads these differently too.
- **Refused `config`** makes custom single kinds merge as label sets until the config is fixed. Said in the docs.
- **Not closed**: the checks are a list of measured shapes. The two further families a fuzz over valid YAML found (the `@`, backtick and `%` openers with the explicit `?`, and the unquoted flow key colon) are closed here.
- **Order**: lands before [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), whose body still lists its own "anchor, alias, tag or block scalar" and "text left over" refusals and says a raise on `title`, `rel` and `to` "is not caught"; both change when this lands. [51892f02](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca) edits the same `merge_doc` title lines: either order, the second rebases.
- **Same file, other functions**: [the restamp bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89), [the lane and board loop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f6cfd8a7-4c81-456e-914e-8f8078e66a54), [the trashed lane card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd), and [the added-on-both-sides card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cfec8b23-3bd2-4a37-932a-47f07824dd96) share `sec_merge`.
- **Back to counsel if**: 5f8521cb is Active or merged before this starts; an app-written file under `tests/fixtures/app-writes/` or a board file in the repo is refused; a shape can only be closed by reading it; a new family turns up that is not a one-line refusal in the same checks.

## Open calls

None.

## Recommendation

Build: one sonnet fixer, one branch with the quoted-key card, adversarial opus review, one full run; land before 5f8521cb.
