---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:55:42Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:55:42Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the reader reads the subset the app writes and refuses the rest, in the reader itself; one build with [952c9e79](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650), landed before [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622)**

- **Approach**: refuse all four shapes; read none. `parse_value` either returns what YAML reads or raises, for every caller. Each row of [the measurements](attachments/8a437ded-8651-42e8-ac5e-7b583d5d05b9/blob.md) writes wrong text today.
  - An unquoted scalar opening with `|`, `>`, `&`, `*` or `!`, anywhere: refused. Covers block scalars (top level, and one with no text under it inside a list or mapping) and anchors, aliases, tags.
  - A flow list item written `a: b`, `a:` or `"a": b`: refused.
  - After a value's closing quote, `]` or `}`, only a separator, the closer or the end may follow, in a flow and at top level (`l: "a" b` too).
  - An unquoted top-level value over several lines: refused, as it already is inside a list or mapping.
  - `title`, `rel`, `to`: a refused value never leaves the file a conflict and never shows a misreading. The later side's lines stay; the loss names the other side's lines as written.
  - `board_singles`: a refused `config` falls back to the built-in kinds, as an unparsed one does today. Say so in the docs.
- **Not**: reading the shapes. The app writes none of them, and each read is one more piece of YAML this reader would hold alone. Not a scan for the three keys only: 5f8521cb then takes "cannot be read" from this raise plus its type check, and adds the loss and the stop. Not the loss line for `labels`, `reactions`, `config`: that is 5f8521cb.
- **Split and order**: one fixer, one branch, with 952c9e79 (same functions, same smoke section). Depends on nothing unlanded; `lib.sh` on main is the reference. Lands before 5f8521cb; touches the `merge_doc` title lines [51892f02](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca) also changes: either order, the second rebases.
- **Tier**: sonnet.
- **Review**: adversarial (opus). The driver rewrites board files on every pull with no agent present.
- **Verify**: a smoke case per row of the attachment, expected text written out in the case: no merged key holds `&`, `*`, `!`, `|` or `: ` text from a refused value; the later side's lines byte for byte. The card's key-by-key comparison against main, every refusal listed with its file. One run of the cases against Ruby Psych (libyaml 0.2.1), attached to the closing record.
- **Open calls**: none
- **Back if**: 5f8521cb is Active or merged before this build starts; an app-written file under `tests/fixtures/app-writes/` or any board file in the repo is refused; a shape can only be closed by reading it.
