---
schema: 1
kind: card
title: "arm-pass reads the wrong session from a block-form by map, so it disagrees with lint-leases on a merge comment"
order: 185344
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:56:40Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:53:15Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`arm-pass.sh` reads the same `created.by` values from a block-form map as `lint-leases.sh` does, so the two agree on a merge comment and on an app comment whatever the key order.

## What is wrong

`row()` in `skills/watch/scripts/arm-pass.sh` joins a comment's frontmatter lines into one string with spaces and reads `session` and `name` with a pattern whose bare branch (`[^,}|]*`) runs to the next comma or brace. A flow map ends there; a block-form `by` map has no brace, so the value runs on into the next key. `lint-leases.sh` joins with a newline and stops each value at it, so it reads the right value. Measured by running `row()` on throwaway comment files (the function sourced from the script, `created.by` as a block map):

```text
session: merge, then model: x   -> session read merge     model: x    (not the exception; prints unstaked)
session: "merge", then model: x -> session read merge"     model: x   (the quoted branch loses to the longer bare one)
name: healer, then kind, session: app -> session read "app"             (healer not recognised; a healer comment reads as work)
kind, then name: healer, session: app -> session cleared               (correct)
```

So the fault is wider than the merge comment: it also hits the `name` read for `board`, `healer` and `shortcuts` whenever `name` is not the last key before `session`. A real session read this way is also wrong, but harmless (the card still counts as worked).

No current writer produces a block-form `by`: the merge script and the app write flow form. The guide says other layouts read, and a comment an agent writes by hand can be block form; `lint-leases.sh` and the app read it, `arm-pass.sh` does not.

## Proposal

- Make `row()` read each of `session` and `name` as one value: a quoted value ends at its closing quote; a bare value ends at a comma, a closing brace, or whitespace followed by another `key:`. The same cut `row()` already uses for `kind` (`sub(/[ \t]+[A-Za-z_-]+:.*/, ...)`) is the model. Decide quoted-first, so the longest-match rule of awk cannot let the bare branch swallow a quoted value.
- No other behaviour changes: flow form reads exactly as now.

## Files

- `skills/watch/scripts/arm-pass.sh`: the session and name reads in `row()`; the header's note on how a comment's `by` is read, if it states the flow form only.
- `tests/smoke.sh`: `sec_arm_pass` and `sec_lint_leases`, a block-form comment writer beside `acom` and `llby`, and cards for: a block-form merge comment (`session` before `model`, bare and quoted), a block-form `name: healer` before `kind`, and the same shape with a real session. Shared with [96714531](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471); one build does both.

## Verification

Throwaway board (`found-board.sh` pipeline fixture, as the sections build it), an Active card with no lease per case:

- Before the fix: `arm-pass.sh` prints `unstaked` for the block-form merge comment and the block-form healer comment, and `lint-leases.sh` prints no `worked without a lease` line for either (the disagreement).
- After the fix: neither script flags them; the same shapes with a real session (`S1`) flag in both and name the comment.
- Flow-form cases already in both sections are unchanged and pass. `tests/smoke.sh --only arm_pass,lint_leases`, `bash -n` on the script.

## Done when

- `arm-pass.sh` and `lint-leases.sh` give the same verdict on every block-form ordering of `kind`, `name`, `model` and `session` the new cards cover, bare and quoted.
- The block-form merge and healer comments are no work in both; a block-form real session still is, in both.

## Risks

- The value is low while every writer uses flow form. The change is a few characters in two awk reads and a case each; build only inside [96714531](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471), not alone.
- A bare session containing a word followed by a colon (`fix: a`) now ends early; a session id is a uuid or a quoted name, so none is expected, and flow form already stops at a comma.

## Recommendation

Fold into [96714531](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/96714531-392f-4305-a263-9cd7f42b1471): the same two smoke blocks and one fixer; the cases there show this fix flipping from red to green.

## Source

A note from the review of [arm-pass warns `unstaked` for a card that carries a merge comment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e7a4f835-b5b0-4d53-8518-d0318ad1e43e).
