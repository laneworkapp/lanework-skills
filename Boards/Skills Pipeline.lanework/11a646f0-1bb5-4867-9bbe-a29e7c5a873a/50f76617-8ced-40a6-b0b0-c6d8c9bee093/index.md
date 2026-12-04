---
schema: 1
kind: card
title: "by_kind misses kind:human with no blank, a quoted next key and a second kind key"
order: 7168
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T23:52:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T23:52:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Three loose ends in how a comment's `kind` is read by `by_kind`, none of them hit by an app-written comment.

## What is wrong

- `skills/lanework/scripts/lib.sh` `by_kind`: `kind:human` with no blank after the colon is not read as a kind.
- A quoted or dotted next key on the same flow line is not cut from a bare value.
- With two `kind:` keys in one `by` map the first is taken.
- The header could say the sort is bytewise and that a missing stamp sorts last.

## Proposal

- Decide each shape against what the app reads, fix `by_kind` where they differ, and add the shapes to `tests/smoke.sh` `sec_lint_waiting` and `sec_arm_pass`.

## Verification

- New cases red before, green after; `tests/smoke.sh --only lint_waiting,arm_pass`.

## Source

Notes from the review of [Answer kind read as not the owner's in block-form comment and digit-key shapes, and with Unicode spaces](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb).
