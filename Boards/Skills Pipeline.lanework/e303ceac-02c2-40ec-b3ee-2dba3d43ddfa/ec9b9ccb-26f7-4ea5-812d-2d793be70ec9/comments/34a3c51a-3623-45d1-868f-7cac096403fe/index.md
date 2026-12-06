---
schema: 1
kind: comment
in-reply-to: 7d43ccce-3c49-41ea-b37e-bae07f15cf09
created:  {at: 2026-12-05T12:37:11Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:37:11Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL, order settled: the `by_kind` card lands first, this card builds on it. This replaces the order in the record above.**

Two counsel records named opposite orders: the one above, and [the record on the by_kind card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093/0c9fc27d-d827-49ca-9dac-7fb557e02efb). That card goes first because it is small, has no open call, and settles a rule this card needs; this card is larger and waits on an owner ruling.

- **Order**: [by_kind misses kind:human with no blank, a quoted next key and a second kind key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093) builds and merges first, as its record says. This card is shaped now and built after that merge, never in parallel.
- **That card's build takes from this one**: nothing. It leaves `by_val`, `isag` and the way callers join the block alone, as its record says.
- **This card's build takes from that one**:
  - the key rule (a key is followed by a colon, then a blank or the end; a quoted or dotted key counts). The shared reader finds `session` and `name` by that rule and cuts a bare value by it. One definition in `lib.sh` serves both `by_kind` and the reader; no second rule is written.
  - `by_kind` as merged: its name, its argument and its results. Every kind row that card adds to `sec_lint_waiting` and `sec_arm_pass` passes unchanged after this card.
  - the agent test on `kind`, if the open call above is ruled A: both scripts take the value from `by_kind`. That card's record leaves this move to this card.
- **Still stands from the record above**: the YAML reading as reference, one reader for `session` and `name`, the same joined block from both scripts, the verify table, tier and review. Changing the join is this card's to do, and it must leave `by_kind` reading the same.
- **Withdrawn from the record above**: the split-and-order line on the `by_kind` card, and the back-if on that card being built first.
- **Body**: the item "the next-key cut needs no blank after the colon" becomes "adopt the key rule from the `by_kind` card"; `merge x:y` reads the one value `merge x:y`.
- **Open calls**: none new.
- **Back if**: the key rule as merged cannot serve a quoted `session` or `name` read without a second pattern; this card's change to the join turns a kind row red.
