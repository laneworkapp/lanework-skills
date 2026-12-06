---
schema: 1
kind: card
title: "Script writes put a wrong key into a file where a value holds a comment over several lines"
order: 33792
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T22:33:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:09:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T09:39:34Z
---
No script write puts a wrong key or item into a file because a value holds a comment: compaction leaves such a value as written, and the reads that feed a write take the comments out.

## What is wrong

The reader in `heal-board.py` joins a value's lines before it parses them, and its flow parser has no comments. Every script loads it through `lib.sh`. Measured on throwaway boards on `main`:

| script step | value in the file | result |
|---|---|---|
| compaction | `icon: {glyph: star, # why`, then `tint: x}` | key `# why tint`; the board validator passes it |
| compaction | the same comment inside `created` | key `# why by`; the stamp loses its `by` |
| compaction | `{a: 1,#c` then `b: 2}`, or `{#c` then `a: 2}` | key `#c b`, `#c a` |
| compaction | `{"glyph":#why`, then `star}` | `glyph` is `#why star` |
| compaction | a block list or map with `a # why` and a deeper `b` under it | written as `a` alone; `b` is gone |
| compaction | `- a # why` then `- b` | the comment is dropped without a word |
| lane default | `labels: [real, # why` then `b]` | files a label named `# why b` |
| lane default | `[a # why` then `b]` | files a label named `a # why b` |
| lane default | a comment inside `card-defaults`, ahead of `labels` | no default is applied, exit 0 |
| board `config` | `{type: sk, # why` then `text: Skill}` | the stamp's kind has no `text` |
| board `config` | `closed: true, # why` then `values: […]` | a value outside the closed kind is accepted under `--label` |
| `label-card.sh`, board with no validator | `labels: [a # why` then `b]` | writes `"a b"` |

- Compaction is `compact_fm`. `lease.sh` runs it on the whole card at every stake, renew and release. It was run here directly; `lease.sh` itself was not.
- `label-card.sh` reads a commented card `labels` rightly today (`uncomment` in `union_labels`), but only where a blank or the line start precedes the `#`.
- The app's reading (libyaml 0.2.1 through Ruby): a `#` also opens a comment straight after `{`, `[`, `,`, `]`, `}`, a closing quote, and the `:` after a quoted key. `a#c` inside a plain value, and `key:#c`, are not comments. The app refuses `[a # why` then `b]`.

## Proposal

All in `lib.sh`; `heal-board.py` is untouched.

1. **One comment rule, one copy.** `uncomment` leaves `union_labels` and becomes one piece of Python source held in `lib.sh`, run by `compact_fm`, `union_labels` and `union_lane_defaults`.
   - A `#` opens a comment at the line start, after a blank or tab, straight after `{`, `[` or `,` inside a flow value, and straight after a flow value's `]`, `}`, closing quote or quoted key's `:`. A closing quote or bracket of a value outside a flow collection counts too.
   - The last two places go past the [counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1/4655dc8d-4ad0-46cb-9fbf-71ee7c79a873), for its own reason: `{"glyph":#why` writes a wrong value today, and the app reads all of them as comments.
   - The lines under a `|` or `>` are text: no comment is read there, and none cuts them short.
2. **Compaction guard.** `compact_fm` hides a key from `heal_layout` when any of its lines holds a comment, by setting that span's name aside (every span of a key written twice). The one exception: a comment on the key's own first line that `key_comment` carries. A quote still open at the end of the value counts as a comment: any doubt leaves the key.
3. **Reads that feed a write** go through one shared read that takes the comments out: the card's `labels` (today), a lane's `card-defaults` (both the plain and the typed read), and the board's `config`. `union_labels` builds its kind definitions from that same `config` (`hb.normalize_definition` on its `labels`), not through `hb.config_labels`, which opens the file again.
4. **A comment that cuts a value short** makes the shared read raise `hb.ParseError`, so the existing handlers refuse: exit 1, nothing written.
   - Cut short: a comment, trailing or on its own line, falls inside a value and the next content follows with no separator between. In a flow value: the text before the comment does not end in `{`, `[`, `,` or `:`, and the next content does not start with `,`, `]` or `}`. A next `:` is cut short too: the app refuses `{a #c` then `: 1}`, quoted key or not. In a block value: an unquoted value, and the next content line is indented deeper than the key or dash that holds it.
   - Card `labels`: the raise sits inside the guard that [the label-card read errors card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) adds, so the line names the card.
5. **The carried key-line comment keeps a blank before it.** `union_labels` appends it as written. With the wider rule, `labels: [{text: a,#why` would be written back as `labels:#why`, which is not a comment (measured on a copy: the staged card fails the validator). It adds one space where there was none.

Not here: the reader itself and `{a: b: c}` ([the heal-side card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc)); the merge reader ([its card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be)).

## Script paths through this reader

