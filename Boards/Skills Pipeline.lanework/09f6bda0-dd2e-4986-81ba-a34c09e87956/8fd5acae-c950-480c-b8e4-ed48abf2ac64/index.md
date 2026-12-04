---
schema: 1
kind: card
title: "An answer stamped with a capitalised kind is not seen as the owner's"
order: 12288
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}, {text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T01:00:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:30:10Z
---
This card makes the watch and the waiting-clear lint read a comment's `kind` as the app does, ignoring case and surrounding blanks, so an answer stamped `Human` counts as the owner's.

## What is wrong

The app's human test (`IntegrityRules.isHuman`) trims spaces and tabs from `created.by.kind` and lowercases it, so an answer stamped `kind: "Human"` clears `waiting`. `skills/watch/scripts/arm-pass.sh` matches lowercase `human` only, and `skills/work/scripts/lint-waiting-clears.sh` takes the letters after `kind:` as written, so `Human` reads as "other". The watch never responds to that answer and the lint reports the app's clear as unexplained. The app writes lowercase itself, so this needs a hand-written or third-party stamp.

Repro: an ask, then an answer `in-reply-to` it with `kind: "Human"`, and `waiting` removed. `arm-pass.sh` prints `unmarked` for the card and no `comment` line; `lint-waiting-clears.sh` prints `NO-QUOTE <card> <ask>`, exit 1. The same with `" human "` and `HUMAN`. With lowercase `human`, `arm-pass.sh` prints `comment` and the lint is silent.

## Proposal

Read the `kind` value once, then compare it trimmed of spaces and tabs and lowercased:

- `arm-pass.sh`: in `row()`, extract `kind` from the `created` block (quoted or bare, as `name` already is), trim, `tolower`, and test `== "human"` for the owner. A `by` with no `kind` stays agent, as now.
- `lint-waiting-clears.sh`: allow blanks after the opening quote, `tolower` the value, then the existing `agent` / `human` / other split.

The agent tests are left as they are in `arm-pass.sh`; the lint's `tolower` also reads `Agent` as an agent, which only widens what counts as an ask. Nothing in the app is read differently.

## Files

- `skills/watch/scripts/arm-pass.sh`: the `who` test in `row()`; the header's "Owner =" line says case and blanks are ignored.
- `skills/work/scripts/lint-waiting-clears.sh`: the `kind` match in `comment_row()`; the header's "human =" line likewise.
- `tests/smoke.sh`: the cases below.

## Verification

- Smoke: one ask with `waiting` removed and an answer `in-reply-to` it, run three times with `kind: "Human"`, `kind: " human "` and `kind: HUMAN`. Each time `arm-pass.sh` prints `comment` and no `unmarked` line, and `lint-waiting-clears.sh` lists nothing, exit 0. With `kind: robot`, both still report the card.
- The existing smoke case that keeps `arm-pass.sh` and the lint naming the same cards still passes.
- Done while shaping, on a patched copy of both scripts: `"Human"`, `" human "` and `HUMAN` gave `comment` and a silent lint; `agent` and `robot` gave `unmarked` and `NO-QUOTE`, the same as before.

## Done when

Both scripts read `kind` as the app does: case and surrounding spaces and tabs ignored. The smoke cases above pass.

## Risks

Low. Only a stamp that differs from lowercase `human` reads differently, and the app already reads it as human. `settle-question.sh` and `lint-leases.sh` test for `agent` in lowercase only, which the app does not read in a case-free way either; left alone.

## Recommendation

Build: two one-line changes with a clear app reference, no overlap with the other cards.
