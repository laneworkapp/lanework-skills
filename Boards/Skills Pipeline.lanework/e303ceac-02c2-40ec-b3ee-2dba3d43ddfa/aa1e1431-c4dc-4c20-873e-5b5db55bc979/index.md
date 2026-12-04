---
schema: 1
kind: card
title: "arm-pass and fm_value readers mishandle folded and tabbed titles"
order: 181248
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:55:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T22:36:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card gives the scripts one title reader that joins a folded title and turns tabs into spaces, so `arm-pass.sh`, `lease.sh list` and link text print every title whole on one line.

## What is wrong

`fm_value` in `skills/lanework/scripts/lib.sh` returns the one line after `title:`, so a title folded over two lines is cut to its first line. Its value keeps a tab, and `arm-pass.sh` prints the title as the fifth of seven tab-separated fields, so a tab in a title shifts the author and paths fields one place right. The same one-line read feeds `lease.sh list` (title last, so a tab adds a sixth field and a folded title is cut) and `card_ref` (the link text of a folded title is cut).

Repro, on a throwaway board founded from the pipeline templates, three cards in Shaping (the board validates: `failures 0`):

- `title: "tab<TAB>inside"` → `arm-pass.sh <board> Shaping` prints 8 fields: `arm`, board, id, `Shaping`, `tab`, `inside`, `-`, `-`.
- `title: long text, folded over` with the continuation `  a second line` → 7 fields, title `long text, folded over`.
- `title: "plain title"` → 7 fields, title whole (the control).
- With a lease on the first two: `lease.sh list` prints 6 fields for the tabbed card and `long text, folded over` for the folded one. `card_ref` gives `long text, folded over` and keeps the tab.

## Proposal

- New in `lib.sh`: `fm_title <index.md>`, the title as one line. In the frontmatter it takes the `title:` value and appends every following line that starts with a space or tab (a folded continuation) until the next key or the closing `---`, joined by one space. CRLF and a leading byte-order mark are read, as `fm_value` reads them. The joined text goes through the scalar decoder of [cf082d44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc) (`scalar_text`), then every whitespace run (tab, a decoded line break, a joined line) becomes one space and the ends are trimmed. One `awk` per call, the same cost as `fm_value` today.
- `fm_value` stays the one-line reader for every other key, as [cc107d32](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4) decided: a multi-line reader for every key is a wider change, and no other key the scripts read folds.
- Callers that print a title switch to `fm_title`: `title_of` in `skills/watch/scripts/arm-pass.sh` (lane and card titles), `list` in `skills/lanework/scripts/lease.sh`, `card_ref` in `lib.sh` (keeps only its link-text escaping).
- The whitespace rule is the one [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f) uses in `read-board.sh`, so `arm-pass.sh` and `read-board.sh` print the same title for the same card.

## Overlap

- [cf082d44](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc) (Approved) replaces `strip_quotes` with `scalar_text` in every caller and decodes escapes. Its decoder prints a decoded `\t` or line break as a space, but it is handed `fm_value`'s one line, so a folded title stays cut, and a literal tab inside quotes takes its fast path unchanged (reasoned from its body: not built yet). This card builds on it and does not redo it.
- [dbe6b312](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/dbe6b312-6f1e-40c2-b13e-b96c7b75981f) with [cc107d32](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cc107d32-1a12-4584-88f1-fa72982f91a4) merged in (Active) fixes both faults in `read-board.sh` only, through `heal-board.py`'s parser. Both bodies name `arm-pass.sh` as out of scope and worth its own card: this is that card. `read-board.sh` is not touched here.
- [487cca07](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d) (`deprecated_new`) does not touch titles: no overlap.
- [e7a4f835](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e7a4f835-b5b0-4d53-8518-d0318ad1e43e) (Approved) edits the `row` awk and header of `arm-pass.sh`, other lines of the same file: either order, a rebase at most.

Build order: after cf082d44 (`fm_title` calls `scalar_text`, and both edit the same caller lines) and after dbe6b312 (the cross-check case below compares with its output).

## Files

- `skills/lanework/scripts/lib.sh`: `fm_title`; `card_ref` calls it.
- `skills/watch/scripts/arm-pass.sh`: `title_of` calls it; the header's field list says a title prints on one line with no tab.
- `skills/lanework/scripts/lease.sh`: `list` calls it.
- `tests/smoke.sh`: cases in `sec_arm_pass` and `sec_lease`.

## Verification

- `sec_arm_pass`: a card titled `"tab<TAB>inside"`: its line has exactly 7 fields, title `tab inside`. A folded card: `long text, folded over a second line`. A lane whose title holds a tab: every line in it has 7 fields. A plain title prints unchanged.
- `sec_arm_pass`: the same board through `read-board.sh`: each card's title matches the `arm-pass.sh` title field.
- `sec_lease`: `lease.sh list` on a leased folded card and a leased tabbed card: 5 fields each, the title whole with a space.
- A link from `card_ref` to a folded card carries the whole title.
- The repro rerun on a throwaway board from `mktemp -d`; `tests/smoke.sh` passes.

## Done when

- `arm-pass.sh` prints 7 fields for every card, whatever its title holds.
- `arm-pass.sh`, `lease.sh list` and `card_ref` print a folded title whole, on one line.
- The smoke cases above pass.

## Not covered

- Lane lookup (`lane_by_title`) and the `Q<n>:`/`T<n>:` prefix scans (`next_cite`, `file-question.sh`, `file-ticket.sh`, `deps.sh`, `resolve-ticket.sh`) stay on the one-line read: a prefix is on the first line, and the app writes lane titles on one line.
- A block-scalar title (`title: >-`): the board validator refuses it as outside its dialect, so no valid board carries one.

## Risks

- Two spaces in a title now print as one in these listings. `read-board.sh` does the same after dbe6b312, so the listings agree.
- A continuation line is any indented line before the next key. The validator's dialect has no other indented line under a one-line `title:`.

## Recommendation

Build, after cf082d44 and dbe6b312: one reader in the shared file closes the two faults the read-board rewrite left in every other listing.