| path | reached by | kind | after this card |
|---|---|---|---|
| `compact_fm`, existing card | `lease.sh` (stake, renew, release, a check's renewal, the timer); `claim-ticket.sh` and `start-card.sh` through the stake | write | guarded |
| `compact_fm`, new file | `file-card.sh`, `file-ticket.sh`, `file-question.sh`, `file-record.sh`; `found-board.sh` and the two founding scripts that call it | write | guarded |
| `union_labels`, card `labels` | `label-card.sh` | write | comments out already; wider rule and refusal |
| `union_labels`, board `config` | `label-card.sh`, `file-card.sh --label`, every lane default | write | comments out |
| `union_lane_defaults`, lane `card-defaults` | `file-card.sh`, `file-ticket.sh`, `file-question.sh`, `file-record.sh` | write | comments out |
| `priorities_of`, `priority_of`, card `labels` | `read-board.sh`, `arm-pass.sh` | print | unchanged: a commented priority prints as `High # why`, or not at all |
| `read-board.sh`: title, `cite-as`, `order`, board `id` | itself | print | unchanged: a two-line `cite-as` list prints with its `# why` |

No other script loads the reader. The merge driver, `heal-descriptors.py` and the awk readers have their own.

## Files

- `skills/lanework/scripts/lib.sh`: the shared `uncomment`, read and cut-short check; `compact_fm`, `union_labels`, `union_lane_defaults`, and their comment blocks.
- `docs/scripts/lanework.md`: the `compact_fm`, `union_labels` and `union_lane_defaults` rows say what a comment does.
- `docs/scripts/work.md`, `docs/scripts/plan.md`, `docs/scripts/discovery.md` and the headers of `label-card.sh`, `file-card.sh`, `file-ticket.sh`, `file-question.sh`, `file-record.sh`: the exit-1 causes gain a value a comment cuts short.
- `tests/smoke.sh`: the cases below.

## Verification

Each case fails before the change unless marked.

- `lease.sh stake`, `renew` and `release` on a card whose `icon` holds a comment over two lines: `icon` byte for byte as written, the lease landed.
- The same with the comment inside `created`, with `{a: 1,#c` then `b: 2}`, and with `{"glyph":#why` then `star}`.
- A block list with a comment trailing an item: the comment is still there after a stake.
- A card whose `tags` is a block list with `- a # why` and a deeper `b` under it: `tags` is byte for byte as written after a stake. Today the write drops `b`.
- `file-card.sh` into a lane with a commented `card-defaults.labels` list: the real labels only. One more filing script (`file-ticket.sh`) covers the shared call.
- A lane `card-defaults: {a: 1, # why` then `labels: [real]}`: the card gets `real`.
- `file-card.sh --label` of a kind whose `config.labels` entry holds `# why` before `text`: the card's stamp has the kind's `type` and `text`.
- A closed kind with `# why` before `values`: a value outside it exits 1.
- A lane default written `labels: # note` above a block list: its labels are filed, with no refusal (passes before and after).
- `[a # why` then `b]`, and the block form `- a # why` with a deeper `b`, in a lane default: exit 1, nothing written.
- `label-card.sh` on a card with `[a # why` then `b]`, on a board with no `.schema`: exit 1, nothing written. With the validator it refuses already (passes before and after).
- `label-card.sh` on `labels: [{text: a, kind: {type: text}}]#why`: the comment is still in the file, after a blank, and the validator passes.
- A `#` inside quotes or inside a word (`a#b`), and a quoted value over two lines holding ` #`: compacted as today (passes before and after).
- A comment on the key's own line above a block: compacted and carried (passes before and after).
- A `|` value holding ` #` with a line after it, inside a `config.labels` entry: filing is not refused (passes before and after).
- `- text: a # why` then `kind: …` on the next line: read as two keys, no refusal (passes before and after).
- `label-card.sh` on a commented `labels` value still ends right (passes before and after).
- `heal-board.py` unchanged against `main`; `bash -n`; the full `tests/smoke.sh` (`lib.sh` is a `full` row).

## Done when

- Every case above passes.
- `uncomment` is defined once.
- No path marked write in the table reads or compacts a commented value without the rule.
- The docs rows and headers say it.

## Risks

- The guard does not bind a heal. Until the heal-side card lands, a heal on the same card still reads the value wrongly.
- A commented value stays uncompacted, so a heal may go on proposing H17 for it.
- A filing that succeeds today exits 1 when the lane default or the board `config` it reads is cut short.
- The cut-short test is new logic over a reader that has none. The refusal must not turn away a value the app reads; the passing cases on `|`, `- text: a # why` and `labels: # note`, and the review, hold that.
- Depends on [the label-card read errors card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) merging first: its change is not in `lib.sh` on `main` yet.
- [The restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) edits `lib.sh` and `lease.sh` elsewhere: a rebase. [The heal v11 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) changes `Doc` in `heal-board.py`, which this calls: re-run the cases after it. The other fixes in flight need nothing.
- Same functions, never built in parallel: [the dropped labels line](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) and [file-card and UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8).

## Open calls

None.

## Recommendation

Build, one worker, sonnet, adversarial review: every script sources `lib.sh`, and a wrong reading is written into files. It lands after the label-card read errors card and before the heal-side card.

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc/5c242f74-4452-4e22-94ef-16cd0f2a1a60) of [the heal-side card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc).
