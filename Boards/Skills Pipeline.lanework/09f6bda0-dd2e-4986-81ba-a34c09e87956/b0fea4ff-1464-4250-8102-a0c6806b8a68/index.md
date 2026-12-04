---
schema: 1
kind: card
title: "The heal dry run misstates where the actor sentence goes above markup"
order: 1024
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:59:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:29:25Z
---
This card makes the heal dry run say where the actor sentence will really go when a lane body opens with markup.

## What is wrong

When a customised lane body opens with markup (a heading, list, quote, fence, table, tag or numbered item), `insert_after_first_sentence` puts the actor sentence above it as its own paragraph, as `skills/heal/references/descriptors.md` says. The dry-run line still says `after its first sentence`. The owner approves the heal from that line, so it is wrong at the one step where they decide.

## Repro

On a pipeline board founded under `mktemp -d`, the Issues body is `- builds happen here` / `- one at a time`. The dry run prints `lane Issues: insert-actor customised: add "It waits here until the owner moves it on." after its first sentence`. `--apply` writes the sentence above the list, then a blank line.

## Proposal

A helper, `opens_with_markup(body)` (`NOT_PROSE` on the body with leading blanks taken off), decides both things. `insert_after_first_sentence` uses it to choose where the sentence goes. `find_changes` uses it to choose the wording: `customised: add "<sentence>" above the body, as its own paragraph (it opens with markup)`, or the current `... after its first sentence`. The detail text is not part of the digest, so a digest from an earlier dry run still matches.

## Files

- `skills/heal/scripts/heal-descriptors.py`: the new helper, used in `insert_after_first_sentence` and in the `insert-actor` detail in `find_changes`.
- `tests/smoke.sh`: the dry-run assertions below.

## Verification

- In the round-2 case (`Heal Markup`: Ideas opens with a heading, Issues with a list, Tasks with a quote), run the dry run before `--apply` and assert three lines of the form `^lane <title>: insert-actor .* above the body`, and no `after its first sentence`.
- In the round-1 case, assert that the Tasks line (a prose body) still ends `after its first sentence`.
- `tests/smoke.sh` passes.

## Done when

- The dry run on a lane body that opens with a list says `above the body`, and on a prose body it says `after its first sentence`.
- The applied text is unchanged for both: the existing round-1 and round-2 cases pass unedited.

## Risks

None beyond wording. Nothing that parses the line depends on the old text: smoke greps only the `insert-actor` code.

## Recommendation

Build, in the same pass as [534b76df](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676): both are small edits to `find_changes` in the same script with the same smoke section.
