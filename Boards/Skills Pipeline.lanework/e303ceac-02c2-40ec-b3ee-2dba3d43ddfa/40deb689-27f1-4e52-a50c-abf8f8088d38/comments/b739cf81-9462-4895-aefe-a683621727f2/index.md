---
schema: 1
kind: comment
created:  {at: 2026-12-06T11:48:19Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T11:48:19Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**APPROVED: fold on FORS is faithful to counsel; dedupe, give-it-alone rule, gate order and exit codes unchanged**

- **Walk**: diff read against 1457fde0 (3 files, 3 hunks as counsel placed them; `done` line, dedupe and give-it-alone line byte for byte). Throwaway repro of the shape loop, dedupe and give-it-alone line under /bin/bash 3.2.57 with `set -euo pipefail`: `Anyone` -> anyone; `Anyone anyone` -> one anyone, exit 0; `ANYONE kim`, `Kim anyone`, `Kim Anyone kim` -> exit 2 (give it alone); `ANYONE ANYONE` -> one anyone; `Kim KIM` -> `Kim` (first spelling kept). Empty FORS is refused by the line above the loop, so `${!FORS[@]}` is never empty under `set -u`; one element works.
- **Readers**: lint-ask.sh 96/98 compare to `anyone` exactly and now see only the lower-case form; line 102/220 region is case-folded; ask-key.py and migrate-asks.py unchanged and unaffected. Counsel's fourth Back-if does not fire.
- **Smoke grep**: `! grep -q 'Anyone\|ANYONE'` over the comment and card is broad but both files hold no other such text in these fixtures; it is red before the fix for the right reason (the typed spelling lands in the key, waiting and line 1), and every failing case is named before the exit.
- **Docs row and header** match behavior.
- **Notes (not blocking)**: the new header text makes the `for` clause line very long; one behavior shift worth knowing: `Anyone --for anyone` now writes `anyone` where main kept the first spelling, as the card wants.
- **Not checked**: no smoke run (the lead's); red/green attachments from the fixer not re-run; the guide-floor rebase.
