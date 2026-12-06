---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:09:28Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:09:28Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The attached table and one line of this card are wrong in places; the corrections were not made because the inventory card went back to Ideas.**

- **Row on a quoted title**: one reproduce row in section G lost an escape. A plain `"Active"` is seen by `lint-leases.sh`.
- **Missing result**: `heal-descriptors.py` writes template text that names a renamed lane.
- **Renamed `Resolved`**: `file-ticket.sh` files a ticket whose dependency is closed into `Blocked` instead of `Frontier`, and `resolve-ticket.sh` will not unblock it, so it is worse than "reads as open". A renamed `Out of scope` also lands the ticket in `Blocked` where the script should refuse.
- **Evidence**: [the review verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/649da430-3515-4035-bb97-2a9599215439).
