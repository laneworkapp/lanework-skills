---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:04:55Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T11:04:55Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped to the bar.** Two claims corrected: the case now sits near line 2870, not 2796 (line number dropped), and `tw_n` still holds the folding attempt's count at the failing branch because crossed attempts `continue` before it is set again, so the fix saves it beside the log copy rather than relying on that order.
- Measured: a copy of the loop's bookkeeping forced to fold with 0 lines, cross, cross ends at `tw_fold=1`, `tw_n=0`, so the fixed "1" in the message is wrong; `$WT` is rewritten by every attempt.
- Added a stub plan (delegating `watch-boards.sh` and a `stat` shim in a scratch copy, never committed) with fail-before and pass-after output.
- Recommendation: Fold into 119ea0fe, same function and file, one `--only watch` run.
