---
schema: 1
kind: card
title: "A merge loses text from labels, reactions or config without saying so"
order: 18432
labels:
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:23:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A merge keeps every label, reaction and setting it cannot combine: the earlier side's lines stay on the board and the merge stops, and comments stay in a rewritten key.

## What is wrong

A merge can lose text from `labels`, `reactions` or `config` with no merge comment and no stop, against the merge skill's stop-on-loss rule. Measured on main by calling `merge_doc` and `parse_value`; [the runs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622/063641eb-b5b1-4e38-ae2a-21f9e46b84f1).

- A rewrite of the key drops every comment in it, trailing or on its own line, a commented-out dash item included (once [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) lands; today it is written as a key or item holding `#`).
- A value that does not parse keeps the later side's lines, and the earlier side's addition is gone. A `{…}` value over lines under a dash is one.
- A value of the wrong type (anchor, tag, bare scalar, a flow value on the line below its key) counts as empty: its side's entries are gone, and the key itself when both sides read so.
- A side that removes its last `labels` key skips the union: the other side's addition is gone, or the removal is undone. `config` has the same condition (read, not run).
- An alias, tag or block scalar inside an entry is rewritten as a string (`kind: "*k"`).
- A `config` that is not a mapping, or a `config.labels` that is not a list, loses that side's settings. A kind's `values: xy` is split into characters.
- A value YAML refuses can be read short: text after the closing bracket, or a mis-indented block item, is dropped without an error.

## Proposal

As [counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622/063641eb-b5b1-4e38-ae2a-21f9e46b84f1) rules it.

**Cannot be read**, for base, ours and theirs, only where both sides changed `labels`, a comment's `reactions` or a board's `config`:

- it does not parse, text or lines left over included;
- it is not its type (`labels`, `reactions`, `config.labels`, a kind's `values`: a list; `config`: a mapping);
- it holds an anchor, alias, tag or block scalar, unquoted, anywhere.

A key with no value (nothing, `null`, `~`) holds no text: it reads as empty, as an absent key does. The refusal is for these three keys alone: titles, `rel`, `to` and `board_singles` read as today (a raise there is not caught).

**Then**: no union. The later side's lines byte for byte, ties ours (none, if the later side removed the key). The earlier side's key lines, where it has any that differ:

- card or comment: whole in the merge comment, in a fence, as `ask` has it; the merge stops;
- board `config`: in a fence in the body under the merged-from heading; no stop. It is added even when the bodies need no merge, or already hold an earlier heading.

**An absent `labels` or `config` reads as empty**, so the union runs.

**Comments** in a key the merge rewrites stay in the file:

- merged 3-way by their text, as labels are; a repeated text is counted, not collapsed;
- written straight under the key line, the value then in block form, as `label-card.sh` does;
- kept where the key stood when the union leaves no key;
- `reactions` reuses one side's bytes only when they also hold the merged comments;
- no loss line, no stop.

Not: reading new shapes; loss lines for state keys; changing `--quiet`.

## Files

| path | change |
|---|---|
| `skills/merge/scripts/lanework-merge.py` | the strict read for the three keys, absent as empty, the loss, comment keeping |
| `skills/merge/references/rules.md` | amend the unreadable-value line fe2768fd adds and the `reactions` row ("Not a list on a side → later wins"); absent key; comments |
| `docs/scripts/merge.md` | the same, for the user |
| `tests/smoke.sh` | cases in `sec_merge` |
| `README.md` | the `merge` row of § Sizes: `rules.md` is counted there, and `tests/check-sizes.sh` fails on a changed count |

## Verification

Red first, on `merge_doc` and the driver, on throwaway files:

- Every case in the runs, plus a mis-indented item and text after a closing bracket: each label, reaction, kind and comment either side added is in the merged file or in a loss text. Excepted, as state: single-valued kinds, one entry changed on both sides, and a removal.
- Lines left over, the shapes [measured on the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/13f6b7a5-05c2-4eba-82cc-28e924e0317a): a stray line among entries, an entry indented short, a short key inside an entry, a column-0 `- ` among indented entries, a short line in a board's `config`. Each merges with no loss today.
- Cannot be read, each side and base: later lines byte for byte, earlier lines in the loss text, driver exit 1.
- No alias, tag or block scalar is written as a string.
- Board `config`: earlier lines under the heading, with and without an older heading, exit 0, validator passes.
- A commented key, both sides adding, once each for `labels`, `reactions` and `config`: comments kept, exit 0, merging the result again writes the same bytes, validator passes.

Green before and after: files the app wrote, and a quoted `"*x"`, merge to the same bytes. A list with every entry at column 0 still unions.

## Done when

- No case above loses text without a loss text or a board heading.
- `rules.md` and `docs/scripts/merge.md` state the three rules.
- The sections `tests/scope.sh main` names pass.

## Risks

- The driver stops on more merges, with no agent present.
- Comment lines left where a removed key stood read as part of the key above; a later `modified` restamp would drop them.
- Not fixed here, each on its own card: [A merge drops a lane or board title when the body already holds a merged-from heading](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca) and [A file added on both sides keeps only the other side's body: its title, labels and other keys are gone](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cfec8b23-3bd2-4a37-932a-47f07824dd96).
- Same file as [the restamp bytes card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89) and [the `kind: lane` card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd), other functions.

## Open calls

None.

## Recommendation

Build, third on this script: after [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) and [the restamp card for the Python scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711), never beside them, and from main once the five fixes in build have merged (it depends on none; `tests/smoke.sh` only). Sonnet, adversarial review.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be/b51a0680-ab8b-433e-b4ba-de66451a9640) on [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be).
