---
schema: 1
kind: card
title: "Scripts disagree on which lane a title names"
order: 35840
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-06T01:57:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:03:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:33:46Z
---
One lane can be found by one script and missed by another, because each reads and compares lane titles its own way.

## Reproduce

On a throwaway pipeline board at `8197922a`, write the `Active` lane's title several ways and put in it a card with an agent comment carrying a session.

- `Active # build`: `move-card.sh` and `arm-pass.sh` see the lane, `lint-leases.sh` does not.
- `"Active "`: `arm-pass.sh` sees it, `move-card.sh` and `lint-leases.sh` do not.
- `"Active"`: `move-card.sh` and `arm-pass.sh` see it, `lint-leases.sh` does not.
- `active`: only `heal-descriptors.py` takes it for `Active`.
- No `kind: lane` line, which the guide allows: `move-card.sh` and `lint-leases.sh` miss the lane, `arm-pass.sh` does not.

## What follows

- An `Approved` lane written `approved`, or with no `kind` line, drops the `start-card.sh` gate: a card in Ideas starts.
- `arm-pass.sh` skips `Done` and `done`, and sweeps `DONE`.
- `resolve-ticket.sh --to out-of-scope` matches source lanes inside one space-joined string: a ticket in a lane titled `Blocked Working` passes.

## Where

`lib.sh` `lane_by_title`, `lint-leases.sh`, `arm-pass.sh`, `heal-descriptors.py`, `move-card.sh` `find_card`, `resolve-ticket.sh`.

Key spellings in `heal-descriptors.py` are [their own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3) and are not part of this one. The lane lookup limit was left open by [the folded titles card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979).

Source: [the inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa), section G of its table.
