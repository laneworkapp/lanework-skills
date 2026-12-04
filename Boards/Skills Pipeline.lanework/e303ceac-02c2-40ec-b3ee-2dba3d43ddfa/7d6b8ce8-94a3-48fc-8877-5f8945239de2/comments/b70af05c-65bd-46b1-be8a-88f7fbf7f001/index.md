---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:07:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:07:56Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Plan (commit 1 of 4, branch card/small-batch): replace the Sizes sentence in README.md with one naming no date, pointing at tests/check-sizes.sh as the check and keeping the what-is-counted and left-out wording. Verify: grep -n '2026-' README.md hits nothing in Sizes (control: matches before), check-sizes.sh 0 wrong, check-refs.sh 0 missing.
