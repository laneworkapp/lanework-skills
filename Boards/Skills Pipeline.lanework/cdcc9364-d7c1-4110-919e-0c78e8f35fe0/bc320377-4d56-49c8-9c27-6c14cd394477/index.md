---
schema: 1
kind: card
title: "Small leftovers from the fix reviews"
order: 17408
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T17:10:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Small leftovers from the fix reviews, each a line or two.

## What this is

- `migrate-asks.py`: a comment calls U+AA7B and U+AA7D Cham; they are Myanmar.
- `docs/scripts/lanework.md`: the `fm_title` row does not state the shared line and key rule, and the awk-fragment list omits `FM_KEY_AWK`.
- `tests/smoke.sh`: one `sec_arm_pass` line still ends an awk early under `pipefail`, which can stop a run silently under load. The live-lock case's `kill -0` also passes for an exited, unreaped process.
- The retired-key merge bound's accepted limit is wider than its card says: the count is per document and key, not per entry.

## Source

Notes from the reviews of [Migrate joins 31 spacing marks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0), [the shell readers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2), [the live-lock case](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48) and [the retired-key merge](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7).
