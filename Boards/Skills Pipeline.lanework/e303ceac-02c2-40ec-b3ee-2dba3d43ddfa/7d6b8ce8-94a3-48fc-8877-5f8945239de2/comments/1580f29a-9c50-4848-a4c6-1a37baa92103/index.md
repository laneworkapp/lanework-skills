---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:18:55Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T11:18:55Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
Evidence, commit 3ccc94cd (branch card/small-batch). Measured: before, grep -n '2026-' README.md hit line 45 (the Sizes sentence) and nothing else (control). After: grep returns no line (rc 1). tests/check-sizes.sh 61 rows, 0 wrong before and after; tests/check-refs.sh 284 references, 0 missing. The sentence now reads: counted with wc -w over the Markdown an agent reads, tests/check-sizes.sh checks every row on each smoke run, scripts and script-only templates left out. Raw: build/small-batch/c1-before.txt, c1-after.txt.
