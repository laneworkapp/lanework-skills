---
schema: 1
kind: card
title: "heal-board reads through a byte-order mark where the app's healer does not"
order: 14336
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:44Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:44Z
---
## What is wrong

The port strips a leading BOM when it reads any file, including the reads it makes across files (`config_of`, `used_root_kinds`). The app's script reads a BOM file as having no frontmatter. So the port skips healing the marked file but lets its contents drive repairs to other files, and the two healers write different bytes. The port's docstring covers this for label definitions and stack settings; the first repro is outside that.

Also, a wording fault in the same script: `--apply` without `--model` says `the restamp names who healed`, while a heal never restamps. The app says `the record names who healed`.

## Repro

1. The app fixture H06 `priority-added-to-a-block-config-with-one-line-labels` with a BOM on the card: the app prints H17 on the board file, the port prints H06 `config.labels gains 'priority'`, and the board `index.md` differs after `--apply`.
2. H13 `restamp-keeps-extras-at-three-levels` with a BOM on the board `index.md`: the app applies H17 to card 2, the port H13, with different bytes.

## Files

- `skills/lanework/scripts/heal-board.py:140-143`, `:543`, `:1823`, `:1836`, `:1991`
- App side: `Schema/1/bin/lanework-heal.py:515`, `:1928`

## Done when

Either the port matches the app's script on both repros, or the difference is ruled deliberate and stated in the docstring with the app's Swift heal checked for the same behaviour (not traced yet). The error text says `record`. Open call for the owner: which of the two.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
