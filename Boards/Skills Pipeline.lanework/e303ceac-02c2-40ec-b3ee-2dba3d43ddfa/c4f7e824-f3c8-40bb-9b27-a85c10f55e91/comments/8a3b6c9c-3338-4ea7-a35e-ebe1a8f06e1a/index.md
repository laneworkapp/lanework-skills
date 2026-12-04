---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:08:00Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:08:00Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (commit 3 of 4, shared with card 119ea0fe): in the two-write case save the folding attempt's log to $WT.fold and its count in tw_fn when tw_fold is incremented; the elif branch prints $tw_fn and cats $WT.fold. Fail-before with a stub watch-boards.sh and a stat shim in a scratch copy only (fold with 0 lines, cross, cross; fold with 1 line, cross, cross); pass-after shows attempt 1's log and the real count. Unchanged: pass, skip and fail-on-both-tries outcomes.
