---
schema: 1
kind: card
title: "A heal drops or rewrites frontmatter it cannot read"
order: 14336
labels:
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:22:54Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:11:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A heal that cannot read a frontmatter value rightly leaves what it cannot read as written and says so, instead of rewriting the file from a partial or wrong reading.

## What is wrong

Both healers (`heal-board.py` at heal v10, this board's healer at v11) rewrite values from a reading that skipped lines or took them for something else. Measured on throwaway boards from `main`: both give the same repair lines and files, exit 0, with no skip line, and no record for the unread line itself. A record is posted when the same H13 repair also replaces a stamp the card wrote (`text: "Label"`), and it quotes the `labels` lines.

**Lines not read.** The board validator fails each file as `unparseable-yaml` before the heal and passes it after.

| in the file | rule | after `--apply` |
|---|---|---|
| `labels`: an entry indented short, a stray line among entries, a short key in a block or nested map, a `- ` at column 0, a tab before a `- ` | H09, H13 | the entries or subkeys from that line on are gone |
| `icon` with a short `color`, beside `iconColor: blue` | H03 | the dropped `red` becomes `blue` |
| `waiting`, an unknown key, a lane's `filter`, the board's `config`, with a short line | H17 | `comment`, a subkey, a clause or a setting is gone |
| a block `created` stamp with a short `by` | H17 | the stamp has no `by`, which reads as the owner |

**Lines read wrongly**, the widening from [counsel's record on the labels-write card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4/439ac116-9d90-4183-a647-ec8c658084fb), confirmed on a board with a validator. The validator fails each before and passes it after.

| in the file | the app's YAML reader | the heal writes (H13, H03) |
|---|---|---|
| a key twice in one entry, block or flow | refused (by reading the app's loader) | the last value; the first is gone |
| a key line indented long | refused | `"a rank: 3"` |
| a block scalar, an anchor, an alias, a tag | reads `long name`, `foo` (libyaml probe) | `">- long name"`, `"&a foo"`, `"*a"`, `"!!str foo"` |
| `glyph: >-` in an `icon` | reads `star` | `">- star"` |

Repro, from the repo root:

```sh
T="$(mktemp -d)"; B="$T/R.lanework"; L="$B/11111111-1111-4111-8111-111111111111"; C="$L/22222222-2222-4222-8222-222222222222"; mkdir -p "$C"
printf -- '---\nschema: 1\nkind: board\ntitle: R\n---\n' > "$B/index.md"
printf -- '---\ntitle: L\norder: 1024\n---\n' > "$L/index.md"
printf -- '---\ntitle: t\nlabels:\n  - {text: a}\n  junk here\n  - {text: b}\n---\n' > "$C/index.md"
python3 skills/lanework/scripts/heal-board.py "$B" --apply --name x --model m   # exit 0
cat "$C/index.md"   # `junk here` and `b` are gone
```

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/05877662-f6e9-4e87-9ce9-190bb5ada94a), widened to misread lines. Three parts.

**Part 1, now: the wording guard.** `writes.md` § Healing gains: a file the validator fails as `unparseable-yaml` is fixed by hand, and passes, before any `--apply`, by either copy, a bad title included. The heal can rewrite such a file from part of it, and it then validates. The `When` line stops sending these files to the heal first. A board with no `.schema/` borrows a validator (`founding.md` § Validate).

**Part 2: the app's healer**, a card on the app's board.

Before any rule changes a file, every key's read is tested, each occurrence of a repeated top-level key included.

| the read | result |
|---|---|
| ends before the key's last line, inside a `- ` entry included, or yields a second key | whole file left |
| a key twice in one mapping inside the value | whole file left |
| an unquoted value inside a collection that holds `: `, ends in `:`, or starts with `%`, `@` or a backtick, an `a: b` item of a flow list aside | whole file left |
| a value inside a collection that starts with `\|`, `>`, `&`, `*` or `!`, or an item written `a: b` inside a flow list (`tags: [a: b, c]`) | that key left |

- **Whole file left**: nothing written, no record, no repair line, one `skip` line naming the file and the fault.
- **That key left**: no rule rewrites it or moves a value into it, one `skip` line names it where a rule would have, and the rest heals. These are valid YAML the app reads (a flow list's `a: b` item is a one-pair mapping, by libyaml probe, which the reader takes as the text `a: b`), so refusing the file would refuse a file the app loads. H17 already leaves such a key.
- **A top-level one-line value is never tested.** The heal takes the whole line and writes it back unchanged, so nothing is lost (`project: Fix: it`), and H01 repairs exactly this shape in a `title`.
- **A read that raises is handled as today.** Its key is not rewritten, and a rule that needs it skips the file. Refusing the file for it would also refuse a flow value wrapped at column 0, which the validator passes.
- **A lane left whole** counts for H20 as a lane that does not parse does today.
- **Reads across files are unchanged**, the board's `config` included, so cards heal as today. Reading an unread `config` as empty would re-stamp cards against the built-in definitions instead (measured with a prototype).
- No re-indent, no guessed value, no record before a rewrite.

**Part 3: the port** in `heal-board.py`, after the app, with the app's skip wording byte for byte. It starts when this board's healer states a heal version above 11 and, on the repro's card, prints a skip and no repair line. On `main` the whole-file tests fit one check inside `heal_file`'s `try` that raises `ParseError`: the existing handler then drops the H01 note and counts a lane unreadable. `block`, `Doc.get` and `Doc.last` stay as they are unless the app's change moves them.

- **Order.** After [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (`fix-heal-bom`): same script, stamp and smoke section. Beside [the labels comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7), [the other-values card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) and [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc): in the order of the heal versions that carry them, and one fixer where one version carries several.
- **Part 1** waits on no app work. It edits the same section, page and size table as `fix-heal-bom`, so it branches after that lands or joins its landing branch. `fix-label-read`, `fix-restamp`, `fix-side-note` and `fix-utf8` do not change what either part does.
- **Not here**, each fixed outside `heal-board.py`: script writes (`compact_fm`) lose unread lines on [the script-write drop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7), and the merge driver on [the merge loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622).

## Files

| part | path | change |
|---|---|---|
| 1 | `skills/lanework/references/writes.md` | § Healing: the guard, and the `When` line |
| 1 | `docs/scripts/lanework.md` | § `heal-board.py`: the same, in the introduction |
| 1 | `docs/skills/lanework.md` | the board repair paragraph says the same |
| 1 | `README.md` | § Sizes counts for `writes.md` |
| 3 | `skills/lanework/scripts/heal-board.py` | the tests, the skips, `HEAL_VERSION`, the docstring |
| 3 | `skills/lanework/references/writes.md` | § Healing: what is left and why. A `skip` on the board's own `index.md` → no `--apply` of H13 or H14 until that file is fixed: its definitions were read short. The guard then narrows to boards whose healer is older |
| 3 | `docs/scripts/lanework.md` | the `skip` reasons |
| 3 | `README.md`, `CLAUDE.md` | sizes; the heal stamp |
| 3 | `tests/smoke.sh` | the cases below, in `sec_heal_board` |

## Verification

**Part 1**: read through against § Healing and the three pages. `tests/check-refs.sh`, `tests/check-sizes.sh` and the sections `tests/scope.sh main` names pass.

**Part 3**, `heal_pair` cases beside the board's healer. Each of the first four fails before the change.

- Each shape in both tables that leaves the whole file, plus a lane in a stack over 12 and a marked file (H21): the dry run prints a skip and no repair line for the file; after `--apply` it is byte for byte as written, no record is posted, and the validator fails it as before.
- Block scalar, anchor, alias and tag in `labels`, and a block scalar in `icon`: the key's lines are unchanged, a skip names the key, other keys of the file still heal.
- A flow list with an `a: b` item over two lines (`tags: [a: b,` then `c]`), which H17 writes today as `["a: b", "c"]`: the key's lines are unchanged, a skip names the key, the rest heals.
- A root `priority:` on a card whose `labels` is left: it is not moved.
- Healed as today (pass before and after): block lists at 2 and 4 spaces and at column 0, block-map entries, comment and blank lines inside a value, a flow value over several lines, quoted text holding `: ` or starting with `>`, `a:b`, a plain text wrapped over two lines, `project: Fix: it`, a block scalar under a key no rule would rewrite (no skip line).
- An unparseable board `index.md`: unchanged, and its cards heal as before the change.
- Existing heal cases unchanged. The full `tests/smoke.sh` passes with no side-by-side skip note.

## Done when

- Part 1: § Healing and both docs pages say to fix `unparseable-yaml` by hand before `--apply`.
- The repro exits 0 with a skip line and the card byte for byte as written.
- No shape in either table is rewritten from its misread value, by either healer.
- Port and board healer agree on the cases above, and the `CLAUDE.md` stamp matches `HEAL_VERSION`.

## Risks

- Until part 2 ships, both healers still lose this text. Part 1 is a rule an agent follows: the dry run gives no hint.
- Part 1 turns H01's repair of an unquoted title, on a file the validator fails, into a hand fix until part 3.
- **Cards still follow a partly read board file.** With one definition line indented short in `config`, H13 re-stamps a card without that definition's icon, today and under the proposal. A record keeps it, and § Healing already holds an H13 `--apply` for the owner.
- **Still consumed and altered**: a title continuation line is folded into the title (H01), text kept. Other shapes the tests do not name may remain.
- A key whose read raises, such as `- b` inside a block map no rule reads, leaves the file failing the validator while its other keys heal.
- No false refusal found: prototypes of the unread-line tests flagged 0 of 2792 `index.md` files under `Boards/`, `tests/` and `skills/`, the misread tests 0 of 2842.
- The app's built-in heal parses the whole frontmatter and leaves a file that does not parse (read in its source, not run), so the app-side change is to its script healer.
- [The label-card drop](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) and [the labels-write card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4) test the same faults in `union_labels` and do not wait on this. The labels-write card refuses a block scalar there, where this card leaves the key.
- [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) moves § Healing; whichever lands second rebases.

## Open calls

- ~~**Order against the app.** A (recommended): the app's healer first; part 3 waits until this board's healer states a later heal version and skips such a file. B: port ahead in `heal-board.py` now. It reaches only boards with no healer of their own or an older one, and differs from the app's healer at the same heal version until the app catches up. The body is written for A. Part 1 lands under either.~~ **ruled 2026-12-05: A, the app first; part 3 waits for a board healer that skips such a file.**

## Recommendation

Build: a heal deletes or rewrites text it did not read and leaves a file that validates, so nothing shows the loss (part 1: haiku, standard review; part 3: sonnet, adversarial review).

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba/bfedaf2b-a3e5-4487-a384-6ccb79513d06) on [the label-card drop](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba).
